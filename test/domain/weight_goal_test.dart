import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/weight_goal_calculator.dart';
import 'package:pawlog/domain/models/body_condition.dart';
import 'package:pawlog/domain/models/pet_records.dart';

void main() {
  final baseDate = DateTime(2026, 12, 1, 9, 0);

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

  WeightGoalRecord makeGoal({
    double startWeightKg = 20.0,
    double targetWeightKg = 15.0,
    DateTime? createdAt,
    DateTime? targetDate,
    bool isActive = true,
  }) {
    return WeightGoalRecord(
      id: 1,
      petId: 1,
      startWeightKg: startWeightKg,
      targetWeightKg: targetWeightKg,
      createdAt: createdAt ?? baseDate,
      targetDate: targetDate,
      isActive: isActive,
    );
  }

  group('WeightGoalRecord and WeightClassification', () {
    test('WeightGoalRecord defaults isActive to true and permits null targetDate', () {
      final goal = WeightGoalRecord(
        id: 7,
        petId: 3,
        targetWeightKg: 14.5,
        startWeightKg: 16.0,
        createdAt: baseDate,
      );
      expect(goal.id, 7);
      expect(goal.petId, 3);
      expect(goal.targetDate, isNull);
      expect(goal.isActive, isTrue);
    });

    test('WeightClassification exposes readable labels', () {
      expect(WeightClassification.under.label, 'Underweight');
      expect(WeightClassification.healthy.label, 'Healthy');
      expect(WeightClassification.over.label, 'Overweight');
      expect(WeightClassification.obese.label, 'Obese');
    });
  });

  group('WeightGoalCalculator.progressRatio', () {
    test('computes progress for weight-loss goal', () {
      expect(
        WeightGoalCalculator.progressRatio(
          startKg: 20,
          currentKg: 20,
          targetKg: 15,
        ),
        0.0,
      );
      expect(
        WeightGoalCalculator.progressRatio(
          startKg: 20,
          currentKg: 17.5,
          targetKg: 15,
        ),
        closeTo(0.5, 1e-9),
      );
      expect(
        WeightGoalCalculator.progressRatio(
          startKg: 20,
          currentKg: 15,
          targetKg: 15,
        ),
        1.0,
      );
    });

    test('clamps weight-loss overshoot and regression to 0..1', () {
      expect(
        WeightGoalCalculator.progressRatio(
          startKg: 20,
          currentKg: 13,
          targetKg: 15,
        ),
        1.0,
      );
      expect(
        WeightGoalCalculator.progressRatio(
          startKg: 20,
          currentKg: 22,
          targetKg: 15,
        ),
        0.0,
      );
    });

    test('computes progress for weight-gain goal', () {
      expect(
        WeightGoalCalculator.progressRatio(
          startKg: 4,
          currentKg: 4,
          targetKg: 6,
        ),
        0.0,
      );
      expect(
        WeightGoalCalculator.progressRatio(
          startKg: 4,
          currentKg: 5,
          targetKg: 6,
        ),
        closeTo(0.5, 1e-9),
      );
      expect(
        WeightGoalCalculator.progressRatio(
          startKg: 4,
          currentKg: 6,
          targetKg: 6,
        ),
        1.0,
      );
    });

    test('clamps weight-gain overshoot and regression to 0..1', () {
      expect(
        WeightGoalCalculator.progressRatio(
          startKg: 4,
          currentKg: 7,
          targetKg: 6,
        ),
        1.0,
      );
      expect(
        WeightGoalCalculator.progressRatio(
          startKg: 4,
          currentKg: 3.5,
          targetKg: 6,
        ),
        0.0,
      );
    });

    test('handles maintain goal when start equals target', () {
      expect(
        WeightGoalCalculator.progressRatio(
          startKg: 10,
          currentKg: 10,
          targetKg: 10,
        ),
        1.0,
      );
      expect(
        WeightGoalCalculator.progressRatio(
          startKg: 10,
          currentKg: 10.5,
          targetKg: 10,
        ),
        0.0,
      );
      expect(
        WeightGoalCalculator.progressRatio(
          startKg: 10,
          currentKg: 9.5,
          targetKg: 10,
        ),
        0.0,
      );
    });

    test('throws ArgumentError on non-positive or non-finite inputs', () {
      expect(
        () => WeightGoalCalculator.progressRatio(
          startKg: 0,
          currentKg: 5,
          targetKg: 10,
        ),
        throwsArgumentError,
      );
      expect(
        () => WeightGoalCalculator.progressRatio(
          startKg: 10,
          currentKg: double.nan,
          targetKg: 8,
        ),
        throwsArgumentError,
      );
      expect(
        () => WeightGoalCalculator.progressRatio(
          startKg: 10,
          currentKg: 9,
          targetKg: -2,
        ),
        throwsArgumentError,
      );
    });
  });

  group('WeightGoalCalculator.remainingKg and percentChange', () {
    test('remainingKg returns signed delta needed to reach target', () {
      expect(
        WeightGoalCalculator.remainingKg(currentKg: 20, targetKg: 15),
        closeTo(-5.0, 1e-9),
      );
      expect(
        WeightGoalCalculator.remainingKg(currentKg: 4.5, targetKg: 6.0),
        closeTo(1.5, 1e-9),
      );
      expect(
        WeightGoalCalculator.remainingKg(currentKg: 10, targetKg: 10),
        0.0,
      );
    });

    test('remainingKg throws on invalid inputs', () {
      expect(
        () => WeightGoalCalculator.remainingKg(currentKg: 0, targetKg: 5),
        throwsArgumentError,
      );
      expect(
        () => WeightGoalCalculator.remainingKg(
          currentKg: 5,
          targetKg: double.infinity,
        ),
        throwsArgumentError,
      );
    });

    test('percentChange computes gain, loss, and unchanged percentages', () {
      expect(
        WeightGoalCalculator.percentChange(fromKg: 20, toKg: 15),
        closeTo(-25.0, 1e-9),
      );
      expect(
        WeightGoalCalculator.percentChange(fromKg: 10, toKg: 12),
        closeTo(20.0, 1e-9),
      );
      expect(
        WeightGoalCalculator.percentChange(fromKg: 8.5, toKg: 8.5),
        0.0,
      );
    });

    test('percentChange throws on non-positive or non-finite inputs', () {
      expect(
        () => WeightGoalCalculator.percentChange(fromKg: 0, toKg: 10),
        throwsArgumentError,
      );
      expect(
        () => WeightGoalCalculator.percentChange(fromKg: 10, toKg: -1),
        throwsArgumentError,
      );
      expect(
        () => WeightGoalCalculator.percentChange(fromKg: double.nan, toKg: 10),
        throwsArgumentError,
      );
    });
  });

  group('WeightGoalCalculator.weeklyRateKg', () {
    test('returns null for empty list or single entry', () {
      expect(WeightGoalCalculator.weeklyRateKg(const []), isNull);
      expect(
        WeightGoalCalculator.weeklyRateKg([
          makeWeight(id: 1, recordedAt: baseDate, weightKg: 10.0),
        ]),
        isNull,
      );
    });

    test('returns null when all entries fall on the same calendar day', () {
      final entries = [
        makeWeight(id: 1, recordedAt: DateTime(2026, 12, 1, 8, 0), weightKg: 10.0),
        makeWeight(id: 2, recordedAt: DateTime(2026, 12, 1, 20, 0), weightKg: 10.2),
      ];
      expect(WeightGoalCalculator.weeklyRateKg(entries), isNull);
    });

    test('computes exact negative slope per week for unsorted linear loss', () {
      final entries = [
        makeWeight(id: 3, recordedAt: DateTime(2026, 12, 15, 9, 0), weightKg: 19.0),
        makeWeight(id: 1, recordedAt: DateTime(2026, 12, 1, 9, 0), weightKg: 20.0),
        makeWeight(id: 2, recordedAt: DateTime(2026, 12, 8, 9, 0), weightKg: 19.5),
      ];
      expect(WeightGoalCalculator.weeklyRateKg(entries), closeTo(-0.5, 1e-9));
    });

    test('computes exact positive slope per week for linear gain', () {
      final entries = [
        makeWeight(id: 1, recordedAt: DateTime(2026, 12, 1, 9, 0), weightKg: 3.0),
        makeWeight(id: 2, recordedAt: DateTime(2026, 12, 8, 9, 0), weightKg: 3.25),
        makeWeight(id: 3, recordedAt: DateTime(2026, 12, 22, 9, 0), weightKg: 3.75),
      ];
      expect(WeightGoalCalculator.weeklyRateKg(entries), closeTo(0.25, 1e-9));
    });

    test('returns zero for steady weight across multiple days', () {
      final entries = [
        makeWeight(id: 1, recordedAt: DateTime(2026, 12, 1), weightKg: 12.0),
        makeWeight(id: 2, recordedAt: DateTime(2026, 12, 10), weightKg: 12.0),
        makeWeight(id: 3, recordedAt: DateTime(2026, 12, 20), weightKg: 12.0),
      ];
      expect(WeightGoalCalculator.weeklyRateKg(entries), closeTo(0.0, 1e-9));
    });

    test('computes ordinary least-squares slope for noisy data', () {
      // Days: 0, 7, 14, 21; Weights: 20.0, 19.8, 19.1, 18.7
      // meanX = 10.5, meanY = 19.4
      // covXY = (-10.5)(0.6)+(-3.5)(0.4)+(3.5)(-0.3)+(10.5)(-0.7) = -16.1
      // varX = 110.25+12.25+12.25+110.25 = 245.0
      // slopePerWeek = (-16.1 / 245.0) * 7 = -0.46
      final entries = [
        makeWeight(id: 1, recordedAt: DateTime(2026, 12, 1), weightKg: 20.0),
        makeWeight(id: 2, recordedAt: DateTime(2026, 12, 8), weightKg: 19.8),
        makeWeight(id: 3, recordedAt: DateTime(2026, 12, 15), weightKg: 19.1),
        makeWeight(id: 4, recordedAt: DateTime(2026, 12, 22), weightKg: 18.7),
      ];
      expect(WeightGoalCalculator.weeklyRateKg(entries), closeTo(-0.46, 1e-9));
    });
  });

  group('WeightGoalCalculator.projectedDateToTarget', () {
    test('returns now calendar date when already at target', () {
      final projected = WeightGoalCalculator.projectedDateToTarget(
        currentKg: 15.0,
        targetKg: 15.0,
        weeklyRateKg: 0.0,
        now: DateTime(2026, 12, 5, 14, 30),
      );
      expect(projected, DateTime(2026, 12, 5));
    });

    test('projects date for weight-loss goal', () {
      final projected = WeightGoalCalculator.projectedDateToTarget(
        currentKg: 20.0,
        targetKg: 18.0,
        weeklyRateKg: -0.5,
        now: DateTime(2026, 12, 1),
      );
      expect(projected, DateTime(2026, 12, 29));
    });

    test('projects date for weight-gain goal', () {
      final projected = WeightGoalCalculator.projectedDateToTarget(
        currentKg: 4.0,
        targetKg: 5.0,
        weeklyRateKg: 0.5,
        now: DateTime(2026, 12, 1),
      );
      expect(projected, DateTime(2026, 12, 15));
    });

    test('returns null when rate is zero or in the wrong direction', () {
      expect(
        WeightGoalCalculator.projectedDateToTarget(
          currentKg: 20.0,
          targetKg: 18.0,
          weeklyRateKg: 0.0,
          now: baseDate,
        ),
        isNull,
      );
      expect(
        WeightGoalCalculator.projectedDateToTarget(
          currentKg: 20.0,
          targetKg: 18.0,
          weeklyRateKg: 0.2,
          now: baseDate,
        ),
        isNull,
      );
      expect(
        WeightGoalCalculator.projectedDateToTarget(
          currentKg: 10.0,
          targetKg: 12.0,
          weeklyRateKg: -0.3,
          now: baseDate,
        ),
        isNull,
      );
    });

    test('returns null for non-finite or excessively distant projections', () {
      expect(
        WeightGoalCalculator.projectedDateToTarget(
          currentKg: 20.0,
          targetKg: 18.0,
          weeklyRateKg: double.nan,
          now: baseDate,
        ),
        isNull,
      );
      expect(
        WeightGoalCalculator.projectedDateToTarget(
          currentKg: 20.0,
          targetKg: 10.0,
          weeklyRateKg: -0.0001,
          now: baseDate,
        ),
        isNull,
      );
    });

    test('preserves UTC timezone on projected date', () {
      final projected = WeightGoalCalculator.projectedDateToTarget(
        currentKg: 20.0,
        targetKg: 19.0,
        weeklyRateKg: -1.0,
        now: DateTime.utc(2026, 12, 1, 10, 0),
      );
      expect(projected, DateTime.utc(2026, 12, 8));
      expect(projected!.isUtc, isTrue);
    });
  });

  group('WeightGoalCalculator.isOnTrack', () {
    test('returns false when goal is inactive', () {
      final goal = makeGoal(isActive: false, targetDate: DateTime(2026, 12, 21));
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: goal,
          currentKg: 15.0,
          now: DateTime(2026, 12, 11),
        ),
        isFalse,
      );
    });

    test('evaluates dated weight-loss goal against linear elapsed pace', () {
      final goal = makeGoal(
        startWeightKg: 20.0,
        targetWeightKg: 10.0,
        createdAt: DateTime(2026, 12, 1),
        targetDate: DateTime(2026, 12, 21),
      );
      // Day 10 of 20 -> expected 50% progress (15.0 kg)
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: goal,
          currentKg: 15.0,
          now: DateTime(2026, 12, 11),
        ),
        isTrue,
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: goal,
          currentKg: 14.0,
          now: DateTime(2026, 12, 11),
        ),
        isTrue,
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: goal,
          currentKg: 16.0,
          now: DateTime(2026, 12, 11),
        ),
        isFalse,
      );
    });

    test('evaluates dated weight-gain goal against linear elapsed pace', () {
      final goal = makeGoal(
        startWeightKg: 10.0,
        targetWeightKg: 20.0,
        createdAt: DateTime(2026, 12, 1),
        targetDate: DateTime(2026, 12, 21),
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: goal,
          currentKg: 15.0,
          now: DateTime(2026, 12, 11),
        ),
        isTrue,
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: goal,
          currentKg: 14.0,
          now: DateTime(2026, 12, 11),
        ),
        isFalse,
      );
    });

    test('handles past targetDate depending on whether target was reached', () {
      final goal = makeGoal(
        startWeightKg: 20.0,
        targetWeightKg: 15.0,
        createdAt: DateTime(2026, 12, 1),
        targetDate: DateTime(2026, 12, 15),
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: goal,
          currentKg: 15.0,
          now: DateTime(2026, 12, 20),
        ),
        isTrue,
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: goal,
          currentKg: 14.5,
          now: DateTime(2026, 12, 20),
        ),
        isTrue,
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: goal,
          currentKg: 16.0,
          now: DateTime(2026, 12, 20),
        ),
        isFalse,
      );
    });

    test('handles open-ended goal by checking non-regression', () {
      final lossGoal = makeGoal(
        startWeightKg: 20.0,
        targetWeightKg: 15.0,
        targetDate: null,
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: lossGoal,
          currentKg: 18.0,
          now: DateTime(2027, 1, 1),
        ),
        isTrue,
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: lossGoal,
          currentKg: 21.0,
          now: DateTime(2027, 1, 1),
        ),
        isFalse,
      );
    });

    test('handles maintain goal within +/-5% tolerance', () {
      final maintain = makeGoal(
        startWeightKg: 10.0,
        targetWeightKg: 10.0,
        targetDate: DateTime(2027, 1, 1),
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: maintain,
          currentKg: 10.5,
          now: DateTime(2026, 12, 15),
        ),
        isTrue,
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: maintain,
          currentKg: 9.5,
          now: DateTime(2026, 12, 15),
        ),
        isTrue,
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: maintain,
          currentKg: 10.6,
          now: DateTime(2026, 12, 15),
        ),
        isFalse,
      );
    });

    test('handles targetDate on or before createdAt when target not met', () {
      final inverted = makeGoal(
        startWeightKg: 20.0,
        targetWeightKg: 15.0,
        createdAt: DateTime(2026, 12, 10),
        targetDate: DateTime(2026, 12, 5),
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: inverted,
          currentKg: 18.0,
          now: DateTime(2026, 12, 10),
        ),
        isFalse,
      );
    });

    test('handles evaluation before or on start date', () {
      final goal = makeGoal(
        startWeightKg: 20.0,
        targetWeightKg: 15.0,
        createdAt: DateTime(2026, 12, 10),
        targetDate: DateTime(2026, 12, 30),
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: goal,
          currentKg: 20.0,
          now: DateTime(2026, 12, 10),
        ),
        isTrue,
      );
      expect(
        WeightGoalCalculator.isOnTrack(
          goal: goal,
          currentKg: 21.0,
          now: DateTime(2026, 12, 9),
        ),
        isFalse,
      );
    });
  });

  group('WeightGoalCalculator.healthyRangeKg', () {
    test('returns idealKg +/- 10% record', () {
      final (minKg, maxKg) = WeightGoalCalculator.healthyRangeKg(idealKg: 20.0);
      expect(minKg, closeTo(18.0, 1e-9));
      expect(maxKg, closeTo(22.0, 1e-9));
    });

    test('supports very small ideal weights', () {
      final (minKg, maxKg) = WeightGoalCalculator.healthyRangeKg(idealKg: 0.2);
      expect(minKg, closeTo(0.18, 1e-9));
      expect(maxKg, closeTo(0.22, 1e-9));
    });

    test('throws on non-positive or non-finite idealKg', () {
      expect(
        () => WeightGoalCalculator.healthyRangeKg(idealKg: 0),
        throwsArgumentError,
      );
      expect(
        () => WeightGoalCalculator.healthyRangeKg(idealKg: -5),
        throwsArgumentError,
      );
      expect(
        () => WeightGoalCalculator.healthyRangeKg(idealKg: double.nan),
        throwsArgumentError,
      );
    });
  });

  group('WeightGoalCalculator.classifyWeight', () {
    test('classifies under, healthy, over, and obese accurately', () {
      expect(
        WeightGoalCalculator.classifyWeight(currentKg: 8.99, idealKg: 10.0),
        WeightClassification.under,
      );
      expect(
        WeightGoalCalculator.classifyWeight(currentKg: 9.0, idealKg: 10.0),
        WeightClassification.healthy,
      );
      expect(
        WeightGoalCalculator.classifyWeight(currentKg: 10.0, idealKg: 10.0),
        WeightClassification.healthy,
      );
      expect(
        WeightGoalCalculator.classifyWeight(currentKg: 11.0, idealKg: 10.0),
        WeightClassification.healthy,
      );
      expect(
        WeightGoalCalculator.classifyWeight(currentKg: 11.5, idealKg: 10.0),
        WeightClassification.over,
      );
      expect(
        WeightGoalCalculator.classifyWeight(currentKg: 11.99, idealKg: 10.0),
        WeightClassification.over,
      );
      expect(
        WeightGoalCalculator.classifyWeight(currentKg: 12.0, idealKg: 10.0),
        WeightClassification.obese,
      );
      expect(
        WeightGoalCalculator.classifyWeight(currentKg: 15.0, idealKg: 10.0),
        WeightClassification.obese,
      );
    });

    test('handles exact floating-point boundaries for non-decimal ideal weights', () {
      expect(
        WeightGoalCalculator.classifyWeight(currentKg: 3.3, idealKg: 3.0),
        WeightClassification.healthy,
      );
      expect(
        WeightGoalCalculator.classifyWeight(currentKg: 3.6, idealKg: 3.0),
        WeightClassification.obese,
      );
    });

    test('throws on non-positive or non-finite inputs', () {
      expect(
        () => WeightGoalCalculator.classifyWeight(currentKg: 0, idealKg: 10),
        throwsArgumentError,
      );
      expect(
        () => WeightGoalCalculator.classifyWeight(currentKg: 10, idealKg: -1),
        throwsArgumentError,
      );
    });
  });
}
