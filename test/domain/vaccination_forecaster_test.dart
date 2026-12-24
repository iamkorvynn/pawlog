import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/vaccination_forecaster.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/vaccination.dart';

void main() {
  final now = DateTime(2026, 12, 26, 12, 0);

  VetRecord makeRecord({
    int id = 1,
    int petId = 10,
    String title = 'Rabies',
    DateTime? date,
    DateTime? nextDueDate,
    bool isVaccine = true,
  }) {
    return VetRecord(
      id: id,
      petId: petId,
      title: title,
      date: date ?? DateTime(2025, 12, 26),
      nextDueDate: nextDueDate,
      isVaccine: isVaccine,
    );
  }

  group('VaccinationForecaster.forecastFor', () {
    test('returns unknown for non-vaccine record without nextDueDate', () {
      final record = makeRecord(title: 'Annual checkup', isVaccine: false);
      final forecast = VaccinationForecaster.forecastFor(record, now: now);

      expect(forecast.status, VaccineStatus.unknown);
      expect(forecast.lastGivenAt, isNull);
      expect(forecast.nextDueAt, isNull);
      expect(forecast.daysUntilDue, isNull);
      expect(forecast.escalationLevel, 0);
      expect(forecast.isActionable, isFalse);
    });

    test('returns unknown for non-vaccine record even with nextDueDate', () {
      final record = makeRecord(
        title: 'Dental cleaning',
        nextDueDate: DateTime(2026, 12, 1),
        isVaccine: false,
      );
      final forecast = VaccinationForecaster.forecastFor(record, now: now);

      expect(forecast.status, VaccineStatus.unknown);
      expect(forecast.lastGivenAt, isNull);
      expect(forecast.nextDueAt, isNull);
      expect(forecast.daysUntilDue, isNull);
      expect(forecast.escalationLevel, 0);
    });

    test('returns unknown when vaccine record has null nextDueDate', () {
      final given = DateTime(2026, 6, 1);
      final record = makeRecord(date: given, nextDueDate: null);
      final forecast = VaccinationForecaster.forecastFor(record, now: now);

      expect(forecast.status, VaccineStatus.unknown);
      expect(forecast.lastGivenAt, given);
      expect(forecast.nextDueAt, isNull);
      expect(forecast.daysUntilDue, isNull);
      expect(forecast.escalationLevel, 0);
      expect(forecast.isActionable, isFalse);
    });

    test('returns upToDate when due well after default window', () {
      final due = DateTime(2027, 6, 1);
      final forecast = VaccinationForecaster.forecastFor(
        makeRecord(nextDueDate: due),
        now: now,
      );

      expect(forecast.status, VaccineStatus.upToDate);
      expect(forecast.nextDueAt, due);
      expect(forecast.daysUntilDue, 157);
      expect(forecast.escalationLevel, 0);
      expect(forecast.isActionable, isFalse);
    });

    test('returns upToDate at 31 days out with default 30-day window', () {
      final forecast = VaccinationForecaster.forecastFor(
        makeRecord(nextDueDate: DateTime(2027, 1, 26)),
        now: now,
      );

      expect(forecast.status, VaccineStatus.upToDate);
      expect(forecast.daysUntilDue, 31);
      expect(forecast.escalationLevel, 0);
    });

    test('returns dueSoon at exact 30-day window boundary', () {
      final forecast = VaccinationForecaster.forecastFor(
        makeRecord(nextDueDate: DateTime(2027, 1, 25)),
        now: now,
      );

      expect(forecast.status, VaccineStatus.dueSoon);
      expect(forecast.daysUntilDue, 30);
      expect(forecast.escalationLevel, 0);
      expect(forecast.isActionable, isTrue);
    });

    test('returns dueSoon when due tomorrow', () {
      final forecast = VaccinationForecaster.forecastFor(
        makeRecord(nextDueDate: DateTime(2026, 12, 27, 0, 1)),
        now: now,
      );

      expect(forecast.status, VaccineStatus.dueSoon);
      expect(forecast.daysUntilDue, 1);
      expect(forecast.escalationLevel, 0);
    });

    test('respects custom dueSoonWindowDays', () {
      final record = makeRecord(nextDueDate: DateTime(2027, 1, 10));

      final narrow = VaccinationForecaster.forecastFor(
        record,
        now: now,
        dueSoonWindowDays: 10,
      );
      expect(narrow.status, VaccineStatus.upToDate);
      expect(narrow.daysUntilDue, 15);

      final exact = VaccinationForecaster.forecastFor(
        record,
        now: now,
        dueSoonWindowDays: 15,
      );
      expect(exact.status, VaccineStatus.dueSoon);
    });

    test('handles dueSoonWindowDays of zero cleanly', () {
      final tomorrow = VaccinationForecaster.forecastFor(
        makeRecord(nextDueDate: DateTime(2026, 12, 27)),
        now: now,
        dueSoonWindowDays: 0,
      );
      final today = VaccinationForecaster.forecastFor(
        makeRecord(nextDueDate: DateTime(2026, 12, 26)),
        now: now,
        dueSoonWindowDays: 0,
      );

      expect(tomorrow.status, VaccineStatus.upToDate);
      expect(today.status, VaccineStatus.dueToday);
    });

    test('throws ArgumentError for negative dueSoonWindowDays', () {
      expect(
        () => VaccinationForecaster.forecastFor(
          makeRecord(nextDueDate: DateTime(2027, 1, 1)),
          now: now,
          dueSoonWindowDays: -1,
        ),
        throwsArgumentError,
      );
    });

    test('returns dueToday regardless of time-of-day differences', () {
      final forecast = VaccinationForecaster.forecastFor(
        makeRecord(nextDueDate: DateTime(2026, 12, 26, 23, 59)),
        now: DateTime(2026, 12, 26, 0, 1),
      );

      expect(forecast.status, VaccineStatus.dueToday);
      expect(forecast.daysUntilDue, 0);
      expect(forecast.escalationLevel, 0);
      expect(forecast.isActionable, isTrue);
    });

    test('returns overdue escalation 1 when 1 day overdue', () {
      final forecast = VaccinationForecaster.forecastFor(
        makeRecord(nextDueDate: DateTime(2026, 12, 25)),
        now: now,
      );

      expect(forecast.status, VaccineStatus.overdue);
      expect(forecast.daysUntilDue, -1);
      expect(forecast.escalationLevel, 1);
      expect(forecast.isActionable, isTrue);
    });

    test('returns overdue escalation 1 at exact 30-day overdue boundary', () {
      final forecast = VaccinationForecaster.forecastFor(
        makeRecord(nextDueDate: DateTime(2026, 11, 26)),
        now: now,
      );

      expect(forecast.status, VaccineStatus.overdue);
      expect(forecast.daysUntilDue, -30);
      expect(forecast.escalationLevel, 1);
    });

    test('returns overdue escalation 2 when 31 days overdue', () {
      final forecast = VaccinationForecaster.forecastFor(
        makeRecord(nextDueDate: DateTime(2026, 11, 25)),
        now: now,
      );

      expect(forecast.status, VaccineStatus.overdue);
      expect(forecast.daysUntilDue, -31);
      expect(forecast.escalationLevel, 2);
    });

    test('returns overdue escalation 2 at exact 90-day overdue boundary', () {
      final forecast = VaccinationForecaster.forecastFor(
        makeRecord(nextDueDate: DateTime(2026, 9, 27)),
        now: now,
      );

      expect(forecast.status, VaccineStatus.overdue);
      expect(forecast.daysUntilDue, -90);
      expect(forecast.escalationLevel, 2);
    });

    test('returns criticalOverdue escalation 3 when 91 days overdue', () {
      final forecast = VaccinationForecaster.forecastFor(
        makeRecord(nextDueDate: DateTime(2026, 9, 26)),
        now: now,
      );

      expect(forecast.status, VaccineStatus.criticalOverdue);
      expect(forecast.daysUntilDue, -91);
      expect(forecast.escalationLevel, 3);
      expect(forecast.isActionable, isTrue);
    });

    test('returns criticalOverdue escalation 3 when a full year overdue', () {
      final forecast = VaccinationForecaster.forecastFor(
        makeRecord(nextDueDate: DateTime(2025, 12, 26)),
        now: now,
      );

      expect(forecast.status, VaccineStatus.criticalOverdue);
      expect(forecast.daysUntilDue, -365);
      expect(forecast.escalationLevel, 3);
    });

    test('preserves petId, title, and lastGivenAt from record', () {
      final given = DateTime(2026, 3, 15);
      final due = DateTime(2027, 3, 15);
      final forecast = VaccinationForecaster.forecastFor(
        makeRecord(petId: 42, title: 'FVRCP', date: given, nextDueDate: due),
        now: now,
      );

      expect(forecast.petId, 42);
      expect(forecast.title, 'FVRCP');
      expect(forecast.lastGivenAt, given);
      expect(forecast.nextDueAt, due);
    });
  });

  group('VaccinationForecaster.forecastAll', () {
    test('returns empty list for empty input', () {
      expect(VaccinationForecaster.forecastAll([], now: now), isEmpty);
    });

    test('sorts all statuses from most urgent to least urgent', () {
      final records = [
        makeRecord(id: 1, title: 'Unknown', nextDueDate: null),
        makeRecord(id: 2, title: 'UpToDate', nextDueDate: DateTime(2027, 8, 1)),
        makeRecord(id: 3, title: 'DueSoon', nextDueDate: DateTime(2027, 1, 5)),
        makeRecord(id: 4, title: 'DueToday', nextDueDate: DateTime(2026, 12, 26)),
        makeRecord(id: 5, title: 'Overdue1', nextDueDate: DateTime(2026, 12, 16)),
        makeRecord(id: 6, title: 'Overdue2', nextDueDate: DateTime(2026, 11, 1)),
        makeRecord(id: 7, title: 'Critical', nextDueDate: DateTime(2026, 6, 1)),
      ];

      final forecasts = VaccinationForecaster.forecastAll(records, now: now);

      expect(
        forecasts.map((f) => f.title).toList(),
        [
          'Critical',
          'Overdue2',
          'Overdue1',
          'DueToday',
          'DueSoon',
          'UpToDate',
          'Unknown',
        ],
      );
    });
  });

  group('VaccinationForecaster.nextDueFrom', () {
    test('adds intervalDays across year boundary', () {
      expect(
        VaccinationForecaster.nextDueFrom(
          givenAt: DateTime(2026, 12, 26, 15, 30),
          intervalDays: 10,
        ),
        DateTime(2027, 1, 5),
      );
    });

    test('handles leap year dates accurately', () {
      expect(
        VaccinationForecaster.nextDueFrom(
          givenAt: DateTime(2024, 2, 28),
          intervalDays: 1,
        ),
        DateTime(2024, 2, 29),
      );
      expect(
        VaccinationForecaster.nextDueFrom(
          givenAt: DateTime(2024, 2, 28),
          intervalDays: 2,
        ),
        DateTime(2024, 3, 1),
      );
    });

    test('throws ArgumentError for zero or negative intervalDays', () {
      expect(
        () => VaccinationForecaster.nextDueFrom(
          givenAt: now,
          intervalDays: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => VaccinationForecaster.nextDueFrom(
          givenAt: now,
          intervalDays: -30,
        ),
        throwsArgumentError,
      );
    });
  });

  group('VaccinationForecaster.standardIntervalDays', () {
    test('returns standard intervals for all known vaccines', () {
      expect(VaccinationForecaster.standardIntervalDays('rabies'), 365);
      expect(VaccinationForecaster.standardIntervalDays('distemper'), 365);
      expect(VaccinationForecaster.standardIntervalDays('parvovirus'), 365);
      expect(VaccinationForecaster.standardIntervalDays('bordetella'), 182);
      expect(
        VaccinationForecaster.standardIntervalDays('feline leukemia'),
        365,
      );
      expect(VaccinationForecaster.standardIntervalDays('fvrcp'), 365);
    });

    test('matches case-insensitively using contains semantics', () {
      expect(
        VaccinationForecaster.standardIntervalDays('  Rabies 1-Year Booster '),
        365,
      );
      expect(
        VaccinationForecaster.standardIntervalDays('CANINE BORDETELLA'),
        182,
      );
      expect(
        VaccinationForecaster.standardIntervalDays('FeLV / Feline Leukemia'),
        365,
      );
    });

    test('returns null for unknown or blank vaccine titles', () {
      expect(VaccinationForecaster.standardIntervalDays(''), isNull);
      expect(VaccinationForecaster.standardIntervalDays('   '), isNull);
      expect(VaccinationForecaster.standardIntervalDays('Leptospirosis'), isNull);
    });
  });

  group('VaccinationForecaster.boosterSeries', () {
    test('returns next 3 annual dates for rabies', () {
      final dates = VaccinationForecaster.boosterSeries(
        title: 'Rabies',
        firstGivenAt: DateTime(2026, 1, 15),
      );

      expect(dates, [
        DateTime(2027, 1, 15),
        DateTime(2028, 1, 15),
        DateTime(2029, 1, 14),
      ]);
    });

    test('uses 182-day interval for bordetella booster series', () {
      final start = DateTime(2026, 1, 1);
      final dates = VaccinationForecaster.boosterSeries(
        title: 'Bordetella intranasal',
        firstGivenAt: start,
      );

      expect(dates, [
        DateTime(2026, 7, 2),
        DateTime(2026, 12, 31),
        DateTime(2027, 7, 1),
      ]);
    });

    test('defaults to 365-day interval for unknown vaccines', () {
      final dates = VaccinationForecaster.boosterSeries(
        title: 'Custom Vaccine',
        firstGivenAt: DateTime(2026, 5, 1),
      );

      expect(dates, [
        DateTime(2027, 5, 1),
        DateTime(2028, 4, 30),
        DateTime(2029, 4, 30),
      ]);
    });
  });

  group('VaccinationForecaster.coverageSummary', () {
    test('returns zero counts and 0.0 ratio for empty list', () {
      final summary = VaccinationForecaster.coverageSummary([]);

      expect(summary.total, 0);
      expect(summary.upToDate, 0);
      expect(summary.dueSoon, 0);
      expect(summary.overdue, 0);
      expect(summary.unknown, 0);
      expect(summary.coverageRatio, 0.0);
    });

    test('returns 1.0 ratio when all forecasts are up to date', () {
      final summary = VaccinationForecaster.coverageSummary([
        const VaccinationForecast(
          petId: 1,
          title: 'Rabies',
          status: VaccineStatus.upToDate,
          daysUntilDue: 120,
          escalationLevel: 0,
        ),
        const VaccinationForecast(
          petId: 1,
          title: 'FVRCP',
          status: VaccineStatus.upToDate,
          daysUntilDue: 90,
          escalationLevel: 0,
        ),
      ]);

      expect(summary.total, 2);
      expect(summary.upToDate, 2);
      expect(summary.coverageRatio, 1.0);
    });

    test('groups dueToday into dueSoon and criticalOverdue into overdue', () {
      final summary = VaccinationForecaster.coverageSummary([
        const VaccinationForecast(
          petId: 1,
          title: 'A',
          status: VaccineStatus.upToDate,
          escalationLevel: 0,
        ),
        const VaccinationForecast(
          petId: 1,
          title: 'B',
          status: VaccineStatus.dueSoon,
          escalationLevel: 0,
        ),
        const VaccinationForecast(
          petId: 1,
          title: 'C',
          status: VaccineStatus.dueToday,
          escalationLevel: 0,
        ),
        const VaccinationForecast(
          petId: 1,
          title: 'D',
          status: VaccineStatus.overdue,
          escalationLevel: 1,
        ),
        const VaccinationForecast(
          petId: 1,
          title: 'E',
          status: VaccineStatus.criticalOverdue,
          escalationLevel: 3,
        ),
        const VaccinationForecast(
          petId: 1,
          title: 'F',
          status: VaccineStatus.unknown,
          escalationLevel: 0,
        ),
      ]);

      expect(summary.total, 6);
      expect(summary.upToDate, 1);
      expect(summary.dueSoon, 2);
      expect(summary.overdue, 2);
      expect(summary.unknown, 1);
      expect(summary.coverageRatio, closeTo(1 / 6, 1e-9));
    });
  });

  group('VaccineSeriesStep', () {
    test('stores const fields accurately', () {
      const step = VaccineSeriesStep(
        title: 'Rabies booster',
        intervalDays: 365,
        isBooster: true,
      );

      expect(step.title, 'Rabies booster');
      expect(step.intervalDays, 365);
      expect(step.isBooster, isTrue);
    });
  });
}
