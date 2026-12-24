/// Pure inline validation functions for vet appointments and pet cost entries.
abstract final class VetValidators {
  static const int maxTitleLength = 80;
  static const double minCost = 0.0;
  static const double maxCost = 1000000.0;
  static const int maxClinicLength = 80;
  static const int maxCategoryLength = 40;
  static const int maxFutureYears = 5;

  /// Validates a required appointment title (max [maxTitleLength] characters).
  static String? validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter an appointment title.';
    }
    if (trimmed.length > maxTitleLength) {
      return 'Title must be $maxTitleLength characters or fewer.';
    }
    return null;
  }

  /// Validates an optional monetary cost (`0..1000000` inclusive).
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

  /// Validates an optional clinic name (max [maxClinicLength] characters).
  static String? validateClinic(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxClinicLength) {
      return 'Clinic name must be $maxClinicLength characters or fewer.';
    }
    return null;
  }

  /// Ensures [scheduledAt] is not more than [maxFutureYears] calendar years
  /// after [now] (handles leap days without rolling into the next month).
  static String? validateAppointmentDate(DateTime scheduledAt, DateTime now) {
    final targetYear = now.year + maxFutureYears;
    final lastDayOfMonth = DateTime.utc(targetYear, now.month + 1, 0).day;
    final targetDay = now.day > lastDayOfMonth ? lastDayOfMonth : now.day;
    final maxDate = DateTime.utc(targetYear, now.month, targetDay);
    final scheduledDay = DateTime.utc(
      scheduledAt.year,
      scheduledAt.month,
      scheduledAt.day,
    );
    if (scheduledDay.isAfter(maxDate)) {
      return 'Appointment date cannot be more than $maxFutureYears years in the future.';
    }
    return null;
  }

  /// Validates a required expense category (max [maxCategoryLength] characters).
  static String? validateCategory(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a category.';
    }
    if (trimmed.length > maxCategoryLength) {
      return 'Category must be $maxCategoryLength characters or fewer.';
    }
    return null;
  }
}
