import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/deep_stats.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/walk.dart';

void main() {
  final now = DateTime(2026, 12, 26, 18, 0);

  CareLogRecord makeLog({
    required int id,
    required DateTime performedAt,
    CareType careType = CareType.feeding,
    bool wasSkipped = false,
  }) {
    return CareLogRecord(
      id: id,
      petId: 1,
      careType: careType,
      performedAt: performedAt,
      wasSkipped: wasSkipped,
    );
  }

  WalkLogRecord makeWalk({
    required int id,
    required DateTime startedAt,
    int durationMinutes = 30,
    double distanceKm = 2.5,
  }) {
    return WalkLogRecord(
      id: id,
      petId: 1,
      startedAt: startedAt,
      durationMinutes: durationMinutes,
      distanceKm: distanceKm,
    );
  }

  group('DeepStats.careAdherence', () {
    test('returns zeroed summary for empty logs', () {
      final summary = DeepStats.careAdherence(const [], now: now);
      expect(summary.scheduled, 0);
      expect(summary.completed, 0);
      expect(summary.skipped, 0);
      expect(summary.adherenceRatio, 0.0);
      expect(summary.bestStreakDays, 0);
    });

    test('returns ratio 1.0 when all logs in window are completed', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 24, 8, 0)),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 25, 8, 0)),
        makeLog(id: 3, performedAt: DateTime(2026, 12, 26, 8, 0)),
      ];
      final summary = DeepStats.careAdherence(logs, now: now);
      expect(summary.scheduled, 3);
      expect(summary.completed, 3);
      expect(summary.skipped, 0);
      expect(summary.adherenceRatio, closeTo(1.0, 1e-9));
      expect(summary.bestStreakDays, 3);
    });

    test('computes mixed completed and skipped adherence ratio', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 20, 8, 0)),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 21, 8, 0), wasSkipped: true),
        makeLog(id: 3, performedAt: DateTime(2026, 12, 22, 8, 0)),
        makeLog(id: 4, performedAt: DateTime(2026, 12, 23, 8, 0)),
      ];
      final summary = DeepStats.careAdherence(logs, now: now);
      expect(summary.scheduled, 4);
      expect(summary.completed, 3);
      expect(summary.skipped, 1);
      expect(summary.adherenceRatio, closeTo(0.75, 1e-9));
      expect(summary.bestStreakDays, 2);
    });

    test('returns ratio 0.0 and zero streak when all logs are skipped', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 25, 9, 0), wasSkipped: true),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 26, 9, 0), wasSkipped: true),
      ];
      final summary = DeepStats.careAdherence(logs, now: now);
      expect(summary.scheduled, 2);
      expect(summary.completed, 0);
      expect(summary.skipped, 2);
      expect(summary.adherenceRatio, 0.0);
      expect(summary.bestStreakDays, 0);
    });

    test('applies inclusive 30-day rolling window ending on now', () {
      final logs = [
        // 30 days ago (excluded)
        makeLog(id: 1, performedAt: DateTime(2026, 11, 26, 23, 59)),
        // 29 days ago (included)
        makeLog(id: 2, performedAt: DateTime(2026, 11, 27, 0, 1)),
        // Today (included)
        makeLog(id: 3, performedAt: DateTime(2026, 12, 26, 7, 0)),
      ];
      final summary = DeepStats.careAdherence(logs, now: now, windowDays: 30);
      expect(summary.scheduled, 2);
      expect(summary.completed, 2);
      expect(summary.bestStreakDays, 1);
    });

    test('excludes logs dated after now', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 26, 8, 0)),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 27, 8, 0)),
        makeLog(id: 3, performedAt: DateTime(2027, 1, 2, 8, 0)),
      ];
      final summary = DeepStats.careAdherence(logs, now: now);
      expect(summary.scheduled, 1);
      expect(summary.completed, 1);
    });

    test('supports custom windowDays of 7', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 19, 8, 0)),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 20, 8, 0)),
        makeLog(id: 3, performedAt: DateTime(2026, 12, 26, 8, 0), wasSkipped: true),
      ];
      final summary = DeepStats.careAdherence(logs, now: now, windowDays: 7);
      expect(summary.scheduled, 2);
      expect(summary.completed, 1);
      expect(summary.skipped, 1);
      expect(summary.adherenceRatio, closeTo(0.5, 1e-9));
    });

    test('returns zeroed summary for zero or negative windowDays', () {
      final logs = [makeLog(id: 1, performedAt: DateTime(2026, 12, 26, 8, 0))];
      final zero = DeepStats.careAdherence(logs, now: now, windowDays: 0);
      final negative = DeepStats.careAdherence(logs, now: now, windowDays: -5);
      expect(zero.scheduled, 0);
      expect(zero.adherenceRatio, 0.0);
      expect(negative.scheduled, 0);
      expect(negative.bestStreakDays, 0);
    });

    test('deduplicates multiple completed logs on the same day for streak', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 24, 7, 0)),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 24, 19, 0)),
        makeLog(id: 3, performedAt: DateTime(2026, 12, 25, 8, 0)),
        makeLog(id: 4, performedAt: DateTime(2026, 12, 25, 18, 0)),
      ];
      final summary = DeepStats.careAdherence(logs, now: now);
      expect(summary.completed, 4);
      expect(summary.bestStreakDays, 2);
    });

    test('keeps streak when a completed and skipped log share the same day', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 23, 8, 0)),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 24, 8, 0), wasSkipped: true),
        makeLog(id: 3, performedAt: DateTime(2026, 12, 24, 18, 0)),
        makeLog(id: 4, performedAt: DateTime(2026, 12, 25, 8, 0)),
      ];
      final summary = DeepStats.careAdherence(logs, now: now);
      expect(summary.scheduled, 4);
      expect(summary.completed, 3);
      expect(summary.skipped, 1);
      expect(summary.bestStreakDays, 3);
    });

    test('picks longest streak even when it occurred earlier in the window', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 1, 8, 0)),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 2, 8, 0)),
        makeLog(id: 3, performedAt: DateTime(2026, 12, 3, 8, 0)),
        makeLog(id: 4, performedAt: DateTime(2026, 12, 4, 8, 0)),
        makeLog(id: 5, performedAt: DateTime(2026, 12, 10, 8, 0)),
        makeLog(id: 6, performedAt: DateTime(2026, 12, 11, 8, 0)),
      ];
      final summary = DeepStats.careAdherence(logs, now: now);
      expect(summary.bestStreakDays, 4);
    });

    test('handles month and year boundary streaks accurately', () {
      final janNow = DateTime(2027, 1, 2, 12, 0);
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 30, 8, 0)),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 31, 8, 0)),
        makeLog(id: 3, performedAt: DateTime(2027, 1, 1, 8, 0)),
        makeLog(id: 4, performedAt: DateTime(2027, 1, 2, 8, 0)),
      ];
      final summary = DeepStats.careAdherence(logs, now: janNow);
      expect(summary.bestStreakDays, 4);
      expect(summary.adherenceRatio, closeTo(1.0, 1e-9));
    });
  });

  group('DeepStats.adherenceByType', () {
    test('returns empty map when logs are empty', () {
      expect(DeepStats.adherenceByType(const [], now), isEmpty);
    });

    test('computes independent adherence ratios per care type', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 20, 8, 0), careType: CareType.feeding),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 21, 8, 0), careType: CareType.feeding),
        makeLog(id: 3, performedAt: DateTime(2026, 12, 22, 8, 0), careType: CareType.walk),
        makeLog(id: 4, performedAt: DateTime(2026, 12, 23, 8, 0), careType: CareType.walk, wasSkipped: true),
        makeLog(id: 5, performedAt: DateTime(2026, 12, 24, 8, 0), careType: CareType.medication, wasSkipped: true),
      ];
      final byType = DeepStats.adherenceByType(logs, now);
      expect(byType.length, 3);
      expect(byType[CareType.feeding], closeTo(1.0, 1e-9));
      expect(byType[CareType.walk], closeTo(0.5, 1e-9));
      expect(byType[CareType.medication], closeTo(0.0, 1e-9));
    });

    test('omits care types that have no logs inside the window', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 10, 1, 8, 0), careType: CareType.grooming),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 25, 8, 0), careType: CareType.vet),
      ];
      final byType = DeepStats.adherenceByType(logs, now);
      expect(byType.containsKey(CareType.grooming), isFalse);
      expect(byType.containsKey(CareType.vet), isTrue);
      expect(byType.containsKey(CareType.vaccine), isFalse);
    });

    test('excludes future logs from per-type ratios', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 26, 8, 0), careType: CareType.walk),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 27, 8, 0), careType: CareType.walk, wasSkipped: true),
      ];
      final byType = DeepStats.adherenceByType(logs, now);
      expect(byType[CareType.walk], closeTo(1.0, 1e-9));
    });

    test('supports custom windowDays parameter', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 10, 8, 0), careType: CareType.fleaTick, wasSkipped: true),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 24, 8, 0), careType: CareType.fleaTick),
      ];
      final byType = DeepStats.adherenceByType(logs, now, windowDays: 7);
      expect(byType[CareType.fleaTick], closeTo(1.0, 1e-9));
    });

    test('returns empty map when windowDays is non-positive', () {
      final logs = [makeLog(id: 1, performedAt: DateTime(2026, 12, 26, 8, 0))];
      expect(DeepStats.adherenceByType(logs, now, windowDays: 0), isEmpty);
    });
  });

  group('DeepStats.activitySummary', () {
    test('returns zeroed summary for empty walks', () {
      final summary = DeepStats.activitySummary(const [], now);
      expect(summary.totalWalkKm, 0.0);
      expect(summary.totalWalkMinutes, 0);
      expect(summary.walkCount, 0);
      expect(summary.averageKmPerWeek, 0.0);
    });

    test('aggregates distance, minutes, count, and weekly average over 30 days', () {
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 12, 1, 8, 0), durationMinutes: 30, distanceKm: 3.0),
        makeWalk(id: 2, startedAt: DateTime(2026, 12, 15, 9, 0), durationMinutes: 45, distanceKm: 4.5),
        makeWalk(id: 3, startedAt: DateTime(2026, 12, 26, 7, 0), durationMinutes: 60, distanceKm: 7.5),
      ];
      final summary = DeepStats.activitySummary(walks, now);
      expect(summary.walkCount, 3);
      expect(summary.totalWalkKm, closeTo(15.0, 1e-9));
      expect(summary.totalWalkMinutes, 135);
      expect(summary.averageKmPerWeek, closeTo(15.0 / (30 / 7.0), 1e-9));
    });

    test('excludes walks outside the window and future walks', () {
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 11, 26, 20, 0), distanceKm: 10.0),
        makeWalk(id: 2, startedAt: DateTime(2026, 11, 27, 6, 0), distanceKm: 2.0),
        makeWalk(id: 3, startedAt: DateTime(2026, 12, 27, 6, 0), distanceKm: 8.0),
      ];
      final summary = DeepStats.activitySummary(walks, now);
      expect(summary.walkCount, 1);
      expect(summary.totalWalkKm, closeTo(2.0, 1e-9));
      expect(summary.totalWalkMinutes, 30);
    });

    test('computes exact weekly average for a 28-day window', () {
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 12, 5, 8, 0), distanceKm: 10.0),
        makeWalk(id: 2, startedAt: DateTime(2026, 12, 20, 8, 0), distanceKm: 6.0),
      ];
      final summary = DeepStats.activitySummary(walks, now, windowDays: 28);
      expect(summary.averageKmPerWeek, closeTo(4.0, 1e-9));
    });

    test('returns zeroed summary when all walks fall outside window', () {
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 9, 1, 8, 0), distanceKm: 5.0),
      ];
      final summary = DeepStats.activitySummary(walks, now);
      expect(summary.walkCount, 0);
      expect(summary.totalWalkKm, 0.0);
      expect(summary.averageKmPerWeek, 0.0);
    });

    test('returns zeroed summary for non-positive windowDays', () {
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 12, 26, 8, 0), distanceKm: 3.0),
      ];
      final summary = DeepStats.activitySummary(walks, now, windowDays: 0);
      expect(summary.walkCount, 0);
      expect(summary.totalWalkMinutes, 0);
    });

    test('sums multiple walks recorded on the same day', () {
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 12, 26, 7, 0), durationMinutes: 25, distanceKm: 2.0),
        makeWalk(id: 2, startedAt: DateTime(2026, 12, 26, 17, 30), durationMinutes: 35, distanceKm: 3.5),
      ];
      final summary = DeepStats.activitySummary(walks, now, windowDays: 7);
      expect(summary.walkCount, 2);
      expect(summary.totalWalkKm, closeTo(5.5, 1e-9));
      expect(summary.totalWalkMinutes, 60);
      expect(summary.averageKmPerWeek, closeTo(5.5, 1e-9));
    });
  });

  group('DeepStats.completionByWeekday', () {
    test('returns all 7 ISO weekday keys initialized to 0 for empty logs', () {
      final counts = DeepStats.completionByWeekday(const []);
      expect(counts.keys.toList(), [1, 2, 3, 4, 5, 6, 7]);
      expect(counts.values.every((v) => v == 0), isTrue);
    });

    test('buckets completed logs across Monday through Sunday', () {
      // 2026-12-21 is Monday; 2026-12-27 is Sunday.
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 21, 8, 0)), // Mon
        makeLog(id: 2, performedAt: DateTime(2026, 12, 21, 18, 0)), // Mon
        makeLog(id: 3, performedAt: DateTime(2026, 12, 23, 9, 0)), // Wed
        makeLog(id: 4, performedAt: DateTime(2026, 12, 26, 10, 0)), // Sat
        makeLog(id: 5, performedAt: DateTime(2026, 12, 27, 11, 0)), // Sun
      ];
      final counts = DeepStats.completionByWeekday(logs);
      expect(counts[DateTime.monday], 2);
      expect(counts[DateTime.tuesday], 0);
      expect(counts[DateTime.wednesday], 1);
      expect(counts[DateTime.thursday], 0);
      expect(counts[DateTime.friday], 0);
      expect(counts[DateTime.saturday], 1);
      expect(counts[DateTime.sunday], 1);
    });

    test('ignores skipped logs in weekday totals', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 21, 8, 0), wasSkipped: true),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 22, 8, 0)),
      ];
      final counts = DeepStats.completionByWeekday(logs);
      expect(counts[DateTime.monday], 0);
      expect(counts[DateTime.tuesday], 1);
    });

    test('aggregates logs from different weeks onto matching weekdays', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 14, 8, 0)), // Mon
        makeLog(id: 2, performedAt: DateTime(2026, 12, 21, 8, 0)), // Mon
        makeLog(id: 3, performedAt: DateTime(2026, 12, 28, 8, 0)), // Mon
      ];
      final counts = DeepStats.completionByWeekday(logs);
      expect(counts[DateTime.monday], 3);
    });
  });

  group('DeepStats.busiestHour', () {
    test('returns null for empty logs', () {
      expect(DeepStats.busiestHour(const []), isNull);
    });

    test('returns null when all logs are skipped', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 26, 9, 0), wasSkipped: true),
      ];
      expect(DeepStats.busiestHour(logs), isNull);
    });

    test('finds busiest hour including midnight and 23:00 boundaries', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 24, 0, 15)),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 25, 23, 5)),
        makeLog(id: 3, performedAt: DateTime(2026, 12, 26, 23, 45)),
        makeLog(id: 4, performedAt: DateTime(2026, 12, 26, 8, 0), wasSkipped: true),
      ];
      expect(DeepStats.busiestHour(logs), 23);
    });

    test('breaks ties in favor of the earliest hour', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2026, 12, 24, 18, 0)),
        makeLog(id: 2, performedAt: DateTime(2026, 12, 25, 18, 30)),
        makeLog(id: 3, performedAt: DateTime(2026, 12, 24, 7, 10)),
        makeLog(id: 4, performedAt: DateTime(2026, 12, 25, 7, 45)),
      ];
      expect(DeepStats.busiestHour(logs), 7);
    });
  });

  group('DeepStats.monthlyCompletion', () {
    test('returns all 12 months initialized to 0 for empty logs', () {
      final counts = DeepStats.monthlyCompletion(const [], 2026);
      expect(counts.keys.toList(), List.generate(12, (i) => i + 1));
      expect(counts.values.every((v) => v == 0), isTrue);
    });

    test('counts only completed logs in the requested year', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2025, 12, 31, 23, 0)),
        makeLog(id: 2, performedAt: DateTime(2026, 1, 5, 8, 0)),
        makeLog(id: 3, performedAt: DateTime(2026, 1, 20, 8, 0)),
        makeLog(id: 4, performedAt: DateTime(2026, 1, 25, 8, 0), wasSkipped: true),
        makeLog(id: 5, performedAt: DateTime(2026, 12, 26, 8, 0)),
        makeLog(id: 6, performedAt: DateTime(2027, 1, 1, 8, 0)),
      ];
      final counts = DeepStats.monthlyCompletion(logs, 2026);
      expect(counts[1], 2);
      expect(counts[2], 0);
      expect(counts[12], 1);
    });

    test('counts leap-day February 29 completions under month 2', () {
      final logs = [
        makeLog(id: 1, performedAt: DateTime(2024, 2, 29, 10, 0)),
        makeLog(id: 2, performedAt: DateTime(2024, 2, 1, 10, 0)),
      ];
      final counts = DeepStats.monthlyCompletion(logs, 2024);
      expect(counts[2], 2);
    });
  });
}
