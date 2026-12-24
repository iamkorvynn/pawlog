import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/grooming_planner.dart';
import 'package:pawlog/domain/models/grooming.dart';

void main() {
  GroomingPlanRecord makePlan({
    required int id,
    GroomingService service = GroomingService.bath,
    CoatType coatType = CoatType.medium,
    int intervalDays = 30,
    DateTime? lastGroomedAt,
    required DateTime nextDueAt,
    bool isActive = true,
  }) {
    final stamp = DateTime(2026, 12, 1, 9, 0);
    return GroomingPlanRecord(
      id: id,
      petId: 1,
      service: service,
      intervalDays: intervalDays,
      coatType: coatType,
      lastGroomedAt: lastGroomedAt,
      nextDueAt: nextDueAt,
      isActive: isActive,
      createdAt: stamp,
      updatedAt: stamp,
    );
  }

  group('GroomingService enum', () {
    test('exposes exact defaultIntervalDays for every service', () {
      expect(GroomingService.bath.defaultIntervalDays, 30);
      expect(GroomingService.brush.defaultIntervalDays, 7);
      expect(GroomingService.haircut.defaultIntervalDays, 42);
      expect(GroomingService.nailTrim.defaultIntervalDays, 21);
      expect(GroomingService.earClean.defaultIntervalDays, 30);
      expect(GroomingService.teethClean.defaultIntervalDays, 7);
      expect(GroomingService.deShed.defaultIntervalDays, 30);
      expect(GroomingService.fullGroom.defaultIntervalDays, 42);
    });

    test('exposes unique storageKeys and non-empty labels', () {
      final keys = <String>{};
      for (final service in GroomingService.values) {
        expect(service.label, isNotEmpty);
        expect(service.storageKey, isNotEmpty);
        expect(keys.add(service.storageKey), isTrue);
      }
      expect(keys.length, 8);
    });

    test('fromStorageKey round-trips all values and falls back to bath', () {
      for (final service in GroomingService.values) {
        expect(GroomingService.fromStorageKey(service.storageKey), service);
      }
      expect(GroomingService.fromStorageKey(null), GroomingService.bath);
      expect(GroomingService.fromStorageKey('unknown'), GroomingService.bath);
      expect(GroomingService.fromStorageKey(''), GroomingService.bath);
    });

    test('tryParseStrict matches exact storageKeys and rejects invalid inputs', () {
      for (final service in GroomingService.values) {
        expect(GroomingService.tryParseStrict(service.storageKey), service);
      }
      expect(GroomingService.tryParseStrict('BATH'), isNull);
      expect(GroomingService.tryParseStrict('nailTrim'), isNull);
      expect(GroomingService.tryParseStrict('unknown'), isNull);
      expect(GroomingService.tryParseStrict(null), isNull);
      expect(GroomingService.tryParseStrict(42), isNull);
    });
  });

  group('CoatType enum', () {
    test('exposes exact intervalFactor for every coat type', () {
      expect(CoatType.short.intervalFactor, 1.2);
      expect(CoatType.medium.intervalFactor, 1.0);
      expect(CoatType.long.intervalFactor, 0.7);
      expect(CoatType.doubleCoat.intervalFactor, 0.8);
      expect(CoatType.curly.intervalFactor, 0.75);
      expect(CoatType.hairless.intervalFactor, 1.5);
    });

    test('exposes unique storageKeys and non-empty labels', () {
      final keys = <String>{};
      for (final coat in CoatType.values) {
        expect(coat.label, isNotEmpty);
        expect(coat.storageKey, isNotEmpty);
        expect(keys.add(coat.storageKey), isTrue);
      }
      expect(keys.length, 6);
    });

    test('fromStorageKey round-trips all values and falls back to medium', () {
      for (final coat in CoatType.values) {
        expect(CoatType.fromStorageKey(coat.storageKey), coat);
      }
      expect(CoatType.fromStorageKey(null), CoatType.medium);
      expect(CoatType.fromStorageKey('unknown'), CoatType.medium);
    });

    test('tryParseStrict matches exact storageKeys and rejects invalid inputs', () {
      for (final coat in CoatType.values) {
        expect(CoatType.tryParseStrict(coat.storageKey), coat);
      }
      expect(CoatType.tryParseStrict('doubleCoat'), isNull);
      expect(CoatType.tryParseStrict('SHORT'), isNull);
      expect(CoatType.tryParseStrict(''), isNull);
      expect(CoatType.tryParseStrict(null), isNull);
      expect(CoatType.tryParseStrict(true), isNull);
    });
  });

  group('GroomingPlanRecord.isOverdueOn', () {
    test('returns true when due date is strictly before reference day', () {
      final plan = makePlan(id: 1, nextDueAt: DateTime(2026, 12, 20, 18, 0));
      expect(plan.isOverdueOn(DateTime(2026, 12, 21, 0, 1)), isTrue);
    });

    test('returns false when due date is on the same calendar day', () {
      final plan = makePlan(id: 1, nextDueAt: DateTime(2026, 12, 20, 6, 0));
      expect(plan.isOverdueOn(DateTime(2026, 12, 20, 23, 59)), isFalse);
    });

    test('returns false when due date is in the future', () {
      final plan = makePlan(id: 1, nextDueAt: DateTime(2026, 12, 25));
      expect(plan.isOverdueOn(DateTime(2026, 12, 20)), isFalse);
    });

    test('returns false when plan is inactive even if past due', () {
      final plan = makePlan(
        id: 1,
        nextDueAt: DateTime(2026, 12, 1),
        isActive: false,
      );
      expect(plan.isOverdueOn(DateTime(2026, 12, 26)), isFalse);
    });
  });

  group('GroomingPlanner.recommendedIntervalDays', () {
    test('keeps baseline interval for medium coat across all services', () {
      for (final service in GroomingService.values) {
        expect(
          GroomingPlanner.recommendedIntervalDays(
            service: service,
            coatType: CoatType.medium,
          ),
          service.defaultIntervalDays,
        );
      }
    });

    test('calculates rounded intervals for bath across all coat types', () {
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.bath,
          coatType: CoatType.short,
        ),
        36,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.bath,
          coatType: CoatType.long,
        ),
        21,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.bath,
          coatType: CoatType.doubleCoat,
        ),
        24,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.bath,
          coatType: CoatType.curly,
        ),
        23,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.bath,
          coatType: CoatType.hairless,
        ),
        45,
      );
    });

    test('rounds brush intervals accurately', () {
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.brush,
          coatType: CoatType.short,
        ),
        8,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.brush,
          coatType: CoatType.long,
        ),
        5,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.brush,
          coatType: CoatType.doubleCoat,
        ),
        6,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.brush,
          coatType: CoatType.curly,
        ),
        5,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.brush,
          coatType: CoatType.hairless,
        ),
        11,
      );
    });

    test('rounds haircut and fullGroom intervals accurately', () {
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.haircut,
          coatType: CoatType.short,
        ),
        50,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.haircut,
          coatType: CoatType.long,
        ),
        29,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.haircut,
          coatType: CoatType.doubleCoat,
        ),
        34,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.haircut,
          coatType: CoatType.curly,
        ),
        32,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.fullGroom,
          coatType: CoatType.hairless,
        ),
        63,
      );
    });

    test('rounds nailTrim intervals accurately', () {
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.nailTrim,
          coatType: CoatType.short,
        ),
        25,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.nailTrim,
          coatType: CoatType.long,
        ),
        15,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.nailTrim,
          coatType: CoatType.doubleCoat,
        ),
        17,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.nailTrim,
          coatType: CoatType.curly,
        ),
        16,
      );
      expect(
        GroomingPlanner.recommendedIntervalDays(
          service: GroomingService.nailTrim,
          coatType: CoatType.hairless,
        ),
        32,
      );
    });

    test('never returns less than 1 for any service and coat combination', () {
      for (final service in GroomingService.values) {
        for (final coat in CoatType.values) {
          expect(
            GroomingPlanner.recommendedIntervalDays(
              service: service,
              coatType: coat,
            ),
            greaterThanOrEqualTo(1),
          );
        }
      }
    });
  });

  group('GroomingPlanner.nextDue', () {
    test('uses recommended interval when customIntervalDays is omitted', () {
      final due = GroomingPlanner.nextDue(
        lastGroomedAt: DateTime(2026, 12, 1, 14, 30),
        service: GroomingService.bath,
        coatType: CoatType.long,
      );
      expect(due, DateTime(2026, 12, 22));
    });

    test('uses customIntervalDays when provided', () {
      final due = GroomingPlanner.nextDue(
        lastGroomedAt: DateTime(2026, 12, 1, 9, 15),
        service: GroomingService.bath,
        coatType: CoatType.medium,
        customIntervalDays: 14,
      );
      expect(due, DateTime(2026, 12, 15));
    });

    test('crosses year boundary correctly', () {
      final due = GroomingPlanner.nextDue(
        lastGroomedAt: DateTime(2026, 12, 20),
        service: GroomingService.nailTrim,
        coatType: CoatType.medium,
      );
      expect(due, DateTime(2027, 1, 10));
    });

    test('handles leap year February 2028 correctly', () {
      final due = GroomingPlanner.nextDue(
        lastGroomedAt: DateTime(2028, 2, 15),
        service: GroomingService.nailTrim,
        coatType: CoatType.medium,
      );
      expect(due, DateTime(2028, 3, 7));
    });

    test('throws ArgumentError when customIntervalDays is zero or negative', () {
      expect(
        () => GroomingPlanner.nextDue(
          lastGroomedAt: DateTime(2026, 12, 1),
          service: GroomingService.bath,
          coatType: CoatType.medium,
          customIntervalDays: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => GroomingPlanner.nextDue(
          lastGroomedAt: DateTime(2026, 12, 1),
          service: GroomingService.bath,
          coatType: CoatType.medium,
          customIntervalDays: -5,
        ),
        throwsArgumentError,
      );
    });
  });

  group('GroomingPlanner.daysUntilDue and dueStatus', () {
    test('daysUntilDue returns negative, zero, and positive calendar deltas', () {
      final now = DateTime(2026, 12, 26, 22, 0);
      expect(
        GroomingPlanner.daysUntilDue(
          plan: makePlan(id: 1, nextDueAt: DateTime(2026, 12, 21, 5, 0)),
          now: now,
        ),
        -5,
      );
      expect(
        GroomingPlanner.daysUntilDue(
          plan: makePlan(id: 2, nextDueAt: DateTime(2026, 12, 26, 1, 0)),
          now: now,
        ),
        0,
      );
      expect(
        GroomingPlanner.daysUntilDue(
          plan: makePlan(id: 3, nextDueAt: DateTime(2027, 1, 2, 12, 0)),
          now: now,
        ),
        7,
      );
    });

    test('GroomingDueStatus exposes readable labels', () {
      expect(GroomingDueStatus.overdue.label, 'Overdue');
      expect(GroomingDueStatus.dueToday.label, 'Due today');
      expect(GroomingDueStatus.dueSoon.label, 'Due soon');
      expect(GroomingDueStatus.scheduled.label, 'Scheduled');
    });

    test('dueStatus classifies overdue and dueToday', () {
      final now = DateTime(2026, 12, 26, 12, 0);
      expect(
        GroomingPlanner.dueStatus(
          plan: makePlan(id: 1, nextDueAt: DateTime(2026, 12, 25)),
          now: now,
        ),
        GroomingDueStatus.overdue,
      );
      expect(
        GroomingPlanner.dueStatus(
          plan: makePlan(id: 2, nextDueAt: DateTime(2026, 12, 26, 23, 59)),
          now: now,
        ),
        GroomingDueStatus.dueToday,
      );
    });

    test('dueStatus classifies dueSoon boundary (1..7) and scheduled (8+)', () {
      final now = DateTime(2026, 12, 26);
      expect(
        GroomingPlanner.dueStatus(
          plan: makePlan(id: 1, nextDueAt: DateTime(2026, 12, 27)),
          now: now,
        ),
        GroomingDueStatus.dueSoon,
      );
      expect(
        GroomingPlanner.dueStatus(
          plan: makePlan(id: 2, nextDueAt: DateTime(2027, 1, 2)),
          now: now,
        ),
        GroomingDueStatus.dueSoon,
      );
      expect(
        GroomingPlanner.dueStatus(
          plan: makePlan(id: 3, nextDueAt: DateTime(2027, 1, 3)),
          now: now,
        ),
        GroomingDueStatus.scheduled,
      );
    });

    test('dueStatus supports custom dueSoonWindowDays and rejects negative', () {
      final now = DateTime(2026, 12, 26);
      final plan = makePlan(id: 1, nextDueAt: DateTime(2026, 12, 29));
      expect(
        GroomingPlanner.dueStatus(plan: plan, now: now, dueSoonWindowDays: 2),
        GroomingDueStatus.scheduled,
      );
      expect(
        GroomingPlanner.dueStatus(plan: plan, now: now, dueSoonWindowDays: 3),
        GroomingDueStatus.dueSoon,
      );
      expect(
        () => GroomingPlanner.dueStatus(
          plan: plan,
          now: now,
          dueSoonWindowDays: -1,
        ),
        throwsArgumentError,
      );
    });
  });

  group('GroomingPlanner.upcomingPlans and overduePlans', () {
    test('upcomingPlans returns active due-today and future plans sorted by due date then id', () {
      final now = DateTime(2026, 12, 26);
      final plans = [
        makePlan(id: 5, nextDueAt: DateTime(2027, 1, 10)),
        makePlan(id: 4, nextDueAt: DateTime(2026, 12, 26)),
        makePlan(id: 2, nextDueAt: DateTime(2026, 12, 26)),
        makePlan(id: 1, nextDueAt: DateTime(2026, 12, 20)),
        makePlan(id: 3, nextDueAt: DateTime(2026, 12, 29), isActive: false),
        makePlan(id: 6, nextDueAt: DateTime(2026, 12, 30)),
      ];
      final upcoming = GroomingPlanner.upcomingPlans(plans, now);
      expect(upcoming.map((p) => p.id).toList(), [2, 4, 6, 5]);
      // Input list order remains unchanged.
      expect(plans.first.id, 5);
    });

    test('upcomingPlans returns empty list when no active upcoming plans exist', () {
      final now = DateTime(2026, 12, 26);
      final plans = [
        makePlan(id: 1, nextDueAt: DateTime(2026, 12, 20)),
        makePlan(id: 2, nextDueAt: DateTime(2026, 12, 30), isActive: false),
      ];
      expect(GroomingPlanner.upcomingPlans(plans, now), isEmpty);
    });

    test('overduePlans returns active past-due plans sorted most overdue first then id', () {
      final now = DateTime(2026, 12, 26);
      final plans = [
        makePlan(id: 5, nextDueAt: DateTime(2026, 12, 25)),
        makePlan(id: 3, nextDueAt: DateTime(2026, 12, 10)),
        makePlan(id: 1, nextDueAt: DateTime(2026, 12, 10)),
        makePlan(id: 2, nextDueAt: DateTime(2026, 12, 26)),
        makePlan(id: 4, nextDueAt: DateTime(2026, 12, 1), isActive: false),
        makePlan(id: 6, nextDueAt: DateTime(2027, 1, 5)),
      ];
      final overdue = GroomingPlanner.overduePlans(plans, now);
      expect(overdue.map((p) => p.id).toList(), [1, 3, 5]);
      expect(plans.first.id, 5);
    });

    test('overduePlans returns empty list for empty input', () {
      expect(GroomingPlanner.overduePlans(const [], DateTime(2026, 12, 26)), isEmpty);
    });
  });

  group('GroomingPlanner.seasonalTip', () {
    test('returns non-empty tip for every coat type in every month', () {
      for (var month = 1; month <= 12; month++) {
        for (final coat in CoatType.values) {
          final tip = GroomingPlanner.seasonalTip(
            coatType: coat,
            month: month,
          );
          expect(tip.trim(), isNotEmpty);
        }
      }
    });

    test('groups months into meteorological seasons consistently', () {
      for (final coat in CoatType.values) {
        final dec = GroomingPlanner.seasonalTip(coatType: coat, month: 12);
        final jan = GroomingPlanner.seasonalTip(coatType: coat, month: 1);
        final feb = GroomingPlanner.seasonalTip(coatType: coat, month: 2);
        expect(dec, jan);
        expect(jan, feb);

        final mar = GroomingPlanner.seasonalTip(coatType: coat, month: 3);
        final may = GroomingPlanner.seasonalTip(coatType: coat, month: 5);
        expect(mar, may);

        final jun = GroomingPlanner.seasonalTip(coatType: coat, month: 6);
        final aug = GroomingPlanner.seasonalTip(coatType: coat, month: 8);
        expect(jun, aug);

        final sep = GroomingPlanner.seasonalTip(coatType: coat, month: 9);
        final nov = GroomingPlanner.seasonalTip(coatType: coat, month: 11);
        expect(sep, nov);

        expect({dec, mar, jun, sep}.length, 4);
      }
    });

    test('provides distinct tips across coat types within the same season', () {
      for (final month in const [1, 4, 7, 10]) {
        final tips = {
          for (final coat in CoatType.values)
            GroomingPlanner.seasonalTip(coatType: coat, month: month),
        };
        expect(tips.length, CoatType.values.length);
      }
    });

    test('throws ArgumentError for months outside 1..12', () {
      expect(
        () => GroomingPlanner.seasonalTip(coatType: CoatType.short, month: 0),
        throwsArgumentError,
      );
      expect(
        () => GroomingPlanner.seasonalTip(coatType: CoatType.short, month: 13),
        throwsArgumentError,
      );
      expect(
        () => GroomingPlanner.seasonalTip(coatType: CoatType.short, month: -3),
        throwsArgumentError,
      );
    });
  });
}
