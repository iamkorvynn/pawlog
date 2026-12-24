/// Pure inline validation functions for grooming logs and recurring plans.
abstract final class GroomingValidators {
  static const double minCost = 0.0;
  static const double maxCost = 100000.0;
  static const int minIntervalDays = 1;
  static const int maxIntervalDays = 365;
  static const int maxGroomerNameLength = 60;
  static const int maxNotesLength = 500;

  /// Validates an optional grooming cost (`0..100000` inclusive).
  static String? validateCost(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid cost.';
    }
    if (parsed < minCost) {
      return 'Cost cannot be negative.';
    }
    if (parsed > maxCost) {
      return 'Cost must be ${maxCost.toInt()} or less.';
    }
    return null;
  }

  /// Validates a required grooming interval in whole days (`1..365` inclusive).
  static String? validateIntervalDays(int? days) {
    if (days == null) {
      return 'Enter an interval between $minIntervalDays and $maxIntervalDays days.';
    }
    if (days < minIntervalDays || days > maxIntervalDays) {
      return 'Interval must be between $minIntervalDays and $maxIntervalDays days.';
    }
    return null;
  }

  /// Validates an optional groomer name (max [maxGroomerNameLength] characters).
  static String? validateGroomerName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxGroomerNameLength) {
      return 'Groomer name must be $maxGroomerNameLength characters or fewer.';
    }
    return null;
  }

  /// Validates optional grooming notes (max [maxNotesLength] characters).
  static String? validateNotes(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxNotesLength) {
      return 'Notes must be $maxNotesLength characters or fewer.';
    }
    return null;
  }
}
