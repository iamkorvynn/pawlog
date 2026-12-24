import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/date_utils.dart';
import 'package:pawlog/domain/logic/grooming_planner.dart';
import 'package:pawlog/domain/logic/grooming_stats.dart';
import 'package:pawlog/domain/logic/grooming_validators.dart';
import 'package:pawlog/domain/models/grooming.dart';

void main() {
  GroomingLogRecord makeLog({
    required int id,
    required DateTime groomedAt,
    GroomingService service = GroomingService.bath,
    double? cost,
    String? groomerName,
    DateTime? nextDueAt,
    String? notes,
  }) {
    return GroomingLogRecord(
      id: id,
      petId: 1,
      groomedAt: groomedAt,
      service: service,
      cost: cost,
      groomerName: groomerName,
      nextDueAt: nextDueAt,
      notes: notes,
    );
  }

  group('GroomingStats.summarize', () {
    test('returns zeroed summary for empty log list', () {
      final summary = GroomingStats.summarize(const [], DateTime(2026, 12, 26));
      expect(summary.totalSessions, 0);
      expect(summary.totalCost, 0.0);
      expect(summary.averageCost, 0.0);
      expect(summary.byService, isEmpty);
      expect(summary.lastGroomedAt, isNull);
      expect(summary.sessionsThisYear, 0);
    });

    test('summarizes a single priced log', () {
      final groomedAt = DateTime(2026, 12, 10, 14, 30);
      final summary = GroomingStats.summarize(
        [
          makeLog(
            id: 1,
            groomedAt: groomedAt,
            service: GroomingService.fullGroom,
            cost: 85.5,
          ),
        ],
        DateTime(2026, 12, 26),
      );
      expect(summary.totalSessions, 1);
      expect(summary.totalCost, closeTo(85.5, 1e-9));
      expect(summary.averageCost, closeTo(85.5, 1e-9));
      expect(summary.byService, {GroomingService.fullGroom: 1});
      expect(summary.lastGroomedAt, groomedAt);
      expect(summary.sessionsThisYear, 1);
    });

    test('returns zero costs when all logs have null cost', () {
      final summary = GroomingStats.summarize(
        [
          makeLog(
            id: 1,
            groomedAt: DateTime(2026, 12, 1),
            service: GroomingService.brush,
          ),
          makeLog(
            id: 2,
            groomedAt: DateTime(2026, 12, 8),
            service: GroomingService.teethClean,
          ),
        ],
        DateTime(2026, 12, 26),
      );
      expect(summary.totalSessions, 2);
      expect(summary.totalCost, 0.0);
      expect(summary.averageCost, 0.0);
      expect(summary.byService, {
        GroomingService.brush: 1,
        GroomingService.teethClean: 1,
      });
    });

    test('computes averageCost over priced sessions only', () {
      final summary = GroomingStats.summarize(
        [
          makeLog(
            id: 1,
            groomedAt: DateTime(2026, 11, 1),
            service: GroomingService.bath,
            cost: 40.0,
          ),
          makeLog(
            id: 2,
            groomedAt: DateTime(2026, 11, 15),
            service: GroomingService.brush,
            cost: null,
          ),
          makeLog(
            id: 3,
            groomedAt: DateTime(2026, 12, 1),
            service: GroomingService.haircut,
            cost: 80.0,
          ),
        ],
        DateTime(2026, 12, 26),
      );
      expect(summary.totalSessions, 3);
      expect(summary.totalCost, closeTo(120.0, 1e-9));
      expect(summary.averageCost, closeTo(60.0, 1e-9));
    });

    test('finds latest lastGroomedAt regardless of input order', () {
      final latest = DateTime(2026, 12, 20, 16, 45);
      final summary = GroomingStats.summarize(
        [
          makeLog(id: 1, groomedAt: DateTime(2026, 10, 5, 9, 0)),
          makeLog(id: 2, groomedAt: latest),
          makeLog(id: 3, groomedAt: DateTime(2026, 12, 20, 9, 0)),
        ],
        DateTime(2026, 12, 26),
      );
      expect(summary.lastGroomedAt, latest);
    });

    test('counts sessionsThisYear matching now.year only', () {
      final summary = GroomingStats.summarize(
        [
          makeLog(id: 1, groomedAt: DateTime(2025, 12, 31, 23, 59)),
          makeLog(id: 2, groomedAt: DateTime(2026, 1, 1, 0, 1)),
          makeLog(id: 3, groomedAt: DateTime(2026, 6, 15, 12, 0)),
          makeLog(id: 4, groomedAt: DateTime(2027, 1, 2, 10, 0)),
        ],
        DateTime(2026, 12, 26),
      );
      expect(summary.totalSessions, 4);
      expect(summary.sessionsThisYear, 2);
    });

    test('returns an unmodifiable byService map', () {
      final summary = GroomingStats.summarize(
        [makeLog(id: 1, groomedAt: DateTime(2026, 12, 1))],
        DateTime(2026, 12, 26),
      );
      expect(
        () => summary.byService[GroomingService.nailTrim] = 3,
        throwsUnsupportedError,
      );
    });

    test('skips non-finite cost values when summing', () {
      final summary = GroomingStats.summarize(
        [
          makeLog(id: 1, groomedAt: DateTime(2026, 12, 1), cost: 50.0),
          makeLog(id: 2, groomedAt: DateTime(2026, 12, 5), cost: double.nan),
          makeLog(
            id: 3,
            groomedAt: DateTime(2026, 12, 10),
            cost: double.infinity,
          ),
        ],
        DateTime(2026, 12, 26),
      );
      expect(summary.totalCost, closeTo(50.0, 1e-9));
      expect(summary.averageCost, closeTo(50.0, 1e-9));
    });
  });

  group('GroomingStats.costInRange', () {
    test('returns 0.0 for empty list', () {
      expect(
        GroomingStats.costInRange(
          const [],
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 31),
        ),
        0.0,
      );
    });

    test('sums costs inclusively ignoring time-of-day components', () {
      final logs = [
        makeLog(id: 1, groomedAt: DateTime(2026, 11, 30, 23, 59), cost: 100.0),
        makeLog(id: 2, groomedAt: DateTime(2026, 12, 1, 0, 1), cost: 35.0),
        makeLog(id: 3, groomedAt: DateTime(2026, 12, 15, 12, 0), cost: 45.5),
        makeLog(id: 4, groomedAt: DateTime(2026, 12, 31, 23, 59), cost: 19.5),
        makeLog(id: 5, groomedAt: DateTime(2027, 1, 1, 0, 1), cost: 200.0),
      ];
      expect(
        GroomingStats.costInRange(
          logs,
          DateTime(2026, 12, 1, 18, 0),
          DateTime(2026, 12, 31, 6, 0),
        ),
        closeTo(100.0, 1e-9),
      );
    });

    test('returns 0.0 when end date precedes start date', () {
      final logs = [
        makeLog(id: 1, groomedAt: DateTime(2026, 12, 10), cost: 50.0),
      ];
      expect(
        GroomingStats.costInRange(
          logs,
          DateTime(2026, 12, 20),
          DateTime(2026, 12, 5),
        ),
        0.0,
      );
    });

    test('skips logs with null or non-finite cost', () {
      final logs = [
        makeLog(id: 1, groomedAt: DateTime(2026, 12, 10), cost: null),
        makeLog(id: 2, groomedAt: DateTime(2026, 12, 11), cost: 25.0),
        makeLog(id: 3, groomedAt: DateTime(2026, 12, 12), cost: double.nan),
      ];
      expect(
        GroomingStats.costInRange(
          logs,
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 31),
        ),
        closeTo(25.0, 1e-9),
      );
    });

    test('handles single-day range and year boundary span', () {
      final logs = [
        makeLog(id: 1, groomedAt: DateTime(2026, 12, 31, 9, 0), cost: 30.0),
        makeLog(id: 2, groomedAt: DateTime(2027, 1, 1, 10, 0), cost: 40.0),
      ];
      expect(
        GroomingStats.costInRange(
          logs,
          DateTime(2026, 12, 31),
          DateTime(2026, 12, 31),
        ),
        closeTo(30.0, 1e-9),
      );
      expect(
        GroomingStats.costInRange(
          logs,
          DateTime(2026, 12, 31),
          DateTime(2027, 1, 1),
        ),
        closeTo(70.0, 1e-9),
      );
    });
  });

  group('GroomingStats.mostFrequentService', () {
    test('returns null for empty list', () {
      expect(GroomingStats.mostFrequentService(const []), isNull);
    });

    test('returns the sole service for a single log', () {
      expect(
        GroomingStats.mostFrequentService([
          makeLog(
            id: 1,
            groomedAt: DateTime(2026, 12, 1),
            service: GroomingService.earClean,
          ),
        ]),
        GroomingService.earClean,
      );
    });

    test('returns service with highest count', () {
      final logs = [
        makeLog(id: 1, groomedAt: DateTime(2026, 12, 1), service: GroomingService.bath),
        makeLog(id: 2, groomedAt: DateTime(2026, 12, 2), service: GroomingService.brush),
        makeLog(id: 3, groomedAt: DateTime(2026, 12, 9), service: GroomingService.brush),
        makeLog(id: 4, groomedAt: DateTime(2026, 12, 16), service: GroomingService.brush),
        makeLog(id: 5, groomedAt: DateTime(2026, 12, 20), service: GroomingService.nailTrim),
      ];
      expect(GroomingStats.mostFrequentService(logs), GroomingService.brush);
    });

    test('breaks ties deterministically by enum order', () {
      final logs = [
        makeLog(id: 1, groomedAt: DateTime(2026, 12, 1), service: GroomingService.nailTrim),
        makeLog(id: 2, groomedAt: DateTime(2026, 12, 2), service: GroomingService.haircut),
        makeLog(id: 3, groomedAt: DateTime(2026, 12, 15), service: GroomingService.nailTrim),
        makeLog(id: 4, groomedAt: DateTime(2026, 12, 20), service: GroomingService.haircut),
      ];
      expect(GroomingStats.mostFrequentService(logs), GroomingService.haircut);
    });
  });

  group('GroomingStats.averageIntervalDays', () {
    test('returns null when fewer than 2 logs match the service', () {
      expect(
        GroomingStats.averageIntervalDays(const [], GroomingService.bath),
        isNull,
      );
      final logs = [
        makeLog(id: 1, groomedAt: DateTime(2026, 12, 1), service: GroomingService.bath),
        makeLog(id: 2, groomedAt: DateTime(2026, 12, 10), service: GroomingService.brush),
        makeLog(id: 3, groomedAt: DateTime(2026, 12, 20), service: GroomingService.brush),
      ];
      expect(
        GroomingStats.averageIntervalDays(logs, GroomingService.bath),
        isNull,
      );
    });

    test('computes exact interval between two matching sessions', () {
      final logs = [
        makeLog(id: 1, groomedAt: DateTime(2026, 12, 1, 20, 0), service: GroomingService.nailTrim),
        makeLog(id: 2, groomedAt: DateTime(2026, 12, 22, 8, 0), service: GroomingService.nailTrim),
      ];
      expect(
        GroomingStats.averageIntervalDays(logs, GroomingService.nailTrim),
        closeTo(21.0, 1e-9),
      );
    });

    test('sorts unsorted logs and ignores unrelated services', () {
      final logs = [
        makeLog(id: 3, groomedAt: DateTime(2026, 12, 26), service: GroomingService.bath),
        makeLog(id: 4, groomedAt: DateTime(2026, 12, 5), service: GroomingService.teethClean),
        makeLog(id: 1, groomedAt: DateTime(2026, 11, 1), service: GroomingService.bath),
        makeLog(id: 2, groomedAt: DateTime(2026, 11, 21), service: GroomingService.bath),
      ];
      // Gaps: 20 days (Nov 1 -> Nov 21) + 35 days (Nov 21 -> Dec 26) = 55 / 2 = 27.5
      expect(
        GroomingStats.averageIntervalDays(logs, GroomingService.bath),
        closeTo(27.5, 1e-9),
      );
      expect(logs.first.id, 3);
    });

    test('returns 0.0 when matching sessions occur on the same calendar day', () {
      final logs = [
        makeLog(id: 1, groomedAt: DateTime(2026, 12, 15, 8, 0), service: GroomingService.brush),
        makeLog(id: 2, groomedAt: DateTime(2026, 12, 15, 20, 0), service: GroomingService.brush),
      ];
      expect(
        GroomingStats.averageIntervalDays(logs, GroomingService.brush),
        0.0,
      );
    });

    test('handles leap year calendar boundary accurately', () {
      final logs = [
        makeLog(id: 1, groomedAt: DateTime(2028, 2, 20), service: GroomingService.bath),
        makeLog(id: 2, groomedAt: DateTime(2028, 3, 1), service: GroomingService.bath),
      ];
      expect(
        GroomingStats.averageIntervalDays(logs, GroomingService.bath),
        closeTo(10.0, 1e-9),
      );
    });
  });

  group('GroomingValidators', () {
    test('validateCost is optional and accepts 0..100000 inclusive', () {
      expect(GroomingValidators.validateCost(null), isNull);
      expect(GroomingValidators.validateCost(''), isNull);
      expect(GroomingValidators.validateCost('   '), isNull);
      expect(GroomingValidators.validateCost('0'), isNull);
      expect(GroomingValidators.validateCost(' 65.50 '), isNull);
      expect(GroomingValidators.validateCost('100000'), isNull);
    });

    test('validateCost rejects negative, overflow, and non-numeric values', () {
      expect(GroomingValidators.validateCost('-0.01'), isNotNull);
      expect(GroomingValidators.validateCost('100000.01'), isNotNull);
      expect(GroomingValidators.validateCost('NaN'), isNotNull);
      expect(GroomingValidators.validateCost('Infinity'), isNotNull);
      expect(GroomingValidators.validateCost('free'), isNotNull);
    });

    test('validateIntervalDays accepts 1..365 inclusive and rejects invalid', () {
      expect(GroomingValidators.validateIntervalDays(1), isNull);
      expect(GroomingValidators.validateIntervalDays(30), isNull);
      expect(GroomingValidators.validateIntervalDays(365), isNull);
      expect(GroomingValidators.validateIntervalDays(null), isNotNull);
      expect(GroomingValidators.validateIntervalDays(0), isNotNull);
      expect(GroomingValidators.validateIntervalDays(-7), isNotNull);
      expect(GroomingValidators.validateIntervalDays(366), isNotNull);
    });

    test('validateGroomerName is optional and enforces max 60 characters', () {
      expect(GroomingValidators.validateGroomerName(null), isNull);
      expect(GroomingValidators.validateGroomerName(''), isNull);
      expect(GroomingValidators.validateGroomerName('   '), isNull);
      expect(GroomingValidators.validateGroomerName('Happy Paws Salon'), isNull);
      expect(GroomingValidators.validateGroomerName('a' * 60), isNull);
      expect(GroomingValidators.validateGroomerName('  ${'a' * 60}  '), isNull);
      expect(GroomingValidators.validateGroomerName('a' * 61), isNotNull);
    });

    test('validateNotes is optional and enforces max 500 characters', () {
      expect(GroomingValidators.validateNotes(null), isNull);
      expect(GroomingValidators.validateNotes(''), isNull);
      expect(GroomingValidators.validateNotes('   '), isNull);
      expect(GroomingValidators.validateNotes('Sensitive skin shampoo used'), isNull);
      expect(GroomingValidators.validateNotes('n' * 500), isNull);
      expect(GroomingValidators.validateNotes('  ${'n' * 500}  '), isNull);
      expect(GroomingValidators.validateNotes('n' * 501), isNotNull);
    });
  });

  group('Fixed-date parsing and record integration', () {
    test('tryParseIso parses fixed UTC timestamp and rejects invalid strings', () {
      final parsed = PawDateUtils.tryParseIso('2026-12-26T17:41:07Z');
      expect(parsed, DateTime.utc(2026, 12, 26, 17, 41, 7));
      expect(PawDateUtils.tryParseIso(''), isNull);
      expect(PawDateUtils.tryParseIso('not-a-date'), isNull);
      expect(PawDateUtils.tryParseIso(null), isNull);
    });

    test('constructs GroomingLogRecord from parsed fixed date and strict service', () {
      final groomedAt = PawDateUtils.tryParseIso('2026-12-12T10:30:00')!;
      final nextDueAt = PawDateUtils.tryParseIso('2027-01-02T10:30:00')!;
      final service = GroomingService.tryParseStrict('nail_trim')!;

      final log = GroomingLogRecord(
        id: 10,
        petId: 2,
        groomedAt: groomedAt,
        service: service,
        cost: 28.0,
        groomerName: 'Clover Grooming',
        nextDueAt: nextDueAt,
        notes: 'Calm during trim',
      );
      expect(log.service, GroomingService.nailTrim);
      expect(log.groomedAt, DateTime(2026, 12, 12, 10, 30));
      expect(log.nextDueAt, DateTime(2027, 1, 2, 10, 30));
      expect(log.cost, 28.0);
      expect(log.groomerName, 'Clover Grooming');
      expect(log.notes, 'Calm during trim');
    });

    test('constructs GroomingPlanRecord from parsed fixed date and strict coat type', () {
      final lastGroomed = PawDateUtils.tryParseIso('2026-12-01T09:00:00')!;
      final service = GroomingService.tryParseStrict('full_groom')!;
      final coat = CoatType.tryParseStrict('double_coat')!;
      final interval = GroomingPlanner.recommendedIntervalDays(
        service: service,
        coatType: coat,
      );
      final nextDue = GroomingPlanner.nextDue(
        lastGroomedAt: lastGroomed,
        service: service,
        coatType: coat,
      );
      final plan = GroomingPlanRecord(
        id: 7,
        petId: 2,
        service: service,
        intervalDays: interval,
        coatType: coat,
        lastGroomedAt: lastGroomed,
        nextDueAt: nextDue,
        createdAt: lastGroomed,
        updatedAt: lastGroomed,
      );
      expect(plan.intervalDays, 34);
      expect(plan.nextDueAt, DateTime(2027, 1, 4));
      expect(
        GroomingPlanner.dueStatus(
          plan: plan,
          now: DateTime(2026, 12, 26),
        ),
        GroomingDueStatus.scheduled,
      );
      expect(plan.isOverdueOn(DateTime(2027, 1, 5)), isTrue);
    });
  });
}
