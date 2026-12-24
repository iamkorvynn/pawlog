import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/date_utils.dart';
import 'package:pawlog/domain/logic/validators.dart';
import 'package:pawlog/domain/models/app_preferences.dart';

void main() {
  group('PawDateUtils', () {
    test('dateOnly strips hours, minutes, and seconds', () {
      final d = PawDateUtils.dateOnly(DateTime(2026, 6, 15, 23, 59, 59));
      expect(d, DateTime(2026, 6, 15));
    });

    test('daysBetween handles same day, forward, backward, and leap years', () {
      expect(
        PawDateUtils.daysBetween(DateTime(2026, 5, 1, 23), DateTime(2026, 5, 1, 1)),
        0,
      );
      expect(
        PawDateUtils.daysBetween(DateTime(2026, 5, 1), DateTime(2026, 5, 4)),
        3,
      );
      expect(
        PawDateUtils.daysBetween(DateTime(2026, 5, 4), DateTime(2026, 5, 1)),
        -3,
      );
      expect(
        PawDateUtils.daysBetween(DateTime(2024, 2, 28), DateTime(2024, 3, 1)),
        2,
      );
      expect(
        PawDateUtils.daysBetween(DateTime(2025, 2, 28), DateTime(2025, 3, 1)),
        1,
      );
    });

    test('startOfWeek returns Monday', () {
      expect(PawDateUtils.startOfWeek(DateTime(2026, 12, 25)), DateTime(2026, 12, 21));
      expect(PawDateUtils.startOfWeek(DateTime(2026, 12, 21)), DateTime(2026, 12, 21));
      expect(PawDateUtils.startOfWeek(DateTime(2026, 12, 27)), DateTime(2026, 12, 21));
    });

    test('formatRelativeDue covers overdue, today, tomorrow, days, weeks, months', () {
      expect(PawDateUtils.formatRelativeDue(-5), '5 days overdue');
      expect(PawDateUtils.formatRelativeDue(-1), '1 day overdue');
      expect(PawDateUtils.formatRelativeDue(0), 'Due today');
      expect(PawDateUtils.formatRelativeDue(1), 'Tomorrow');
      expect(PawDateUtils.formatRelativeDue(6), 'In 6 days');
      expect(PawDateUtils.formatRelativeDue(14), 'In 2 weeks');
      expect(PawDateUtils.formatRelativeDue(60), 'In 2 months');
    });

    test('formatRelativePast covers today, yesterday, days, weeks, older', () {
      final now = DateTime(2026, 12, 25);
      expect(PawDateUtils.formatRelativePast(DateTime(2026, 12, 25), now: now), 'Today');
      expect(PawDateUtils.formatRelativePast(DateTime(2026, 12, 24), now: now), 'Yesterday');
      expect(PawDateUtils.formatRelativePast(DateTime(2026, 12, 22), now: now), '3d ago');
      expect(PawDateUtils.formatRelativePast(DateTime(2026, 12, 11), now: now), '2w ago');
      expect(PawDateUtils.formatRelativePast(DateTime(2026, 10, 1), now: now), 'Oct 1');
    });

    test('formatAge handles null, future, days, weeks, months, and years', () {
      final now = DateTime(2026, 12, 25);
      expect(PawDateUtils.formatAge(null, now: now), '—');
      expect(PawDateUtils.formatAge(DateTime(2027, 1, 1), now: now), '—');
      expect(PawDateUtils.formatAge(DateTime(2026, 12, 24), now: now), '1 day');
      expect(PawDateUtils.formatAge(DateTime(2026, 12, 20), now: now), '5 days');
      expect(PawDateUtils.formatAge(DateTime(2026, 12, 18), now: now), '1 wk');
      expect(PawDateUtils.formatAge(DateTime(2026, 12, 4), now: now), '3 wks');
      expect(PawDateUtils.formatAge(DateTime(2026, 11, 25), now: now), '1 mo');
      expect(PawDateUtils.formatAge(DateTime(2026, 7, 25), now: now), '5 mos');
      expect(PawDateUtils.formatAge(DateTime(2025, 12, 25), now: now), '1 yr');
      expect(PawDateUtils.formatAge(DateTime(2025, 9, 25), now: now), '1y 3m');
      expect(PawDateUtils.formatAge(DateTime(2023, 12, 25), now: now), '3 yrs');
      expect(PawDateUtils.formatAge(DateTime(2023, 6, 25), now: now), '3y 6m');
    });

    test('greetingForHour shifts at noon and 5pm', () {
      expect(PawDateUtils.greetingForHour(0), 'Good morning');
      expect(PawDateUtils.greetingForHour(11), 'Good morning');
      expect(PawDateUtils.greetingForHour(12), 'Good afternoon');
      expect(PawDateUtils.greetingForHour(16), 'Good afternoon');
      expect(PawDateUtils.greetingForHour(17), 'Good evening');
      expect(PawDateUtils.greetingForHour(23), 'Good evening');
    });

    test('formatTime handles midnight, noon, AM, and PM', () {
      expect(PawDateUtils.formatTime(DateTime(2026, 1, 1, 0, 5)), '12:05 AM');
      expect(PawDateUtils.formatTime(DateTime(2026, 1, 1, 9, 30)), '9:30 AM');
      expect(PawDateUtils.formatTime(DateTime(2026, 1, 1, 12, 0)), '12:00 PM');
      expect(PawDateUtils.formatTime(DateTime(2026, 1, 1, 19, 45)), '7:45 PM');
    });
  });

  group('PawValidators', () {
    test('petName rejects empty/whitespace/overlong and accepts valid', () {
      expect(PawValidators.petName(null), isNotNull);
      expect(PawValidators.petName('   '), isNotNull);
      expect(PawValidators.petName('a' * 81), isNotNull);
      expect(PawValidators.petName('a' * 80), isNull);
      expect(PawValidators.petName('Alpha'), isNull);
    });

    test('microchip validates character set and length', () {
      expect(PawValidators.microchip(null), isNull);
      expect(PawValidators.microchip(''), isNull);
      expect(PawValidators.microchip('985-112 004391'), isNull);
      expect(PawValidators.microchip('bad@chip!'), isNotNull);
      expect(PawValidators.microchip('1' * 41), isNotNull);
    });

    test('dateOfBirth rejects future dates and allows today/past/null', () {
      final now = DateTime(2026, 12, 25);
      expect(PawValidators.dateOfBirth(null, now: now), isNull);
      expect(PawValidators.dateOfBirth(DateTime(2026, 12, 25), now: now), isNull);
      expect(PawValidators.dateOfBirth(DateTime(2020, 1, 1), now: now), isNull);
      expect(PawValidators.dateOfBirth(DateTime(2026, 12, 26), now: now), isNotNull);
    });

    test('optionalWeight and requiredWeight respect kg and lb bounds', () {
      expect(PawValidators.optionalWeight('', WeightUnit.kg), isNull);
      expect(PawValidators.requiredWeight('', WeightUnit.kg), isNotNull);
      expect(PawValidators.requiredWeight('abc', WeightUnit.kg), isNotNull);
      expect(PawValidators.requiredWeight('0', WeightUnit.kg), isNotNull);
      expect(PawValidators.requiredWeight('-2.5', WeightUnit.lb), isNotNull);
      expect(PawValidators.requiredWeight('NaN', WeightUnit.kg), isNotNull);
      expect(PawValidators.requiredWeight('501', WeightUnit.kg), isNotNull);
      expect(PawValidators.requiredWeight('500', WeightUnit.kg), isNull);
      expect(PawValidators.requiredWeight('1000', WeightUnit.lb), isNull);
      expect(PawValidators.requiredWeight('1200', WeightUnit.lb), isNotNull);
    });

    test('intervalDays accepts 1..3650 integers only', () {
      expect(PawValidators.intervalDays(''), isNotNull);
      expect(PawValidators.intervalDays('0'), isNotNull);
      expect(PawValidators.intervalDays('-1'), isNotNull);
      expect(PawValidators.intervalDays('1.5'), isNotNull);
      expect(PawValidators.intervalDays('3651'), isNotNull);
      expect(PawValidators.intervalDays('1'), isNull);
      expect(PawValidators.intervalDays('3650'), isNull);
    });

    test('snoozeDays accepts 1..90 integers only', () {
      expect(PawValidators.snoozeDays('0'), isNotNull);
      expect(PawValidators.snoozeDays('91'), isNotNull);
      expect(PawValidators.snoozeDays('x'), isNotNull);
      expect(PawValidators.snoozeDays('1'), isNull);
      expect(PawValidators.snoozeDays('7'), isNull);
      expect(PawValidators.snoozeDays('90'), isNull);
    });

    test('vetTitle, clinic, and vetDates validate properly', () {
      expect(PawValidators.vetTitle(''), isNotNull);
      expect(PawValidators.vetTitle('Rabies booster'), isNull);
      expect(PawValidators.vetTitle('x' * 101), isNotNull);
      expect(PawValidators.clinic('x' * 101), isNotNull);
      expect(PawValidators.clinic('Harbor Clinic'), isNull);
      expect(
        PawValidators.vetDates(
          date: DateTime(2026, 6, 10),
          nextDueDate: DateTime(2026, 6, 9),
        ),
        isNotNull,
      );
      expect(
        PawValidators.vetDates(
          date: DateTime(2026, 6, 10),
          nextDueDate: DateTime(2026, 6, 10),
        ),
        isNull,
      );
      expect(
        PawValidators.vetDates(
          date: DateTime(2026, 6, 10),
          nextDueDate: DateTime(2027, 6, 10),
        ),
        isNull,
      );
    });
  });
}
