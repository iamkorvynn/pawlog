import '../models/reminder_preferences.dart';

/// Pure helpers for evaluating and respecting configured quiet hours.
///
/// Quiet windows are half-open intervals `[quietStartHour:00, quietEndHour:00)`.
/// When `quietStartHour > quietEndHour`, the window wraps overnight across
/// midnight (for example `22` to `7` covers `22:00` through `06:59`).
abstract final class QuietHours {
  /// Returns `true` when [time] falls inside the active quiet window in [prefs].
  ///
  /// Always returns `false` when quiet hours are disabled, hours are outside
  /// `0..23`, or `quietStartHour == quietEndHour` (empty window).
  static bool isQuietTime({
    required ReminderPreferences prefs,
    required DateTime time,
  }) {
    if (!prefs.quietHoursEnabled) return false;
    final start = prefs.quietStartHour;
    final end = prefs.quietEndHour;
    if (!_isValidWindow(start, end)) return false;

    final hour = time.hour;
    if (start < end) {
      return hour >= start && hour < end;
    }
    return hour >= start || hour < end;
  }

  /// Returns [time] unchanged when outside quiet hours, or the next
  /// `quietEndHour:00` immediately following the active quiet window.
  ///
  /// Preserves whether [time] is UTC or local.
  static DateTime nextAllowedTime({
    required ReminderPreferences prefs,
    required DateTime time,
  }) {
    if (!isQuietTime(prefs: prefs, time: time)) return time;

    final start = prefs.quietStartHour;
    final end = prefs.quietEndHour;
    final dayOffset = start > end && time.hour >= start ? 1 : 0;
    return _atHour(time, dayOffset, end);
  }

  /// Adjusts [desired] out of quiet hours unless [isUrgent] is `true`.
  ///
  /// Set [isUrgent] for high-priority overdue alerts that should bypass quiet
  /// hours.
  static DateTime adjustReminderTime({
    required ReminderPreferences prefs,
    required DateTime desired,
    bool isUrgent = false,
  }) {
    if (isUrgent) return desired;
    return nextAllowedTime(prefs: prefs, time: desired);
  }

  /// Returns the duration of the active quiet window in whole hours (`0..23`).
  ///
  /// Returns `0` when quiet hours are disabled, bounds are invalid, or
  /// `quietStartHour == quietEndHour`.
  static int quietDurationHours(ReminderPreferences prefs) {
    if (!prefs.quietHoursEnabled) return 0;
    final start = prefs.quietStartHour;
    final end = prefs.quietEndHour;
    if (!_isValidWindow(start, end)) return 0;
    return (end - start + 24) % 24;
  }

  static bool _isValidWindow(int start, int end) {
    return start >= 0 && start <= 23 && end >= 0 && end <= 23 && start != end;
  }

  static DateTime _atHour(DateTime base, int dayOffset, int hour) {
    return base.isUtc
        ? DateTime.utc(base.year, base.month, base.day + dayOffset, hour)
        : DateTime(base.year, base.month, base.day + dayOffset, hour);
  }
}
