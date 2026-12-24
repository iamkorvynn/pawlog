import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/stats_calculator.dart';
import 'package:pawlog/domain/logic/weight_trends.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/pet_records.dart';

void main() {
  final today = DateTime(2026, 12, 25);

  group('StatsCalculator', () {
    test('completedOnDay ignores skipped logs and other days', () {
      final logs = [
        CareLogRecord(id: 1, petId: 1, careType: CareType.feeding, performedAt: DateTime(2026, 12, 25, 8)),
        CareLogRecord(id: 2, petId: 1, careType: CareType.walk, performedAt: DateTime(2026, 12, 25, 18), wasSkipped: true),
        CareLogRecord(id: 3, petId: 1, careType: CareType.walk, performedAt: DateTime(2026, 12, 24, 18)),
      ];
      expect(StatsCalculator.completedOnDay(logs, day: today), 1);
    });

    test('dailyCompletionRatio handles zero totals cleanly', () {
      expect(StatsCalculator.dailyCompletionRatio(doneToday: 0, dueRemaining: 0), 0.0);
      expect(StatsCalculator.dailyCompletionRatio(doneToday: 2, dueRemaining: 2), 0.5);
      expect(StatsCalculator.dailyCompletionRatio(doneToday: 4, dueRemaining: 0), 1.0);
    });

    test('longestStreak finds best consecutive run across history', () {
      final logs = [
        for (final d in [1, 2, 3, 10, 11, 12, 13, 14, 20])
          CareLogRecord(
            id: d,
            petId: 1,
            careType: CareType.feeding,
            performedAt: DateTime(2026, 12, d),
          ),
        CareLogRecord(
          id: 99,
          petId: 1,
          careType: CareType.feeding,
          performedAt: DateTime(2026, 12, 15),
          wasSkipped: true,
        ),
      ];
      expect(StatsCalculator.computeLongestStreak(logs), 5);
    });

    test('weeklySeries returns 7 rolling days ending on now', () {
      final logs = [
        CareLogRecord(id: 1, petId: 1, careType: CareType.feeding, performedAt: DateTime(2026, 12, 25)),
        CareLogRecord(id: 2, petId: 1, careType: CareType.walk, performedAt: DateTime(2026, 12, 25)),
        CareLogRecord(id: 3, petId: 1, careType: CareType.grooming, performedAt: DateTime(2026, 12, 19)),
        CareLogRecord(id: 4, petId: 1, careType: CareType.vet, performedAt: DateTime(2026, 12, 18)),
        CareLogRecord(id: 5, petId: 1, careType: CareType.walk, performedAt: DateTime(2026, 12, 24), wasSkipped: true),
      ];
      final series = StatsCalculator.weeklySeries(logs, now: today);
      expect(series.length, 7);
      expect(series.first.day, DateTime(2026, 12, 19));
      expect(series.first.completed, 1);
      expect(series[5].skipped, 1);
      expect(series.last.day, today);
      expect(series.last.completed, 2);
    });

    test('summarize filters by care type and computes breakdowns', () {
      final logs = [
        CareLogRecord(id: 1, petId: 1, careType: CareType.feeding, performedAt: DateTime(2026, 12, 25)),
        CareLogRecord(id: 2, petId: 1, careType: CareType.feeding, performedAt: DateTime(2026, 12, 24)),
        CareLogRecord(id: 3, petId: 1, careType: CareType.walk, performedAt: DateTime(2026, 12, 20)),
        CareLogRecord(id: 4, petId: 1, careType: CareType.vet, performedAt: DateTime(2026, 11, 20)),
        CareLogRecord(id: 5, petId: 1, careType: CareType.walk, performedAt: DateTime(2026, 12, 25), wasSkipped: true),
      ];

      final all = StatsCalculator.summarize(logs, now: today);
      expect(all.totalCompleted, 4);
      expect(all.totalSkipped, 1);
      expect(all.completedToday, 1);
      expect(all.completedLast7Days, 3);
      expect(all.completedLast30Days, 3);
      expect(all.countsByType[CareType.feeding], 2);
      expect(all.countsByType[CareType.walk], 1);
      expect(all.maxByType, 2);

      final feedingOnly = StatsCalculator.summarize(logs, now: today, filterType: CareType.feeding);
      expect(feedingOnly.totalCompleted, 2);
      expect(feedingOnly.totalSkipped, 0);
      expect(feedingOnly.currentStreakDays, 2);
    });
  });

  group('WeightTrends', () {
    test('empty list returns empty summary', () {
      final trend = WeightTrends.summarize(const []);
      expect(trend.hasData, isFalse);
      expect(trend.hasTrend, isFalse);
      expect(trend.direction, WeightTrendDirection.none);
      expect(trend.latestKg, isNull);
    });

    test('single entry has data but no trend direction', () {
      final trend = WeightTrends.summarize([
        WeightEntryRecord(id: 1, petId: 1, recordedAt: today, weightKg: 4.2),
      ]);
      expect(trend.hasData, isTrue);
      expect(trend.hasTrend, isFalse);
      expect(trend.latestKg, 4.2);
      expect(trend.minKg, 4.2);
      expect(trend.maxKg, 4.2);
      expect(trend.direction, WeightTrendDirection.none);
    });

    test('detects upward, downward, and steady trends regardless of input order', () {
      final up = WeightTrends.summarize([
        WeightEntryRecord(id: 2, petId: 1, recordedAt: DateTime(2026, 12, 20), weightKg: 5.5),
        WeightEntryRecord(id: 1, petId: 1, recordedAt: DateTime(2026, 12, 10), weightKg: 5.0),
      ]);
      expect(up.direction, WeightTrendDirection.up);
      expect(up.deltaKg, closeTo(0.5, 1e-6));
      expect(up.deltaPercent, closeTo(10.0, 1e-6));

      final down = WeightTrends.summarize([
        WeightEntryRecord(id: 1, petId: 1, recordedAt: DateTime(2026, 12, 10), weightKg: 10.0),
        WeightEntryRecord(id: 2, petId: 1, recordedAt: DateTime(2026, 12, 20), weightKg: 9.0),
      ]);
      expect(down.direction, WeightTrendDirection.down);
      expect(down.deltaKg, closeTo(-1.0, 1e-6));

      final steady = WeightTrends.summarize([
        WeightEntryRecord(id: 1, petId: 1, recordedAt: DateTime(2026, 12, 10), weightKg: 8.0),
        WeightEntryRecord(id: 2, petId: 1, recordedAt: DateTime(2026, 12, 20), weightKg: 8.03),
      ]);
      expect(steady.direction, WeightTrendDirection.steady);
    });
  });
}
