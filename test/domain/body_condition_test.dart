import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/body_condition_trends.dart';
import 'package:pawlog/domain/logic/weight_goal_validators.dart';
import 'package:pawlog/domain/models/body_condition.dart';
import 'package:pawlog/domain/models/pet_records.dart';

void main() {
  final baseDate = DateTime(2026, 12, 1, 9, 0);

  BodyConditionEntry makeEntry({
    required int id,
    required DateTime recordedAt,
    required BodyCondition score,
    String? notes,
  }) {
    return BodyConditionEntry(
      id: id,
      petId: 1,
      recordedAt: recordedAt,
      score: score,
      notes: notes,
    );
  }

  WeightEntryRecord makeWeight({
    required int id,
    required DateTime recordedAt,
    required double weightKg,
  }) {
    return WeightEntryRecord(
      id: id,
      petId: 1,
      recordedAt: recordedAt,
      weightKg: weightKg,
    );
  }

  group('BodyCondition enum', () {
    test('defines nine ordered scores from 1 to 9', () {
      expect(BodyCondition.values, hasLength(9));
      expect(
        BodyCondition.values.map((v) => v.score).toList(),
        [1, 2, 3, 4, 5, 6, 7, 8, 9],
      );
    });

    test('exposes unique storage keys and non-empty labels', () {
      final keys = BodyCondition.values.map((v) => v.storageKey).toSet();
      expect(keys, hasLength(9));
      for (final value in BodyCondition.values) {
        expect(value.label.trim(), isNotEmpty);
      }
      expect(BodyCondition.veryThin.storageKey, 'very_thin');
      expect(BodyCondition.severelyObese.storageKey, 'severely_obese');
      expect(BodyCondition.ideal.label, 'Ideal');
    });

    test('isIdeal is true only for scores 4 and 5', () {
      for (final value in BodyCondition.values) {
        expect(
          value.isIdeal,
          value == BodyCondition.underweight || value == BodyCondition.ideal,
        );
      }
    });

    test('needsAttention is true only for scores <= 3 or >= 7', () {
      final expected = {
        BodyCondition.emaciated,
        BodyCondition.veryThin,
        BodyCondition.thin,
        BodyCondition.heavy,
        BodyCondition.obese,
        BodyCondition.severelyObese,
      };
      for (final value in BodyCondition.values) {
        expect(value.needsAttention, expected.contains(value));
      }
    });

    test('fromScore maps 1..9 and returns null for out-of-range or null', () {
      expect(BodyCondition.fromScore(1), BodyCondition.emaciated);
      expect(BodyCondition.fromScore(4), BodyCondition.underweight);
      expect(BodyCondition.fromScore(5), BodyCondition.ideal);
      expect(BodyCondition.fromScore(9), BodyCondition.severelyObese);
      expect(BodyCondition.fromScore(null), isNull);
      expect(BodyCondition.fromScore(0), isNull);
      expect(BodyCondition.fromScore(-2), isNull);
      expect(BodyCondition.fromScore(10), isNull);
    });

    test('tryParseStrict accepts exact storage keys for all values', () {
      for (final value in BodyCondition.values) {
        expect(BodyCondition.tryParseStrict(value.storageKey), value);
      }
    });

    test('tryParseStrict rejects null, whitespace, wrong case, and unknown keys', () {
      expect(BodyCondition.tryParseStrict(null), isNull);
      expect(BodyCondition.tryParseStrict(''), isNull);
      expect(BodyCondition.tryParseStrict('IDEAL'), isNull);
      expect(BodyCondition.tryParseStrict(' ideal '), isNull);
      expect(BodyCondition.tryParseStrict('veryThin'), isNull);
      expect(BodyCondition.tryParseStrict('5'), isNull);
      expect(BodyCondition.tryParseStrict('normal'), isNull);
    });

    test('BodyConditionEntry preserves fields and optional notes', () {
      final entry = makeEntry(
        id: 42,
        recordedAt: baseDate,
        score: BodyCondition.ideal,
        notes: 'Ribs easily palpable',
      );
      expect(entry.id, 42);
      expect(entry.petId, 1);
      expect(entry.recordedAt, baseDate);
      expect(entry.score, BodyCondition.ideal);
      expect(entry.notes, 'Ribs easily palpable');
    });
  });

  group('BodyConditionTrends score metrics', () {
    test('latestScore returns null for empty list', () {
      expect(BodyConditionTrends.latestScore(const []), isNull);
    });

    test('latestScore picks chronologically latest with id tie-break', () {
      final entries = [
        makeEntry(
          id: 2,
          recordedAt: DateTime(2026, 12, 5, 10, 0),
          score: BodyCondition.overweight,
        ),
        makeEntry(
          id: 1,
          recordedAt: DateTime(2026, 12, 1, 10, 0),
          score: BodyCondition.thin,
        ),
        makeEntry(
          id: 5,
          recordedAt: DateTime(2026, 12, 5, 10, 0),
          score: BodyCondition.ideal,
        ),
      ];
      expect(BodyConditionTrends.latestScore(entries), BodyCondition.ideal);
    });

    test('scoreTrend returns 0 when fewer than two entries', () {
      expect(BodyConditionTrends.scoreTrend(const []), 0);
      expect(
        BodyConditionTrends.scoreTrend([
          makeEntry(id: 1, recordedAt: baseDate, score: BodyCondition.ideal),
        ]),
        0,
      );
    });

    test('scoreTrend computes latest minus earliest chronologically', () {
      final increasing = [
        makeEntry(
          id: 2,
          recordedAt: DateTime(2026, 12, 10),
          score: BodyCondition.heavy,
        ),
        makeEntry(
          id: 1,
          recordedAt: DateTime(2026, 12, 1),
          score: BodyCondition.thin,
        ),
      ];
      expect(BodyConditionTrends.scoreTrend(increasing), 4);

      final decreasing = [
        makeEntry(
          id: 1,
          recordedAt: DateTime(2026, 12, 1),
          score: BodyCondition.obese,
        ),
        makeEntry(
          id: 2,
          recordedAt: DateTime(2026, 12, 15),
          score: BodyCondition.ideal,
        ),
      ];
      expect(BodyConditionTrends.scoreTrend(decreasing), -3);
    });

    test('averageScore returns null for empty list and mean otherwise', () {
      expect(BodyConditionTrends.averageScore(const []), isNull);
      final entries = [
        makeEntry(id: 1, recordedAt: DateTime(2026, 12, 1), score: BodyCondition.thin), // 3
        makeEntry(id: 2, recordedAt: DateTime(2026, 12, 5), score: BodyCondition.ideal), // 5
        makeEntry(id: 3, recordedAt: DateTime(2026, 12, 9), score: BodyCondition.heavy), // 7
      ];
      expect(BodyConditionTrends.averageScore(entries), closeTo(5.0, 1e-9));
    });

    test('daysAtIdeal returns 0 for empty list', () {
      expect(BodyConditionTrends.daysAtIdeal(const []), 0);
    });

    test('daysAtIdeal counts distinct calendar days at score 4 or 5', () {
      final entries = [
        makeEntry(
          id: 1,
          recordedAt: DateTime(2026, 12, 1, 8, 0),
          score: BodyCondition.underweight,
        ),
        makeEntry(
          id: 2,
          recordedAt: DateTime(2026, 12, 1, 20, 0),
          score: BodyCondition.ideal,
        ),
        makeEntry(
          id: 3,
          recordedAt: DateTime(2026, 12, 2, 9, 0),
          score: BodyCondition.overweight,
        ),
        makeEntry(
          id: 4,
          recordedAt: DateTime(2026, 12, 3, 9, 0),
          score: BodyCondition.underweight,
        ),
      ];
      expect(BodyConditionTrends.daysAtIdeal(entries), 2);
    });

    test('daysAtIdeal uses latest recorded score when same day changes', () {
      final entries = [
        makeEntry(
          id: 1,
          recordedAt: DateTime(2026, 12, 1, 8, 0),
          score: BodyCondition.ideal,
        ),
        makeEntry(
          id: 2,
          recordedAt: DateTime(2026, 12, 1, 18, 0),
          score: BodyCondition.overweight,
        ),
        makeEntry(
          id: 3,
          recordedAt: DateTime(2026, 12, 2, 8, 0),
          score: BodyCondition.thin,
        ),
        makeEntry(
          id: 4,
          recordedAt: DateTime(2026, 12, 2, 18, 0),
          score: BodyCondition.ideal,
        ),
      ];
      expect(BodyConditionTrends.daysAtIdeal(entries), 1);
    });
  });

  group('BodyConditionTrends.summarize', () {
    test('returns empty defaults for no entries', () {
      final summary = BodyConditionTrends.summarize(const []);
      expect(summary.count, 0);
      expect(summary.hasData, isFalse);
      expect(summary.latest, isNull);
      expect(summary.average, isNull);
      expect(summary.trend, 0);
      expect(summary.needsAttention, isFalse);
    });

    test('sets needsAttention from latest score', () {
      final overweightSummary = BodyConditionTrends.summarize([
        makeEntry(id: 1, recordedAt: DateTime(2026, 12, 1), score: BodyCondition.obese),
        makeEntry(id: 2, recordedAt: DateTime(2026, 12, 10), score: BodyCondition.overweight),
      ]);
      expect(overweightSummary.count, 2);
      expect(overweightSummary.hasData, isTrue);
      expect(overweightSummary.latest, BodyCondition.overweight);
      expect(overweightSummary.average, closeTo(7.0, 1e-9));
      expect(overweightSummary.trend, -2);
      expect(overweightSummary.needsAttention, isFalse);

      final thinSummary = BodyConditionTrends.summarize([
        makeEntry(id: 1, recordedAt: DateTime(2026, 12, 1), score: BodyCondition.ideal),
        makeEntry(id: 2, recordedAt: DateTime(2026, 12, 10), score: BodyCondition.thin),
      ]);
      expect(thinSummary.needsAttention, isTrue);
      expect(thinSummary.trend, -2);
    });
  });

  group('BodyConditionTrends.weightChangeSummary', () {
    test('returns nulls for empty list', () {
      final summary = BodyConditionTrends.weightChangeSummary(const []);
      expect(summary.count, 0);
      expect(summary.hasData, isFalse);
      expect(summary.firstKg, isNull);
      expect(summary.lastKg, isNull);
      expect(summary.deltaKg, isNull);
      expect(summary.deltaPercent, isNull);
      expect(summary.minKg, isNull);
      expect(summary.maxKg, isNull);
    });

    test('handles single entry with zero delta', () {
      final summary = BodyConditionTrends.weightChangeSummary([
        makeWeight(id: 1, recordedAt: baseDate, weightKg: 8.5),
      ]);
      expect(summary.count, 1);
      expect(summary.hasData, isTrue);
      expect(summary.firstKg, 8.5);
      expect(summary.lastKg, 8.5);
      expect(summary.deltaKg, 0.0);
      expect(summary.deltaPercent, 0.0);
      expect(summary.minKg, 8.5);
      expect(summary.maxKg, 8.5);
    });

    test('computes overall span across unsorted entries', () {
      final summary = BodyConditionTrends.weightChangeSummary([
        makeWeight(id: 3, recordedAt: DateTime(2026, 12, 20), weightKg: 18.0),
        makeWeight(id: 1, recordedAt: DateTime(2026, 12, 1), weightKg: 20.0),
        makeWeight(id: 2, recordedAt: DateTime(2026, 12, 10), weightKg: 21.5),
        makeWeight(id: 4, recordedAt: DateTime(2026, 12, 15), weightKg: 17.5),
      ]);
      expect(summary.count, 4);
      expect(summary.firstKg, 20.0);
      expect(summary.lastKg, 18.0);
      expect(summary.deltaKg, closeTo(-2.0, 1e-9));
      expect(summary.deltaPercent, closeTo(-10.0, 1e-9));
      expect(summary.minKg, 17.5);
      expect(summary.maxKg, 21.5);
    });

    test('resolves identical timestamps using id order', () {
      final summary = BodyConditionTrends.weightChangeSummary([
        makeWeight(id: 2, recordedAt: baseDate, weightKg: 12.0),
        makeWeight(id: 1, recordedAt: baseDate, weightKg: 10.0),
      ]);
      expect(summary.firstKg, 10.0);
      expect(summary.lastKg, 12.0);
      expect(summary.deltaKg, closeTo(2.0, 1e-9));
      expect(summary.deltaPercent, closeTo(20.0, 1e-9));
    });
  });

  group('WeightGoalValidators', () {
    test('validateWeightKg rejects empty, non-numeric, and non-finite strings', () {
      expect(WeightGoalValidators.validateWeightKg(null), isNotNull);
      expect(WeightGoalValidators.validateWeightKg(''), isNotNull);
      expect(WeightGoalValidators.validateWeightKg('   '), isNotNull);
      expect(WeightGoalValidators.validateWeightKg('abc'), isNotNull);
      expect(WeightGoalValidators.validateWeightKg('NaN'), isNotNull);
      expect(WeightGoalValidators.validateWeightKg('Infinity'), isNotNull);
    });

    test('validateWeightKg enforces 0.01..500 kg bounds', () {
      expect(WeightGoalValidators.validateWeightKg('-1'), isNotNull);
      expect(WeightGoalValidators.validateWeightKg('0'), isNotNull);
      expect(WeightGoalValidators.validateWeightKg('0.009'), isNotNull);
      expect(WeightGoalValidators.validateWeightKg('500.01'), isNotNull);
      expect(WeightGoalValidators.validateWeightKg('0.01'), isNull);
      expect(WeightGoalValidators.validateWeightKg('0.5'), isNull);
      expect(WeightGoalValidators.validateWeightKg(' 14.25 '), isNull);
      expect(WeightGoalValidators.validateWeightKg('500'), isNull);
      expect(WeightGoalValidators.validateWeightKg('500.0'), isNull);
    });

    test('validateTargetWeight enforces 0.01..500 kg bounds', () {
      expect(WeightGoalValidators.validateTargetWeight(null), isNotNull);
      expect(WeightGoalValidators.validateTargetWeight(''), isNotNull);
      expect(WeightGoalValidators.validateTargetWeight('0'), isNotNull);
      expect(WeightGoalValidators.validateTargetWeight('0.005'), isNotNull);
      expect(WeightGoalValidators.validateTargetWeight('501'), isNotNull);
      expect(WeightGoalValidators.validateTargetWeight('0.01'), isNull);
      expect(WeightGoalValidators.validateTargetWeight('18.5'), isNull);
      expect(WeightGoalValidators.validateTargetWeight('500'), isNull);
    });

    test('validateBodyConditionScore accepts 1..9 only', () {
      for (var score = 1; score <= 9; score++) {
        expect(WeightGoalValidators.validateBodyConditionScore(score), isNull);
      }
      expect(WeightGoalValidators.validateBodyConditionScore(null), isNotNull);
      expect(WeightGoalValidators.validateBodyConditionScore(0), isNotNull);
      expect(WeightGoalValidators.validateBodyConditionScore(-3), isNotNull);
      expect(WeightGoalValidators.validateBodyConditionScore(10), isNotNull);
      expect(WeightGoalValidators.validateBodyConditionScore(99), isNotNull);
    });

    test('validateGoalDates permits null, same day, and future target dates', () {
      expect(WeightGoalValidators.validateGoalDates(baseDate, null), isNull);
      expect(
        WeightGoalValidators.validateGoalDates(
          DateTime(2026, 12, 5, 22, 0),
          DateTime(2026, 12, 5, 6, 0),
        ),
        isNull,
      );
      expect(
        WeightGoalValidators.validateGoalDates(
          DateTime(2026, 12, 5),
          DateTime(2026, 12, 6),
        ),
        isNull,
      );
    });

    test('validateGoalDates rejects target dates before creation day', () {
      expect(
        WeightGoalValidators.validateGoalDates(
          DateTime(2026, 12, 5, 0, 0),
          DateTime(2026, 12, 4, 23, 59),
        ),
        isNotNull,
      );
    });
  });
}
