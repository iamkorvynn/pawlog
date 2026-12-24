import 'date_utils.dart';

/// Pure inline validation functions for vaccination records and schedules.
abstract final class VaccinationValidators {
  static const int maxTitleLength = 80;
  static const int minIntervalDays = 1;
  static const int maxIntervalDays = 1825;
  static const int maxBatchNumberLength = 40;
  static const int maxManufacturerLength = 60;

  static String? validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a vaccine name.';
    }
    if (trimmed.length > maxTitleLength) {
      return 'Vaccine name must be $maxTitleLength characters or fewer.';
    }
    return null;
  }

  static String? validateIntervalDays(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter an interval in days.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number of days.';
    }
    if (parsed < minIntervalDays || parsed > maxIntervalDays) {
      return 'Interval must be between $minIntervalDays and $maxIntervalDays days.';
    }
    return null;
  }

  static String? validateDates(DateTime given, DateTime? nextDue) {
    if (nextDue == null) return null;
    if (PawDateUtils.dateOnly(nextDue).isBefore(PawDateUtils.dateOnly(given))) {
      return 'Next due date cannot be before the given date.';
    }
    return null;
  }

  static String? validateBatchNumber(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxBatchNumberLength) {
      return 'Batch number must be $maxBatchNumberLength characters or fewer.';
    }
    return null;
  }

  static String? validateManufacturer(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxManufacturerLength) {
      return 'Manufacturer must be $maxManufacturerLength characters or fewer.';
    }
    return null;
  }
}
