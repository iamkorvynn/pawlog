import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/vaccination_escalation.dart';
import 'package:pawlog/domain/logic/vaccination_validators.dart';
import 'package:pawlog/domain/models/vaccination.dart';

void main() {
  final now = DateTime(2026, 12, 26, 12, 0);

  VaccinationForecast makeForecast({
    int petId = 1,
    String title = 'Rabies',
    VaccineStatus status = VaccineStatus.upToDate,
    int? daysUntilDue,
    int escalationLevel = 0,
  }) {
    return VaccinationForecast(
      petId: petId,
      title: title,
      status: status,
      daysUntilDue: daysUntilDue,
      escalationLevel: escalationLevel,
    );
  }

  group('VaccineStatus', () {
    test('exposes expected labels and storage keys', () {
      expect(VaccineStatus.upToDate.label, 'Up to date');
      expect(VaccineStatus.dueSoon.label, 'Due soon');
      expect(VaccineStatus.dueToday.label, 'Due today');
      expect(VaccineStatus.overdue.label, 'Overdue');
      expect(VaccineStatus.criticalOverdue.label, 'Critically overdue');
      expect(VaccineStatus.unknown.label, 'Unknown');

      expect(VaccineStatus.upToDate.storageKey, 'up_to_date');
      expect(VaccineStatus.dueSoon.storageKey, 'due_soon');
      expect(VaccineStatus.dueToday.storageKey, 'due_today');
      expect(VaccineStatus.overdue.storageKey, 'overdue');
      expect(VaccineStatus.criticalOverdue.storageKey, 'critical_overdue');
      expect(VaccineStatus.unknown.storageKey, 'unknown');
    });

    test('fromStorageKey parses all known values', () {
      for (final status in VaccineStatus.values) {
        expect(VaccineStatus.fromStorageKey(status.storageKey), status);
      }
    });

    test('fromStorageKey defaults to unknown for invalid values', () {
      expect(VaccineStatus.fromStorageKey(null), VaccineStatus.unknown);
      expect(VaccineStatus.fromStorageKey(''), VaccineStatus.unknown);
      expect(VaccineStatus.fromStorageKey('OVERDUE'), VaccineStatus.unknown);
      expect(VaccineStatus.fromStorageKey('other'), VaccineStatus.unknown);
    });

    test('tryParseStrict accepts exact storage keys only', () {
      for (final status in VaccineStatus.values) {
        expect(VaccineStatus.tryParseStrict(status.storageKey), status);
      }
      expect(VaccineStatus.tryParseStrict('UP_TO_DATE'), isNull);
      expect(VaccineStatus.tryParseStrict(' overdue '), isNull);
      expect(VaccineStatus.tryParseStrict(null), isNull);
      expect(VaccineStatus.tryParseStrict(42), isNull);
      expect(VaccineStatus.tryParseStrict('invalid'), isNull);
    });
  });

  group('VaccinationEscalation.escalationMessage', () {
    test('returns calm message with vet visit suggestion for criticalOverdue',
        () {
      final message = VaccinationEscalation.escalationMessage(
        makeForecast(
          title: 'Rabies',
          status: VaccineStatus.criticalOverdue,
          daysUntilDue: -120,
          escalationLevel: 3,
        ),
      );

      expect(message, contains('Rabies'));
      expect(message, contains('120 days overdue'));
      expect(message.toLowerCase(), contains('vet visit'));
    });

    test('uses singular day wording for 1 day overdue and 1 day remaining', () {
      final overdue = VaccinationEscalation.escalationMessage(
        makeForecast(
          title: 'Distemper',
          status: VaccineStatus.overdue,
          daysUntilDue: -1,
          escalationLevel: 1,
        ),
      );
      final dueSoon = VaccinationEscalation.escalationMessage(
        makeForecast(
          title: 'Bordetella',
          status: VaccineStatus.dueSoon,
          daysUntilDue: 1,
        ),
      );

      expect(overdue, contains('1 day overdue'));
      expect(dueSoon, contains('in 1 day.'));
    });

    test('returns clear messages for dueToday, upToDate, and unknown', () {
      final dueToday = VaccinationEscalation.escalationMessage(
        makeForecast(
          title: 'FVRCP',
          status: VaccineStatus.dueToday,
          daysUntilDue: 0,
        ),
      );
      final upToDate = VaccinationEscalation.escalationMessage(
        makeForecast(
          title: 'Parvovirus',
          status: VaccineStatus.upToDate,
          daysUntilDue: 200,
        ),
      );
      final unknown = VaccinationEscalation.escalationMessage(
        makeForecast(
          title: '  ',
          status: VaccineStatus.unknown,
        ),
      );

      expect(dueToday, contains('due today'));
      expect(dueToday.toLowerCase(), contains('vet visit'));
      expect(upToDate, 'Parvovirus is up to date.');
      expect(unknown, contains('This vaccine'));
      expect(unknown, contains('No next due date'));
    });
  });

  group('VaccinationEscalation.reminderCadenceDays', () {
    test('returns tighter cadences for more urgent statuses', () {
      expect(
        VaccinationEscalation.reminderCadenceDays(VaccineStatus.criticalOverdue),
        3,
      );
      expect(
        VaccinationEscalation.reminderCadenceDays(VaccineStatus.overdue),
        7,
      );
      expect(
        VaccinationEscalation.reminderCadenceDays(VaccineStatus.dueToday),
        1,
      );
      expect(
        VaccinationEscalation.reminderCadenceDays(VaccineStatus.dueSoon),
        14,
      );
      expect(
        VaccinationEscalation.reminderCadenceDays(VaccineStatus.upToDate),
        0,
      );
      expect(
        VaccinationEscalation.reminderCadenceDays(VaccineStatus.unknown),
        0,
      );
    });
  });

  group('VaccinationEscalation.shouldEscalate', () {
    test('returns false for upToDate and unknown even when never reminded', () {
      expect(
        VaccinationEscalation.shouldEscalate(
          forecast: makeForecast(status: VaccineStatus.upToDate),
          lastRemindedAt: null,
          now: now,
        ),
        isFalse,
      );
      expect(
        VaccinationEscalation.shouldEscalate(
          forecast: makeForecast(status: VaccineStatus.unknown),
          lastRemindedAt: null,
          now: now,
        ),
        isFalse,
      );
    });

    test('returns true for actionable forecast when never reminded', () {
      expect(
        VaccinationEscalation.shouldEscalate(
          forecast: makeForecast(
            status: VaccineStatus.dueSoon,
            daysUntilDue: 10,
          ),
          lastRemindedAt: null,
          now: now,
        ),
        isTrue,
      );
    });

    test('checks criticalOverdue against 3-day cadence boundary', () {
      final forecast = makeForecast(
        status: VaccineStatus.criticalOverdue,
        daysUntilDue: -100,
        escalationLevel: 3,
      );

      expect(
        VaccinationEscalation.shouldEscalate(
          forecast: forecast,
          lastRemindedAt: DateTime(2026, 12, 24),
          now: now,
        ),
        isFalse,
      );
      expect(
        VaccinationEscalation.shouldEscalate(
          forecast: forecast,
          lastRemindedAt: DateTime(2026, 12, 23),
          now: now,
        ),
        isTrue,
      );
    });

    test('checks overdue against 7-day cadence boundary', () {
      final forecast = makeForecast(
        status: VaccineStatus.overdue,
        daysUntilDue: -10,
        escalationLevel: 1,
      );

      expect(
        VaccinationEscalation.shouldEscalate(
          forecast: forecast,
          lastRemindedAt: DateTime(2026, 12, 20),
          now: now,
        ),
        isFalse,
      );
      expect(
        VaccinationEscalation.shouldEscalate(
          forecast: forecast,
          lastRemindedAt: DateTime(2026, 12, 19),
          now: now,
        ),
        isTrue,
      );
    });

    test('checks dueToday against 1-day cadence boundary', () {
      final forecast = makeForecast(
        status: VaccineStatus.dueToday,
        daysUntilDue: 0,
      );

      expect(
        VaccinationEscalation.shouldEscalate(
          forecast: forecast,
          lastRemindedAt: DateTime(2026, 12, 26, 8, 0),
          now: now,
        ),
        isFalse,
      );
      expect(
        VaccinationEscalation.shouldEscalate(
          forecast: forecast,
          lastRemindedAt: DateTime(2026, 12, 25, 20, 0),
          now: now,
        ),
        isTrue,
      );
    });

    test('returns false when lastRemindedAt is in the future', () {
      expect(
        VaccinationEscalation.shouldEscalate(
          forecast: makeForecast(
            status: VaccineStatus.overdue,
            daysUntilDue: -5,
            escalationLevel: 1,
          ),
          lastRemindedAt: DateTime(2026, 12, 30),
          now: now,
        ),
        isFalse,
      );
    });
  });

  group('VaccinationEscalation.sortByUrgency and mostUrgent', () {
    test('returns null from mostUrgent for empty list', () {
      expect(VaccinationEscalation.mostUrgent([]), isNull);
    });

    test('sorts copy without mutating original list', () {
      final a = makeForecast(
        title: 'Zeta',
        status: VaccineStatus.dueSoon,
        daysUntilDue: 10,
      );
      final b = makeForecast(
        title: 'Alpha',
        status: VaccineStatus.overdue,
        daysUntilDue: -5,
        escalationLevel: 1,
      );
      final original = [a, b];

      final sorted = VaccinationEscalation.sortByUrgency(original);

      expect(sorted, [b, a]);
      expect(original, [a, b]);
      expect(VaccinationEscalation.mostUrgent(original), b);
    });

    test('breaks ties by escalationLevel, daysUntilDue, title, and petId', () {
      final items = [
        makeForecast(
          petId: 2,
          title: 'Bordetella',
          status: VaccineStatus.overdue,
          daysUntilDue: -10,
          escalationLevel: 1,
        ),
        makeForecast(
          petId: 1,
          title: 'Bordetella',
          status: VaccineStatus.overdue,
          daysUntilDue: -10,
          escalationLevel: 1,
        ),
        makeForecast(
          petId: 3,
          title: 'Rabies',
          status: VaccineStatus.overdue,
          daysUntilDue: -20,
          escalationLevel: 1,
        ),
        makeForecast(
          petId: 4,
          title: 'Distemper',
          status: VaccineStatus.overdue,
          daysUntilDue: -40,
          escalationLevel: 2,
        ),
      ];

      final sorted = VaccinationEscalation.sortByUrgency(items);

      expect(sorted.map((f) => f.petId).toList(), [4, 3, 1, 2]);
    });
  });

  group('VaccinationValidators.validateTitle', () {
    test('rejects null, empty, and whitespace-only titles', () {
      expect(VaccinationValidators.validateTitle(null), isNotNull);
      expect(VaccinationValidators.validateTitle(''), isNotNull);
      expect(VaccinationValidators.validateTitle('   '), isNotNull);
    });

    test('accepts valid titles up to maxTitleLength', () {
      expect(VaccinationValidators.validateTitle('Rabies'), isNull);
      expect(
        VaccinationValidators.validateTitle(
          'a' * VaccinationValidators.maxTitleLength,
        ),
        isNull,
      );
    });

    test('rejects titles longer than maxTitleLength', () {
      expect(
        VaccinationValidators.validateTitle(
          'a' * (VaccinationValidators.maxTitleLength + 1),
        ),
        isNotNull,
      );
    });
  });

  group('VaccinationValidators.validateIntervalDays', () {
    test('rejects null, empty, and non-integer inputs', () {
      expect(VaccinationValidators.validateIntervalDays(null), isNotNull);
      expect(VaccinationValidators.validateIntervalDays(''), isNotNull);
      expect(VaccinationValidators.validateIntervalDays('abc'), isNotNull);
      expect(VaccinationValidators.validateIntervalDays('365.5'), isNotNull);
    });

    test('enforces 1..1825 day bounds inclusively', () {
      expect(VaccinationValidators.validateIntervalDays('0'), isNotNull);
      expect(VaccinationValidators.validateIntervalDays('-5'), isNotNull);
      expect(VaccinationValidators.validateIntervalDays('1'), isNull);
      expect(VaccinationValidators.validateIntervalDays(' 365 '), isNull);
      expect(VaccinationValidators.validateIntervalDays('1825'), isNull);
      expect(VaccinationValidators.validateIntervalDays('1826'), isNotNull);
    });
  });

  group('VaccinationValidators.validateDates', () {
    test('accepts null, same calendar day, and future nextDue dates', () {
      final given = DateTime(2026, 12, 26, 14, 0);

      expect(VaccinationValidators.validateDates(given, null), isNull);
      expect(
        VaccinationValidators.validateDates(given, DateTime(2026, 12, 26, 8, 0)),
        isNull,
      );
      expect(
        VaccinationValidators.validateDates(given, DateTime(2027, 12, 26)),
        isNull,
      );
    });

    test('rejects nextDue before given calendar day', () {
      final given = DateTime(2026, 12, 26);

      expect(
        VaccinationValidators.validateDates(given, DateTime(2026, 12, 25)),
        isNotNull,
      );
    });
  });

  group('VaccinationValidators optional fields', () {
    test('validateBatchNumber allows blank and enforces max length 40', () {
      expect(VaccinationValidators.validateBatchNumber(null), isNull);
      expect(VaccinationValidators.validateBatchNumber(''), isNull);
      expect(VaccinationValidators.validateBatchNumber('   '), isNull);
      expect(
        VaccinationValidators.validateBatchNumber('B' * 40),
        isNull,
      );
      expect(
        VaccinationValidators.validateBatchNumber('B' * 41),
        isNotNull,
      );
    });

    test('validateManufacturer allows blank and enforces max length 60', () {
      expect(VaccinationValidators.validateManufacturer(null), isNull);
      expect(VaccinationValidators.validateManufacturer(''), isNull);
      expect(VaccinationValidators.validateManufacturer('   '), isNull);
      expect(
        VaccinationValidators.validateManufacturer('M' * 60),
        isNull,
      );
      expect(
        VaccinationValidators.validateManufacturer('M' * 61),
        isNotNull,
      );
    });
  });
}
