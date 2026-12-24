import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/quiet_hours.dart';
import 'package:pawlog/domain/models/reminder_preferences.dart';

void main() {
  const defaultPrefs = ReminderPreferences(); // quiet 22..7 enabled
  const disabledPrefs = ReminderPreferences(quietHoursEnabled: false);
  const daytimePrefs = ReminderPreferences(
    quietHoursEnabled: true,
    quietStartHour: 13,
    quietEndHour: 15,
  );
  const midnightEndPrefs = ReminderPreferences(
    quietHoursEnabled: true,
    quietStartHour: 22,
    quietEndHour: 0,
  );
  const midnightStartPrefs = ReminderPreferences(
    quietHoursEnabled: true,
    quietStartHour: 0,
    quietEndHour: 6,
  );
  const equalWindowPrefs = ReminderPreferences(
    quietHoursEnabled: true,
    quietStartHour: 8,
    quietEndHour: 8,
  );

  group('QuietHours.isQuietTime - disabled', () {
    test('returns false late evening when disabled', () {
      expect(
        QuietHours.isQuietTime(
          prefs: disabledPrefs,
          time: DateTime(2026, 12, 26, 23, 30),
        ),
        isFalse,
      );
    });

    test('returns false at midnight when disabled', () {
      expect(
        QuietHours.isQuietTime(
          prefs: disabledPrefs,
          time: DateTime(2026, 12, 27, 0, 0),
        ),
        isFalse,
      );
    });

    test('returns false early morning when disabled', () {
      expect(
        QuietHours.isQuietTime(
          prefs: disabledPrefs,
          time: DateTime(2026, 12, 27, 4, 15),
        ),
        isFalse,
      );
    });
  });

  group('QuietHours.isQuietTime - overnight wrap (22..7)', () {
    test('returns false one minute before quiet start', () {
      expect(
        QuietHours.isQuietTime(
          prefs: defaultPrefs,
          time: DateTime(2026, 12, 26, 21, 59),
        ),
        isFalse,
      );
    });

    test('returns true at exact quiet start hour', () {
      expect(
        QuietHours.isQuietTime(
          prefs: defaultPrefs,
          time: DateTime(2026, 12, 26, 22, 0),
        ),
        isTrue,
      );
    });

    test('returns true late evening before midnight', () {
      expect(
        QuietHours.isQuietTime(
          prefs: defaultPrefs,
          time: DateTime(2026, 12, 26, 23, 59),
        ),
        isTrue,
      );
    });

    test('returns true at midnight', () {
      expect(
        QuietHours.isQuietTime(
          prefs: defaultPrefs,
          time: DateTime(2026, 12, 27, 0, 0),
        ),
        isTrue,
      );
    });

    test('returns true in the middle of the night', () {
      expect(
        QuietHours.isQuietTime(
          prefs: defaultPrefs,
          time: DateTime(2026, 12, 27, 3, 45),
        ),
        isTrue,
      );
    });

    test('returns true one minute before quiet end', () {
      expect(
        QuietHours.isQuietTime(
          prefs: defaultPrefs,
          time: DateTime(2026, 12, 27, 6, 59),
        ),
        isTrue,
      );
    });

    test('returns false at exact quiet end hour (exclusive)', () {
      expect(
        QuietHours.isQuietTime(
          prefs: defaultPrefs,
          time: DateTime(2026, 12, 27, 7, 0),
        ),
        isFalse,
      );
    });

    test('returns false midday', () {
      expect(
        QuietHours.isQuietTime(
          prefs: defaultPrefs,
          time: DateTime(2026, 12, 27, 12, 30),
        ),
        isFalse,
      );
    });
  });

  group('QuietHours.isQuietTime - same-day window (13..15)', () {
    test('returns false before start', () {
      expect(
        QuietHours.isQuietTime(
          prefs: daytimePrefs,
          time: DateTime(2026, 12, 26, 12, 59),
        ),
        isFalse,
      );
    });

    test('returns true at start', () {
      expect(
        QuietHours.isQuietTime(
          prefs: daytimePrefs,
          time: DateTime(2026, 12, 26, 13, 0),
        ),
        isTrue,
      );
    });

    test('returns true just before end', () {
      expect(
        QuietHours.isQuietTime(
          prefs: daytimePrefs,
          time: DateTime(2026, 12, 26, 14, 59),
        ),
        isTrue,
      );
    });

    test('returns false at end', () {
      expect(
        QuietHours.isQuietTime(
          prefs: daytimePrefs,
          time: DateTime(2026, 12, 26, 15, 0),
        ),
        isFalse,
      );
    });
  });

  group('QuietHours.isQuietTime - midnight edges and invalid windows', () {
    test('handles window ending at midnight (22..0) inside', () {
      expect(
        QuietHours.isQuietTime(
          prefs: midnightEndPrefs,
          time: DateTime(2026, 12, 26, 23, 0),
        ),
        isTrue,
      );
    });

    test('handles window ending at midnight (22..0) at midnight', () {
      expect(
        QuietHours.isQuietTime(
          prefs: midnightEndPrefs,
          time: DateTime(2026, 12, 27, 0, 0),
        ),
        isFalse,
      );
    });

    test('handles window starting at midnight (0..6) at midnight', () {
      expect(
        QuietHours.isQuietTime(
          prefs: midnightStartPrefs,
          time: DateTime(2026, 12, 27, 0, 0),
        ),
        isTrue,
      );
    });

    test('handles window starting at midnight (0..6) at end', () {
      expect(
        QuietHours.isQuietTime(
          prefs: midnightStartPrefs,
          time: DateTime(2026, 12, 27, 6, 0),
        ),
        isFalse,
      );
    });

    test('returns false for equal start and end hours', () {
      expect(
        QuietHours.isQuietTime(
          prefs: equalWindowPrefs,
          time: DateTime(2026, 12, 26, 8, 30),
        ),
        isFalse,
      );
    });

    test('returns false for out-of-range quiet hours', () {
      const invalid = ReminderPreferences(
        quietHoursEnabled: true,
        quietStartHour: -1,
        quietEndHour: 24,
      );
      expect(
        QuietHours.isQuietTime(
          prefs: invalid,
          time: DateTime(2026, 12, 26, 23, 0),
        ),
        isFalse,
      );
    });
  });

  group('QuietHours.nextAllowedTime', () {
    test('returns original time when quiet hours are disabled', () {
      final t = DateTime(2026, 12, 26, 23, 15);
      expect(QuietHours.nextAllowedTime(prefs: disabledPrefs, time: t), t);
    });

    test('returns original time when already outside quiet hours', () {
      final t = DateTime(2026, 12, 26, 10, 45);
      expect(QuietHours.nextAllowedTime(prefs: defaultPrefs, time: t), t);
    });

    test('pushes evening quiet time to next morning end hour', () {
      expect(
        QuietHours.nextAllowedTime(
          prefs: defaultPrefs,
          time: DateTime(2026, 12, 26, 22, 30),
        ),
        DateTime(2026, 12, 27, 7, 0),
      );
    });

    test('pushes early-morning quiet time to same-day end hour', () {
      expect(
        QuietHours.nextAllowedTime(
          prefs: defaultPrefs,
          time: DateTime(2026, 12, 27, 2, 15),
        ),
        DateTime(2026, 12, 27, 7, 0),
      );
    });

    test('pushes same-day quiet time to end hour on same date', () {
      expect(
        QuietHours.nextAllowedTime(
          prefs: daytimePrefs,
          time: DateTime(2026, 12, 26, 13, 45),
        ),
        DateTime(2026, 12, 26, 15, 0),
      );
    });

    test('wraps cleanly across year boundary', () {
      expect(
        QuietHours.nextAllowedTime(
          prefs: defaultPrefs,
          time: DateTime(2026, 12, 31, 23, 10),
        ),
        DateTime(2027, 1, 1, 7, 0),
      );
    });

    test('pushes 22..0 evening time to midnight of next day', () {
      expect(
        QuietHours.nextAllowedTime(
          prefs: midnightEndPrefs,
          time: DateTime(2026, 12, 26, 22, 45),
        ),
        DateTime(2026, 12, 27, 0, 0),
      );
    });

    test('preserves UTC timezone flag', () {
      final adjusted = QuietHours.nextAllowedTime(
        prefs: defaultPrefs,
        time: DateTime.utc(2026, 12, 26, 23, 0),
      );
      expect(adjusted.isUtc, isTrue);
      expect(adjusted, DateTime.utc(2026, 12, 27, 7, 0));
    });

    test('is idempotent after pushing out of quiet hours', () {
      final first = QuietHours.nextAllowedTime(
        prefs: defaultPrefs,
        time: DateTime(2026, 12, 26, 22, 0),
      );
      final second = QuietHours.nextAllowedTime(
        prefs: defaultPrefs,
        time: first,
      );
      expect(second, first);
    });
  });

  group('QuietHours.adjustReminderTime', () {
    test('delays non-urgent reminder inside quiet window', () {
      expect(
        QuietHours.adjustReminderTime(
          prefs: defaultPrefs,
          desired: DateTime(2026, 12, 26, 23, 30),
        ),
        DateTime(2026, 12, 27, 7, 0),
      );
    });

    test('bypasses quiet window in evening when isUrgent is true', () {
      final desired = DateTime(2026, 12, 26, 23, 30);
      expect(
        QuietHours.adjustReminderTime(
          prefs: defaultPrefs,
          desired: desired,
          isUrgent: true,
        ),
        desired,
      );
    });

    test('bypasses quiet window early morning when isUrgent is true', () {
      final desired = DateTime(2026, 12, 27, 3, 0);
      expect(
        QuietHours.adjustReminderTime(
          prefs: defaultPrefs,
          desired: desired,
          isUrgent: true,
        ),
        desired,
      );
    });
  });

  group('QuietHours.quietDurationHours', () {
    test('returns 0 when disabled', () {
      expect(QuietHours.quietDurationHours(disabledPrefs), 0);
    });

    test('returns 9 for overnight 22..7', () {
      expect(QuietHours.quietDurationHours(defaultPrefs), 9);
    });

    test('returns 2 for same-day 13..15', () {
      expect(QuietHours.quietDurationHours(daytimePrefs), 2);
    });

    test('returns 2 for midnight-ending 22..0', () {
      expect(QuietHours.quietDurationHours(midnightEndPrefs), 2);
    });

    test('returns 23 for 0..23 window', () {
      const almostFull = ReminderPreferences(
        quietHoursEnabled: true,
        quietStartHour: 0,
        quietEndHour: 23,
      );
      expect(QuietHours.quietDurationHours(almostFull), 23);
    });

    test('returns 0 for equal start and end hours', () {
      expect(QuietHours.quietDurationHours(equalWindowPrefs), 0);
    });
  });
}
