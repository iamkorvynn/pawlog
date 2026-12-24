import 'date_utils.dart';

/// Pure inline validation functions for health diary entries.
abstract final class HealthValidators {
  static const double minTemperatureC = 30.0;
  static const double maxTemperatureC = 45.0;
  static const int maxNotesLength = 1000;
  static const int maxFutureDays = 1;

  /// Validates an optional temperature reading in °C (`30..45` inclusive).
  static String? validateTemperature(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid temperature.';
    }
    if (parsed < minTemperatureC || parsed > maxTemperatureC) {
      return 'Temperature must be between '
          '${minTemperatureC.toInt()} and ${maxTemperatureC.toInt()} °C.';
    }
    return null;
  }

  /// Validates optional observation notes (max [maxNotesLength] characters).
  static String? validateNotes(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxNotesLength) {
      return 'Notes must be $maxNotesLength characters or fewer.';
    }
    return null;
  }

  /// Ensures [observedAt] is not more than [maxFutureDays] calendar day after
  /// [now].
  static String? validateObservedAt(DateTime observedAt, DateTime now) {
    final daysAhead = PawDateUtils.daysBetween(now, observedAt);
    if (daysAhead > maxFutureDays) {
      return 'Observation date cannot be more than '
          '$maxFutureDays day in the future.';
    }
    return null;
  }
}
