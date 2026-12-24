import '../models/medication.dart';

/// Pure medication dosage, schedule, adherence, and safety-warning calculator.
abstract final class DosageCalculator {
  static const double _smallWeightWarningThresholdKg = 0.5;
  static const double _largeWeightWarningThresholdKg = 100.0;

  /// Calculates the target dose in milligrams for [weightKg] at [mgPerKg].
  ///
  /// Throws [ArgumentError] when either input is non-positive or non-finite,
  /// or when the computed value overflows.
  static double doseMg({
    required double weightKg,
    required double mgPerKg,
  }) {
    _requirePositiveFinite(weightKg, 'weightKg');
    _requirePositiveFinite(mgPerKg, 'mgPerKg');
    final result = weightKg * mgPerKg;
    if (!result.isFinite) {
      throw ArgumentError('Computed dose overflows finite range.');
    }
    return result;
  }

  /// Calculates the liquid volume in milliliters for [doseMg] at
  /// [concentrationMgPerMl].
  ///
  /// Throws [ArgumentError] when either input is non-positive or non-finite,
  /// or when the computed value overflows.
  static double volumeMl({
    required double doseMg,
    required double concentrationMgPerMl,
  }) {
    _requirePositiveFinite(doseMg, 'doseMg');
    _requirePositiveFinite(concentrationMgPerMl, 'concentrationMgPerMl');
    final result = doseMg / concentrationMgPerMl;
    if (!result.isFinite) {
      throw ArgumentError('Computed volume overflows finite range.');
    }
    return result;
  }

  /// Calculates the exact fractional number of tablets needed for [doseMg].
  ///
  /// Throws [ArgumentError] when either input is non-positive or non-finite,
  /// or when the computed value overflows.
  static double tabletsNeeded({
    required double doseMg,
    required double tabletStrengthMg,
  }) {
    _requirePositiveFinite(doseMg, 'doseMg');
    _requirePositiveFinite(tabletStrengthMg, 'tabletStrengthMg');
    final result = doseMg / tabletStrengthMg;
    if (!result.isFinite) {
      throw ArgumentError('Computed tablet count overflows finite range.');
    }
    return result;
  }

  /// Rounds the required tablet count to the nearest quarter tablet, with a
  /// minimum of `0.25` whenever [doseMg] is greater than zero.
  ///
  /// Returns `0.0` when [doseMg] is `0`. Throws [ArgumentError] for negative
  /// or non-finite inputs or non-positive [tabletStrengthMg].
  static double roundedTablets({
    required double doseMg,
    required double tabletStrengthMg,
  }) {
    _requireNonNegativeFinite(doseMg, 'doseMg');
    _requirePositiveFinite(tabletStrengthMg, 'tabletStrengthMg');
    if (doseMg == 0) return 0.0;
    final exact = doseMg / tabletStrengthMg;
    final rounded = (exact * 4).round() / 4.0;
    return rounded < 0.25 ? 0.25 : rounded;
  }

  /// Total milligrams administered per 24-hour day.
  static double dailyDoseMg({
    required double doseMg,
    required int frequencyHours,
  }) {
    _requirePositiveFinite(doseMg, 'doseMg');
    return dosesPerDay(frequencyHours) * doseMg;
  }

  /// Number of scheduled doses per 24-hour day.
  static double dosesPerDay(int frequencyHours) {
    _requirePositiveFrequency(frequencyHours);
    return 24.0 / frequencyHours;
  }

  /// Next scheduled dose timestamp after [lastGivenAt].
  static DateTime nextDoseAt({
    required DateTime lastGivenAt,
    required int frequencyHours,
  }) {
    _requirePositiveFrequency(frequencyHours);
    return lastGivenAt.add(Duration(hours: frequencyHours));
  }

  /// Returns whether a dose is currently due at [now].
  ///
  /// A dose is due when it has never been given and `now >= startDate`, or
  /// when `now >= nextDoseAt(lastGivenAt, frequencyHours)`.
  static bool isDoseDue({
    required DateTime now,
    DateTime? lastGivenAt,
    required int frequencyHours,
    required DateTime startDate,
  }) {
    _requirePositiveFrequency(frequencyHours);
    if (lastGivenAt == null) {
      return !now.isBefore(startDate);
    }
    final next = nextDoseAt(
      lastGivenAt: lastGivenAt,
      frequencyHours: frequencyHours,
    );
    return !now.isBefore(next);
  }

  /// Computes adherence ratio in `[0.0, 1.0]` as `given / (given + missed)`.
  ///
  /// Skipped doses are excluded. Returns `1.0` when there are no given or
  /// missed doses.
  static double adherenceRate(List<MedicationDoseRecord> doses) {
    var given = 0;
    var missed = 0;
    for (final dose in doses) {
      switch (dose.status) {
        case DoseStatus.given:
          given += 1;
        case DoseStatus.missed:
          missed += 1;
        case DoseStatus.skipped:
          break;
      }
    }
    final counted = given + missed;
    if (counted == 0) return 1.0;
    return given / counted;
  }

  /// Returns the number of scheduled doses remaining in [plan], floored at `0`,
  /// or `null` when the plan is open-ended.
  ///
  /// Total scheduled doses equals `ceil(course duration hours / frequencyHours)`.
  static int? remainingDoses({
    required MedicationPlanRecord plan,
    required int dosesGiven,
  }) {
    final end = plan.endDate;
    if (end == null) return null;
    _requirePositiveFrequency(plan.frequencyHours);

    final durationMicros = end.difference(plan.startDate).inMicroseconds;
    if (durationMicros <= 0) return 0;

    final intervalMicros = plan.frequencyHours * Duration.microsecondsPerHour;
    final totalScheduled = (durationMicros + intervalMicros - 1) ~/ intervalMicros;
    final clampedGiven = dosesGiven < 0 ? 0 : dosesGiven;
    final remaining = totalScheduled - clampedGiven;
    return remaining < 0 ? 0 : remaining;
  }

  /// Elapsed fraction of a finite medication course in `[0.0, 1.0]`.
  ///
  /// Returns `0.0` for open-ended plans.
  static double courseProgress({
    required MedicationPlanRecord plan,
    required DateTime now,
  }) {
    final end = plan.endDate;
    if (end == null) return 0.0;

    final totalMicros = end.difference(plan.startDate).inMicroseconds;
    if (totalMicros <= 0) {
      return !now.isBefore(plan.startDate) ? 1.0 : 0.0;
    }

    final elapsedMicros = now.difference(plan.startDate).inMicroseconds;
    if (elapsedMicros <= 0) return 0.0;
    if (elapsedMicros >= totalMicros) return 1.0;
    return elapsedMicros / totalMicros;
  }

  /// Rounds [ml] to the nearest `0.05` mL increment, with a minimum of `0.05`
  /// whenever [ml] is greater than zero.
  ///
  /// Returns `0.0` when [ml] is `0`. Throws [ArgumentError] for negative or
  /// non-finite values.
  static double roundToMeasurableMl(double ml) {
    _requireNonNegativeFinite(ml, 'ml');
    if (ml == 0) return 0.0;
    final rounded = (ml * 20).round() / 20.0;
    return rounded < 0.05 ? 0.05 : rounded;
  }

  /// Returns human-readable safety warnings for the supplied dosing inputs, or
  /// an empty list when values fall within routine ranges.
  static List<String> warnings({
    required double weightKg,
    required double mgPerKg,
    double? maxMgPerKg,
  }) {
    final messages = <String>[];

    if (!weightKg.isFinite || weightKg <= 0) {
      messages.add(
        'Weight must be a positive number; check with your vet before dosing.',
      );
    } else if (weightKg < _smallWeightWarningThresholdKg) {
      messages.add(
        'Very small body weight (< 0.5 kg) — double-check the measurement and check with your vet.',
      );
    } else if (weightKg > _largeWeightWarningThresholdKg) {
      messages.add(
        'Very large body weight (> 100 kg) — double-check the unit and check with your vet.',
      );
    }

    if (!mgPerKg.isFinite || mgPerKg <= 0) {
      messages.add(
        'Dose per kg must be a positive number; check with your vet before dosing.',
      );
    } else if (maxMgPerKg != null &&
        maxMgPerKg.isFinite &&
        maxMgPerKg > 0 &&
        mgPerKg > maxMgPerKg) {
      messages.add(
        'Dose rate ($mgPerKg mg/kg) exceeds the reference maximum ($maxMgPerKg mg/kg) — check with your vet.',
      );
    }

    return messages;
  }

  static void _requirePositiveFinite(double value, String name) {
    if (!value.isFinite || value <= 0) {
      throw ArgumentError.value(value, name, 'Must be a positive finite number.');
    }
  }

  static void _requireNonNegativeFinite(double value, String name) {
    if (!value.isFinite || value < 0) {
      throw ArgumentError.value(
        value,
        name,
        'Must be a non-negative finite number.',
      );
    }
  }

  static void _requirePositiveFrequency(int frequencyHours) {
    if (frequencyHours <= 0) {
      throw ArgumentError.value(
        frequencyHours,
        'frequencyHours',
        'Must be greater than 0.',
      );
    }
  }
}
