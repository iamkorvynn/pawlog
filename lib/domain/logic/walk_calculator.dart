import '../models/walk.dart';

/// Pure energy, pace, distance conversion, formatting, and guidance calculator
/// for walks and pet exercise.
abstract final class WalkCalculator {
  /// Exact international conversion factor from miles to kilometers.
  static const double kmPerMile = 1.609344;

  static const int _puppyWarningMinutes = 45;
  static const double _puppyWarningKm = 3.0;
  static const int _seniorWarningMinutes = 60;
  static const double _seniorWarningKm = 5.0;
  static const int _veryLongWarningMinutes = 180;
  static const double _veryLongWarningKm = 20.0;
  static const double _fastSpeedWarningKmh = 12.0;

  /// Estimates calories burned during a walk using:
  /// `weightKg * distanceKm * intensity.kcalPerKgPerKm`.
  ///
  /// Throws [ArgumentError] when [weightKg] is non-positive or non-finite,
  /// [distanceKm] is negative or non-finite, or the result overflows finite range.
  static double estimatedKcal({
    required double weightKg,
    required double distanceKm,
    required WalkIntensity intensity,
  }) {
    _requirePositiveFinite(weightKg, 'weightKg');
    _requireNonNegativeFinite(distanceKm, 'distanceKm');
    final result = weightKg * distanceKm * intensity.kcalPerKgPerKm;
    _requireFiniteResult(result, 'estimatedKcal');
    return result;
  }

  /// Computes distance in kilometers covered over [durationMinutes] at
  /// [paceMinPerKm] minutes per kilometer.
  ///
  /// Throws [ArgumentError] when [durationMinutes] is negative or
  /// [paceMinPerKm] is non-positive or non-finite.
  static double distanceFromPace({
    required int durationMinutes,
    required double paceMinPerKm,
  }) {
    if (durationMinutes < 0) {
      throw ArgumentError.value(
        durationMinutes,
        'durationMinutes',
        'Must not be negative.',
      );
    }
    _requirePositiveFinite(paceMinPerKm, 'paceMinPerKm');
    final result = durationMinutes / paceMinPerKm;
    _requireFiniteResult(result, 'distanceFromPace');
    return result;
  }

  /// Computes duration in minutes required to cover [distanceKm] at
  /// [paceMinPerKm] minutes per kilometer.
  ///
  /// Throws [ArgumentError] when [distanceKm] is negative or non-finite, or
  /// when [paceMinPerKm] is non-positive or non-finite.
  static double durationForDistance({
    required double distanceKm,
    required double paceMinPerKm,
  }) {
    _requireNonNegativeFinite(distanceKm, 'distanceKm');
    _requirePositiveFinite(paceMinPerKm, 'paceMinPerKm');
    final result = distanceKm * paceMinPerKm;
    _requireFiniteResult(result, 'durationForDistance');
    return result;
  }

  /// Converts kilometers to miles using the exact factor `1.609344` km/mi.
  static double kmToMiles(double km) {
    _requireFinite(km, 'km');
    return km / kmPerMile;
  }

  /// Converts miles to kilometers using the exact factor `1.609344` km/mi.
  static double milesToKm(double miles) {
    _requireFinite(miles, 'miles');
    return miles * kmPerMile;
  }

  /// Formats [km] to at most one decimal place with trailing `.0` trimmed
  /// (e.g. `"5 km"`, `"3.2 km"`, or `"3.1 mi"` when [useMiles] is `true`).
  ///
  /// Throws [ArgumentError] when [km] is non-finite.
  static String formatDistance(double km, {bool useMiles = false}) {
    _requireFinite(km, 'km');
    final value = useMiles ? kmToMiles(km) : km;
    final unit = useMiles ? 'mi' : 'km';
    final trimmed = _trimTrailingZero(value.toStringAsFixed(1));
    final normalized = trimmed == '-0' ? '0' : trimmed;
    return '$normalized $unit';
  }

  /// Formats [minutes] as `"45m"` under one hour or `"1h 05m"` at one hour
  /// and above. Non-positive values format as `"0m"`.
  static String formatDuration(int minutes) {
    if (minutes <= 0) return '0m';
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes.toString().padLeft(2, '0')}m';
  }

  /// Returns a general-guidance daily exercise target in minutes based on
  /// [speciesLabel] and optional [ageYears].
  ///
  /// These figures are general guidance only—not veterinary advice. Individual
  /// needs vary substantially by breed, size, health, and weather, so consult
  /// a veterinarian for tailored exercise plans.
  ///
  /// Baseline guidance (adult / young / senior):
  /// - Dog: 60 min / 30 min (< 1 yr) / 40 min (>= 8 yrs)
  /// - Cat: 20 min / 15 min (< 1 yr) / 12 min (>= 10 yrs)
  /// - Bird: 30 min / 20 min (< 1 yr) / 20 min (>= 10 yrs)
  /// - Small pet: 20 min / 10 min (< 0.5 yr) / 12 min (>= 3 yrs)
  /// - Fish: 0 min
  /// - Other / unknown: 30 min / 20 min (< 1 yr) / 20 min (>= 8 yrs)
  static int recommendedDailyMinutes({
    required String speciesLabel,
    double? ageYears,
  }) {
    final normalized = speciesLabel.trim().toLowerCase();
    final validAge =
        ageYears != null && ageYears.isFinite && ageYears >= 0 ? ageYears : null;

    switch (normalized) {
      case 'dog':
        if (validAge != null && validAge < 1.0) return 30;
        if (validAge != null && validAge >= 8.0) return 40;
        return 60;
      case 'cat':
        if (validAge != null && validAge < 1.0) return 15;
        if (validAge != null && validAge >= 10.0) return 12;
        return 20;
      case 'bird':
        if (validAge != null && validAge < 1.0) return 20;
        if (validAge != null && validAge >= 10.0) return 20;
        return 30;
      case 'small pet':
      case 'small_pet':
      case 'smallpet':
        if (validAge != null && validAge < 0.5) return 10;
        if (validAge != null && validAge >= 3.0) return 12;
        return 20;
      case 'fish':
        return 0;
      default:
        if (validAge != null && validAge < 1.0) return 20;
        if (validAge != null && validAge >= 8.0) return 20;
        return 30;
    }
  }

  /// Returns human-readable safety and pacing warnings for a walk session, or
  /// an empty list when values fall within typical general-guidance ranges.
  static List<String> intensityWarnings({
    required int durationMinutes,
    required double distanceKm,
    double? ageYears,
  }) {
    final warnings = <String>[];
    final validDuration = durationMinutes > 0;
    final validDistance = distanceKm.isFinite && distanceKm >= 0;
    final validAge =
        ageYears != null && ageYears.isFinite && ageYears >= 0 ? ageYears : null;

    if (!validDuration) {
      warnings.add(
        'Duration should be greater than 0 minutes — double-check the session length.',
      );
    }

    if (!validDistance) {
      warnings.add(
        'Distance must be a valid non-negative number — double-check the logged distance.',
      );
    }

    if (validAge != null && validAge < 1.0) {
      if ((validDuration && durationMinutes > _puppyWarningMinutes) ||
          (validDistance && distanceKm > _puppyWarningKm)) {
        warnings.add(
          'Long session for a young pet (< 1 year) — shorter walks help protect growing joints; check with your vet.',
        );
      }
    } else if (validAge != null && validAge >= 8.0) {
      if ((validDuration && durationMinutes > _seniorWarningMinutes) ||
          (validDistance && distanceKm > _seniorWarningKm)) {
        warnings.add(
          'Extended session for a senior pet — watch for fatigue or stiffness and check with your vet.',
        );
      }
    }

    if (validDuration && durationMinutes > _veryLongWarningMinutes) {
      warnings.add(
        'Very long session (> 3 hours) — bring water, schedule rest breaks, and check with your vet if unaccustomed.',
      );
    }

    if (validDistance && distanceKm > _veryLongWarningKm) {
      warnings.add(
        'Very long distance (> 20 km) — ensure gradual conditioning, hydration, and paw checks.',
      );
    }

    if (validDuration && validDistance && distanceKm > 0) {
      final speedKmh = distanceKm / (durationMinutes / 60.0);
      if (speedKmh > _fastSpeedWarningKmh) {
        warnings.add(
          'Unusually fast average pace (${speedKmh.toStringAsFixed(1)} km/h) — verify the distance and duration.',
        );
      }
    }

    return warnings;
  }

  static String _trimTrailingZero(String value) {
    if (!value.contains('.')) return value;
    var result = value;
    while (result.endsWith('0')) {
      result = result.substring(0, result.length - 1);
    }
    if (result.endsWith('.')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }

  static void _requireFinite(double value, String name) {
    if (!value.isFinite) {
      throw ArgumentError.value(value, name, 'Must be a finite number.');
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

  static void _requirePositiveFinite(double value, String name) {
    if (!value.isFinite || value <= 0) {
      throw ArgumentError.value(
        value,
        name,
        'Must be a positive finite number.',
      );
    }
  }

  static void _requireFiniteResult(double value, String context) {
    if (!value.isFinite) {
      throw ArgumentError('Computed $context overflows finite range.');
    }
  }
}
