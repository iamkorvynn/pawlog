import '../models/body_condition.dart';
import '../models/pet_records.dart';
import 'date_utils.dart';

/// Weight classification relative to an ideal body weight.
enum WeightClassification {
  under,
  healthy,
  over,
  obese;

  String get label {
    switch (this) {
      case WeightClassification.under:
        return 'Underweight';
      case WeightClassification.healthy:
        return 'Healthy';
      case WeightClassification.over:
        return 'Overweight';
      case WeightClassification.obese:
        return 'Obese';
    }
  }
}

/// Pure calculations for pet weight goals, rates, projections, and ranges.
abstract final class WeightGoalCalculator {
  static const double _epsilon = 1e-9;
  static const double _ratioEpsilon = 1e-12;
  static const double _maintainToleranceFraction = 0.05;
  static const int _maxProjectedDays = 36500;

  /// Progress toward [targetKg] clamped to `[0.0, 1.0]`.
  ///
  /// Handles loss (`targetKg < startKg`), gain (`targetKg > startKg`), and
  /// maintain (`targetKg == startKg`) goals. Throws [ArgumentError] for
  /// non-positive or non-finite inputs.
  static double progressRatio({
    required double startKg,
    required double currentKg,
    required double targetKg,
  }) {
    _requirePositiveFinite(startKg, 'startKg');
    _requirePositiveFinite(currentKg, 'currentKg');
    _requirePositiveFinite(targetKg, 'targetKg');

    final total = targetKg - startKg;
    if (total.abs() < _epsilon) {
      return (currentKg - targetKg).abs() < _epsilon ? 1.0 : 0.0;
    }

    final ratio = (currentKg - startKg) / total;
    if (ratio <= 0.0) return 0.0;
    if (ratio >= 1.0) return 1.0;
    return ratio;
  }

  /// Signed weight delta remaining to reach [targetKg] (`targetKg - currentKg`).
  ///
  /// Negative values indicate weight to lose; positive values indicate weight
  /// to gain. Throws [ArgumentError] for non-positive or non-finite inputs.
  static double remainingKg({
    required double currentKg,
    required double targetKg,
  }) {
    _requirePositiveFinite(currentKg, 'currentKg');
    _requirePositiveFinite(targetKg, 'targetKg');
    return targetKg - currentKg;
  }

  /// Percentage change from [fromKg] to [toKg].
  ///
  /// Throws [ArgumentError] for non-positive or non-finite inputs.
  static double percentChange({
    required double fromKg,
    required double toKg,
  }) {
    _requirePositiveFinite(fromKg, 'fromKg');
    _requirePositiveFinite(toKg, 'toKg');
    return ((toKg - fromKg) / fromKg) * 100.0;
  }

  /// Ordinary least-squares linear regression slope in kg per week.
  ///
  /// Returns `null` when fewer than two entries exist, when all entries fall
  /// on the same calendar day, or when the slope is non-finite.
  static double? weeklyRateKg(List<WeightEntryRecord> entries) {
    if (entries.length < 2) return null;

    final sorted = [...entries]
      ..sort((a, b) {
        final cmp = a.recordedAt.compareTo(b.recordedAt);
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

    if (PawDateUtils.daysBetween(
          sorted.first.recordedAt,
          sorted.last.recordedAt,
        ) ==
        0) {
      return null;
    }

    final origin = _toWallUtc(sorted.first.recordedAt);
    final count = sorted.length;
    final xs = List<double>.filled(count, 0.0);
    final ys = List<double>.filled(count, 0.0);
    var sumX = 0.0;
    var sumY = 0.0;

    for (var i = 0; i < count; i++) {
      final x = _toWallUtc(sorted[i].recordedAt).difference(origin).inMicroseconds /
          Duration.microsecondsPerDay;
      final y = sorted[i].weightKg;
      xs[i] = x;
      ys[i] = y;
      sumX += x;
      sumY += y;
    }

    final meanX = sumX / count;
    final meanY = sumY / count;
    var covXY = 0.0;
    var varX = 0.0;

    for (var i = 0; i < count; i++) {
      final dx = xs[i] - meanX;
      covXY += dx * (ys[i] - meanY);
      varX += dx * dx;
    }

    if (varX <= 0.0) return null;
    final slopePerWeek = (covXY / varX) * 7.0;
    if (!slopePerWeek.isFinite) return null;
    return slopePerWeek;
  }

  /// Projects the calendar date when [targetKg] would be reached from
  /// [currentKg] at [weeklyRateKg], starting from [now].
  ///
  /// Returns the calendar date of [now] when already at target. Returns `null`
  /// when inputs are invalid, the rate is zero, the rate moves away from the
  /// target, or the projection exceeds 100 years.
  static DateTime? projectedDateToTarget({
    required double currentKg,
    required double targetKg,
    required double weeklyRateKg,
    required DateTime now,
  }) {
    if (!currentKg.isFinite ||
        currentKg <= 0 ||
        !targetKg.isFinite ||
        targetKg <= 0 ||
        !weeklyRateKg.isFinite) {
      return null;
    }

    final diff = targetKg - currentKg;
    if (diff.abs() < _epsilon) {
      return _dateOnlyPreservingZone(now, 0);
    }

    if (weeklyRateKg.abs() < _epsilon) return null;
    if (diff > 0 && weeklyRateKg <= 0) return null;
    if (diff < 0 && weeklyRateKg >= 0) return null;

    final weeksNeeded = diff / weeklyRateKg;
    if (!weeksNeeded.isFinite || weeksNeeded < 0) return null;
    final rawDays = weeksNeeded * 7.0;
    if (!rawDays.isFinite || rawDays > _maxProjectedDays) return null;

    return _dateOnlyPreservingZone(now, rawDays.round());
  }

  /// Returns whether [currentKg] is on track for [goal] at [now].
  ///
  /// Inactive goals always return `false`. Maintain goals are on track when
  /// within ±5% of the target weight. Dated goals compare actual progress
  /// against linear elapsed time between `goal.createdAt` and
  /// `goal.targetDate`.
  static bool isOnTrack({
    required WeightGoalRecord goal,
    required double currentKg,
    required DateTime now,
  }) {
    if (!goal.isActive) return false;
    if (!currentKg.isFinite ||
        currentKg <= 0 ||
        !goal.startWeightKg.isFinite ||
        goal.startWeightKg <= 0 ||
        !goal.targetWeightKg.isFinite ||
        goal.targetWeightKg <= 0) {
      return false;
    }

    final totalDelta = goal.targetWeightKg - goal.startWeightKg;
    if (totalDelta.abs() < _epsilon) {
      final driftFraction =
          (currentKg - goal.targetWeightKg).abs() / goal.targetWeightKg;
      return driftFraction <= _maintainToleranceFraction + _ratioEpsilon;
    }

    final isLoss = totalDelta < 0;
    if (isLoss && currentKg <= goal.targetWeightKg + _epsilon) return true;
    if (!isLoss && currentKg >= goal.targetWeightKg - _epsilon) return true;

    final targetDate = goal.targetDate;
    if (targetDate == null) {
      return isLoss
          ? currentKg <= goal.startWeightKg + _epsilon
          : currentKg >= goal.startWeightKg - _epsilon;
    }

    final totalDays = PawDateUtils.daysBetween(goal.createdAt, targetDate);
    if (totalDays <= 0) return false;

    final elapsedDays = PawDateUtils.daysBetween(goal.createdAt, now);
    if (elapsedDays <= 0) {
      return isLoss
          ? currentKg <= goal.startWeightKg + _epsilon
          : currentKg >= goal.startWeightKg - _epsilon;
    }
    if (elapsedDays >= totalDays) return false;

    final expectedProgress = elapsedDays / totalDays;
    final actualProgress = progressRatio(
      startKg: goal.startWeightKg,
      currentKg: currentKg,
      targetKg: goal.targetWeightKg,
    );
    return actualProgress + _epsilon >= expectedProgress;
  }

  /// Returns the healthy weight range as `(minKg, maxKg)` for `idealKg ± 10%`.
  ///
  /// Throws [ArgumentError] for non-positive or non-finite [idealKg].
  static (double, double) healthyRangeKg({required double idealKg}) {
    _requirePositiveFinite(idealKg, 'idealKg');
    return (idealKg * 0.9, idealKg * 1.1);
  }

  /// Classifies [currentKg] relative to [idealKg].
  ///
  /// - `under`: below 90% of ideal
  /// - `healthy`: 90% to 110% of ideal (inclusive)
  /// - `over`: above 110% and below 120% of ideal
  /// - `obese`: 120% of ideal or higher
  ///
  /// Throws [ArgumentError] for non-positive or non-finite inputs.
  static WeightClassification classifyWeight({
    required double currentKg,
    required double idealKg,
  }) {
    _requirePositiveFinite(currentKg, 'currentKg');
    _requirePositiveFinite(idealKg, 'idealKg');

    final ratio = currentKg / idealKg;
    if (ratio < 0.9 - _ratioEpsilon) return WeightClassification.under;
    if (ratio <= 1.1 + _ratioEpsilon) return WeightClassification.healthy;
    if (ratio < 1.2 - _ratioEpsilon) return WeightClassification.over;
    return WeightClassification.obese;
  }

  static DateTime _toWallUtc(DateTime dt) => DateTime.utc(
        dt.year,
        dt.month,
        dt.day,
        dt.hour,
        dt.minute,
        dt.second,
        dt.millisecond,
        dt.microsecond,
      );

  static DateTime _dateOnlyPreservingZone(DateTime dt, int addDays) {
    return dt.isUtc
        ? DateTime.utc(dt.year, dt.month, dt.day + addDays)
        : DateTime(dt.year, dt.month, dt.day + addDays);
  }

  static void _requirePositiveFinite(double value, String name) {
    if (!value.isFinite || value <= 0) {
      throw ArgumentError.value(value, name, 'Must be a positive finite number.');
    }
  }
}
