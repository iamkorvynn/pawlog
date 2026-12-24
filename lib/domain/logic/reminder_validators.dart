/// Pure inline validation functions for reminder digest and quiet-hours settings.
abstract final class ReminderValidators {
  static const int minHour = 0;
  static const int maxHour = 23;
  static const int minMinute = 0;
  static const int maxMinute = 59;

  /// Validates a 24-hour clock hour in `[0, 23]`.
  static String? validateHour(int? hour) {
    if (hour == null) {
      return 'Enter an hour between $minHour and $maxHour.';
    }
    if (hour < minHour || hour > maxHour) {
      return 'Hour must be between $minHour and $maxHour.';
    }
    return null;
  }

  /// Validates a clock minute in `[0, 59]`.
  static String? validateMinute(int? minute) {
    if (minute == null) {
      return 'Enter a minute between $minMinute and $maxMinute.';
    }
    if (minute < minMinute || minute > maxMinute) {
      return 'Minute must be between $minMinute and $maxMinute.';
    }
    return null;
  }

  /// Validates a quiet-hours window `[startHour, endHour)`.
  ///
  /// When quiet hours are enabled, both hours must be in `0..23` and must not
  /// be equal. Equal start and end hours represent a zero-length half-open
  /// interval `[h, h)` that would silently suppress quiet hours, so they are
  /// rejected with an error. Overnight windows (`startHour > endHour`, such as
  /// `22` to `7`) are valid and wrap across midnight.
  ///
  /// When quiet hours are disabled (`quietHoursEnabled == false`), callers may
  /// skip this check; `QuietHours` treats disabled windows as inactive (`false`
  /// and `0` hours).
  static String? validateQuietWindow(int? startHour, int? endHour) {
    final startError = validateHour(startHour);
    if (startError != null) return startError;
    final endError = validateHour(endHour);
    if (endError != null) return endError;
    if (startHour == endHour) {
      return 'Quiet hours start and end must be different hours.';
    }
    return null;
  }
}
