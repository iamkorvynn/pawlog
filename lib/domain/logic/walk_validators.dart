/// Pure inline validation functions for walk logs and weekly walk goals.
abstract final class WalkValidators {
  static const double minDistanceKm = 0.0;
  static const double maxDistanceKm = 200.0;
  static const int minDurationMinutes = 1;
  static const int maxDurationMinutes = 1440;
  static const double maxWeeklyGoalKm = 500.0;
  static const int minDailyWalks = 1;
  static const int maxDailyWalks = 10;
  static const int maxRouteNotesLength = 200;

  /// Validates a required walk distance in kilometers (`0..200` inclusive).
  static String? validateDistanceKm(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a distance in km.';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid number.';
    }
    if (parsed < minDistanceKm) {
      return 'Distance cannot be negative.';
    }
    if (parsed > maxDistanceKm) {
      return 'Distance must be ${maxDistanceKm.toInt()} km or less.';
    }
    return null;
  }

  /// Validates a required walk duration in whole minutes (`1..1440` inclusive).
  static String? validateDurationMinutes(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a duration in minutes.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number of minutes.';
    }
    if (parsed < minDurationMinutes || parsed > maxDurationMinutes) {
      return 'Duration must be between $minDurationMinutes and $maxDurationMinutes minutes.';
    }
    return null;
  }

  /// Validates a required weekly distance goal in kilometers (`> 0..500`).
  static String? validateWeeklyGoalKm(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a weekly distance goal in km.';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid number.';
    }
    if (parsed <= 0) {
      return 'Weekly goal must be greater than 0 km.';
    }
    if (parsed > maxWeeklyGoalKm) {
      return 'Weekly goal must be ${maxWeeklyGoalKm.toInt()} km or less.';
    }
    return null;
  }

  /// Validates the target number of walks per day (`1..10` inclusive).
  static String? validateDailyWalks(int? count) {
    if (count == null) {
      return 'Enter daily walks between $minDailyWalks and $maxDailyWalks.';
    }
    if (count < minDailyWalks || count > maxDailyWalks) {
      return 'Daily walks must be between $minDailyWalks and $maxDailyWalks.';
    }
    return null;
  }

  /// Validates optional route notes (max [maxRouteNotesLength] characters).
  static String? validateRouteNotes(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxRouteNotesLength) {
      return 'Route notes must be $maxRouteNotesLength characters or fewer.';
    }
    return null;
  }
}
