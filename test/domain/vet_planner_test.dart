import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/vet_planner.dart';
import 'package:pawlog/domain/models/vet_visit.dart';

void main() {
  final fixedNow = DateTime(2026, 12, 26, 12, 0);

  VetAppointmentRecord makeAppointment({
    required int id,
    String title = 'Annual visit',
    VetVisitType visitType = VetVisitType.checkup,
    required DateTime scheduledAt,
    String? clinic,
    String? vetName,
    double? estimatedCost,
    double? actualCost,
    AppointmentStatus status = AppointmentStatus.scheduled,
    String? notes,
  }) {
    final stamp = DateTime(2026, 12, 1, 9, 0);
    return VetAppointmentRecord(
      id: id,
      petId: 1,
      title: title,
      visitType: visitType,
      scheduledAt: scheduledAt,
      clinic: clinic,
      vetName: vetName,
      estimatedCost: estimatedCost,
      actualCost: actualCost,
      status: status,
      notes: notes,
      createdAt: stamp,
      updatedAt: stamp,
    );
  }

  group('VetVisitType enum', () {
    test('exposes exact defaultIntervalDays for every visit type', () {
      expect(VetVisitType.checkup.defaultIntervalDays, 365);
      expect(VetVisitType.vaccination.defaultIntervalDays, 365);
      expect(VetVisitType.dental.defaultIntervalDays, 365);
      expect(VetVisitType.surgery.defaultIntervalDays, 0);
      expect(VetVisitType.emergency.defaultIntervalDays, 0);
      expect(VetVisitType.followUp.defaultIntervalDays, 30);
      expect(VetVisitType.labWork.defaultIntervalDays, 180);
      expect(VetVisitType.other.defaultIntervalDays, 0);
    });

    test('exposes unique storageKeys and non-empty labels', () {
      final keys = <String>{};
      for (final type in VetVisitType.values) {
        expect(type.label, isNotEmpty);
        expect(type.storageKey, isNotEmpty);
        expect(keys.add(type.storageKey), isTrue);
      }
      expect(keys.length, 8);
    });

    test('fromStorageKey round-trips all values and falls back to other', () {
      for (final type in VetVisitType.values) {
        expect(VetVisitType.fromStorageKey(type.storageKey), type);
      }
      expect(VetVisitType.fromStorageKey(null), VetVisitType.other);
      expect(VetVisitType.fromStorageKey(''), VetVisitType.other);
      expect(VetVisitType.fromStorageKey('unknown'), VetVisitType.other);
    });

    test('tryParseStrict matches exact storageKeys and rejects invalid inputs', () {
      for (final type in VetVisitType.values) {
        expect(VetVisitType.tryParseStrict(type.storageKey), type);
      }
      expect(VetVisitType.tryParseStrict('followUp'), isNull);
      expect(VetVisitType.tryParseStrict('labWork'), isNull);
      expect(VetVisitType.tryParseStrict('CHECKUP'), isNull);
      expect(VetVisitType.tryParseStrict(''), isNull);
      expect(VetVisitType.tryParseStrict(null), isNull);
      expect(VetVisitType.tryParseStrict(123), isNull);
    });
  });

  group('AppointmentStatus enum', () {
    test('exposes unique storageKeys and non-empty labels', () {
      final keys = <String>{};
      for (final status in AppointmentStatus.values) {
        expect(status.label, isNotEmpty);
        expect(status.storageKey, isNotEmpty);
        expect(keys.add(status.storageKey), isTrue);
      }
      expect(keys.length, 4);
    });

    test('fromStorageKey round-trips all values and falls back to scheduled', () {
      for (final status in AppointmentStatus.values) {
        expect(AppointmentStatus.fromStorageKey(status.storageKey), status);
      }
      expect(AppointmentStatus.fromStorageKey(null), AppointmentStatus.scheduled);
      expect(AppointmentStatus.fromStorageKey('unknown'), AppointmentStatus.scheduled);
    });

    test('tryParseStrict matches exact storageKeys and rejects invalid inputs', () {
      for (final status in AppointmentStatus.values) {
        expect(AppointmentStatus.tryParseStrict(status.storageKey), status);
      }
      expect(AppointmentStatus.tryParseStrict('COMPLETED'), isNull);
      expect(AppointmentStatus.tryParseStrict('done'), isNull);
      expect(AppointmentStatus.tryParseStrict(null), isNull);
      expect(AppointmentStatus.tryParseStrict(false), isNull);
    });
  });

  group('VetAppointmentRecord', () {
    test('isUpcomingOn returns true for scheduled future date', () {
      final appt = makeAppointment(id: 1, scheduledAt: DateTime(2027, 1, 5, 10, 0));
      expect(appt.isUpcomingOn(fixedNow), isTrue);
    });

    test('isUpcomingOn returns true for scheduled same calendar day regardless of hour', () {
      final appt = makeAppointment(id: 1, scheduledAt: DateTime(2026, 12, 26, 6, 0));
      expect(appt.isUpcomingOn(DateTime(2026, 12, 26, 23, 59)), isTrue);
    });

    test('isUpcomingOn returns false for scheduled past date', () {
      final appt = makeAppointment(id: 1, scheduledAt: DateTime(2026, 12, 25, 23, 59));
      expect(appt.isUpcomingOn(fixedNow), isFalse);
    });

    test('isUpcomingOn returns false for completed, cancelled, and missed statuses', () {
      final future = DateTime(2027, 1, 10);
      expect(
        makeAppointment(
          id: 1,
          scheduledAt: future,
          status: AppointmentStatus.completed,
        ).isUpcomingOn(fixedNow),
        isFalse,
      );
      expect(
        makeAppointment(
          id: 2,
          scheduledAt: future,
          status: AppointmentStatus.cancelled,
        ).isUpcomingOn(fixedNow),
        isFalse,
      );
      expect(
        makeAppointment(
          id: 3,
          scheduledAt: future,
          status: AppointmentStatus.missed,
        ).isUpcomingOn(fixedNow),
        isFalse,
      );
    });

    test('effectiveCost prefers actualCost over estimatedCost', () {
      final appt = makeAppointment(
        id: 1,
        scheduledAt: fixedNow,
        estimatedCost: 120.0,
        actualCost: 95.5,
      );
      expect(appt.effectiveCost, 95.5);
    });

    test('effectiveCost allows zero actualCost to override estimatedCost', () {
      final appt = makeAppointment(
        id: 1,
        scheduledAt: fixedNow,
        estimatedCost: 80.0,
        actualCost: 0.0,
      );
      expect(appt.effectiveCost, 0.0);
    });

    test('effectiveCost falls back to estimatedCost and returns null if both unset', () {
      final estOnly = makeAppointment(
        id: 1,
        scheduledAt: fixedNow,
        estimatedCost: 65.0,
      );
      final neither = makeAppointment(id: 2, scheduledAt: fixedNow);
      expect(estOnly.effectiveCost, 65.0);
      expect(neither.effectiveCost, isNull);
    });
  });

  group('VetPlanner.upcomingAppointments', () {
    test('returns empty list for empty input', () {
      expect(VetPlanner.upcomingAppointments(const [], fixedNow), isEmpty);
    });

    test('filters to scheduled today-or-future and sorts chronologically then by id', () {
      final appointments = [
        makeAppointment(id: 5, scheduledAt: DateTime(2027, 1, 10, 9, 0)),
        makeAppointment(id: 4, scheduledAt: DateTime(2026, 12, 26, 14, 0)),
        makeAppointment(id: 2, scheduledAt: DateTime(2026, 12, 26, 9, 0)),
        makeAppointment(id: 1, scheduledAt: DateTime(2026, 12, 26, 9, 0)),
        makeAppointment(id: 3, scheduledAt: DateTime(2026, 12, 20, 10, 0)),
        makeAppointment(
          id: 6,
          scheduledAt: DateTime(2026, 12, 28, 10, 0),
          status: AppointmentStatus.cancelled,
        ),
        makeAppointment(
          id: 7,
          scheduledAt: DateTime(2026, 12, 29, 10, 0),
          status: AppointmentStatus.completed,
        ),
        makeAppointment(
          id: 8,
          scheduledAt: DateTime(2026, 12, 30, 10, 0),
          status: AppointmentStatus.missed,
        ),
      ];

      final upcoming = VetPlanner.upcomingAppointments(appointments, fixedNow);
      expect(upcoming.map((a) => a.id).toList(), [1, 2, 4, 5]);
      // Input list is not mutated.
      expect(appointments.first.id, 5);
    });

    test('returns empty list when only past or non-scheduled items exist', () {
      final appointments = [
        makeAppointment(id: 1, scheduledAt: DateTime(2026, 12, 25)),
        makeAppointment(
          id: 2,
          scheduledAt: DateTime(2027, 1, 2),
          status: AppointmentStatus.cancelled,
        ),
      ];
      expect(VetPlanner.upcomingAppointments(appointments, fixedNow), isEmpty);
    });
  });

  group('VetPlanner.overdueAppointments', () {
    test('returns empty list for empty input', () {
      expect(VetPlanner.overdueAppointments(const [], fixedNow), isEmpty);
    });

    test('includes only scheduled appointments before today sorted oldest first then id', () {
      final appointments = [
        makeAppointment(id: 5, scheduledAt: DateTime(2026, 12, 25, 10, 0)),
        makeAppointment(id: 3, scheduledAt: DateTime(2026, 12, 10, 8, 0)),
        makeAppointment(id: 1, scheduledAt: DateTime(2026, 12, 10, 8, 0)),
        makeAppointment(id: 2, scheduledAt: DateTime(2026, 12, 26, 1, 0)),
        makeAppointment(
          id: 4,
          scheduledAt: DateTime(2026, 12, 1, 9, 0),
          status: AppointmentStatus.missed,
        ),
        makeAppointment(
          id: 6,
          scheduledAt: DateTime(2026, 12, 2, 9, 0),
          status: AppointmentStatus.completed,
        ),
        makeAppointment(
          id: 7,
          scheduledAt: DateTime(2026, 12, 3, 9, 0),
          status: AppointmentStatus.cancelled,
        ),
        makeAppointment(id: 8, scheduledAt: DateTime(2027, 1, 5, 9, 0)),
      ];

      final overdue = VetPlanner.overdueAppointments(appointments, fixedNow);
      expect(overdue.map((a) => a.id).toList(), [1, 3, 5]);
      expect(appointments.first.id, 5);
    });

    test('excludes appointments scheduled earlier on the same day', () {
      final morning = makeAppointment(
        id: 1,
        scheduledAt: DateTime(2026, 12, 26, 6, 30),
      );
      expect(
        VetPlanner.overdueAppointments([morning], DateTime(2026, 12, 26, 22, 0)),
        isEmpty,
      );
    });
  });

  group('VetPlanner.nextAppointment', () {
    test('returns null when list is empty', () {
      expect(VetPlanner.nextAppointment(const [], fixedNow), isNull);
    });

    test('returns null when no upcoming scheduled appointments exist', () {
      final appointments = [
        makeAppointment(id: 1, scheduledAt: DateTime(2026, 12, 20)),
        makeAppointment(
          id: 2,
          scheduledAt: DateTime(2026, 12, 30),
          status: AppointmentStatus.completed,
        ),
      ];
      expect(VetPlanner.nextAppointment(appointments, fixedNow), isNull);
    });

    test('returns soonest upcoming appointment including later or earlier today', () {
      final appointments = [
        makeAppointment(id: 1, scheduledAt: DateTime(2027, 1, 15, 9, 0)),
        makeAppointment(id: 2, scheduledAt: DateTime(2026, 12, 26, 16, 0)),
        makeAppointment(id: 3, scheduledAt: DateTime(2026, 12, 26, 8, 30)),
        makeAppointment(id: 4, scheduledAt: DateTime(2026, 12, 24, 10, 0)),
      ];
      expect(VetPlanner.nextAppointment(appointments, fixedNow)?.id, 3);
    });
  });

  group('VetPlanner.suggestedNextCheckup', () {
    test('adds 365 days for checkup, vaccination, and dental', () {
      final last = DateTime(2026, 12, 26, 14, 15);
      final expected = DateTime(2027, 12, 26);
      expect(
        VetPlanner.suggestedNextCheckup(
          lastVisit: last,
          visitType: VetVisitType.checkup,
        ),
        expected,
      );
      expect(
        VetPlanner.suggestedNextCheckup(
          lastVisit: last,
          visitType: VetVisitType.vaccination,
        ),
        expected,
      );
      expect(
        VetPlanner.suggestedNextCheckup(
          lastVisit: last,
          visitType: VetVisitType.dental,
        ),
        expected,
      );
    });

    test('adds 30 days for followUp and 180 days for labWork', () {
      final last = DateTime(2026, 12, 26);
      expect(
        VetPlanner.suggestedNextCheckup(
          lastVisit: last,
          visitType: VetVisitType.followUp,
        ),
        DateTime(2027, 1, 25),
      );
      expect(
        VetPlanner.suggestedNextCheckup(
          lastVisit: last,
          visitType: VetVisitType.labWork,
        ),
        DateTime(2027, 6, 24),
      );
    });

    test('returns null for non-recurring visit types', () {
      final last = DateTime(2026, 12, 26);
      expect(
        VetPlanner.suggestedNextCheckup(
          lastVisit: last,
          visitType: VetVisitType.surgery,
        ),
        isNull,
      );
      expect(
        VetPlanner.suggestedNextCheckup(
          lastVisit: last,
          visitType: VetVisitType.emergency,
        ),
        isNull,
      );
      expect(
        VetPlanner.suggestedNextCheckup(
          lastVisit: last,
          visitType: VetVisitType.other,
        ),
        isNull,
      );
    });

    test('handles leap year 2028 calendar arithmetic accurately', () {
      expect(
        VetPlanner.suggestedNextCheckup(
          lastVisit: DateTime(2028, 2, 15),
          visitType: VetVisitType.followUp,
        ),
        DateTime(2028, 3, 16),
      );
      expect(
        VetPlanner.suggestedNextCheckup(
          lastVisit: DateTime(2027, 6, 1),
          visitType: VetVisitType.checkup,
        ),
        DateTime(2028, 5, 31),
      );
    });
  });

  group('VetPlanner.daysUntil', () {
    test('returns positive, zero, and negative calendar day deltas', () {
      final future = makeAppointment(id: 1, scheduledAt: DateTime(2027, 1, 2, 8, 0));
      final today = makeAppointment(id: 2, scheduledAt: DateTime(2026, 12, 26, 1, 0));
      final past = makeAppointment(id: 3, scheduledAt: DateTime(2026, 12, 21, 23, 0));

      expect(VetPlanner.daysUntil(future, fixedNow), 7);
      expect(VetPlanner.daysUntil(today, fixedNow), 0);
      expect(VetPlanner.daysUntil(past, fixedNow), -5);
    });

    test('handles leap day distance across February 2028', () {
      final march = makeAppointment(id: 1, scheduledAt: DateTime(2028, 3, 1));
      expect(VetPlanner.daysUntil(march, DateTime(2028, 2, 28)), 2);
    });
  });

  group('VetPlanner.preparationChecklist', () {
    test('returns non-empty list of practical items for every visit type', () {
      for (final type in VetVisitType.values) {
        final items = VetPlanner.preparationChecklist(type);
        expect(items, isNotEmpty);
        for (final item in items) {
          expect(item.trim(), isNotEmpty);
        }
      }
    });

    test('returns distinct checklist content for each visit type', () {
      final fingerprints = {
        for (final type in VetVisitType.values)
          VetPlanner.preparationChecklist(type).join('|'),
      };
      expect(fingerprints.length, VetVisitType.values.length);
    });

    test('avoids medical dosage advice wording in checklists', () {
      final disallowed = ['mg/kg', 'dosage', 'administer', 'diagnos', 'prescribe a'];
      for (final type in VetVisitType.values) {
        final combined = VetPlanner.preparationChecklist(type).join(' ').toLowerCase();
        for (final phrase in disallowed) {
          expect(combined.contains(phrase), isFalse);
        }
      }
    });
  });

  group('VetPlanner.needsFollowUp', () {
    test('returns true for completed followUp appointment', () {
      final appt = makeAppointment(
        id: 1,
        visitType: VetVisitType.followUp,
        scheduledAt: DateTime(2026, 12, 10),
        status: AppointmentStatus.completed,
      );
      expect(VetPlanner.needsFollowUp(appointment: appt, now: fixedNow), isTrue);
    });

    test('returns false for non-completed followUp statuses', () {
      for (final status in [
        AppointmentStatus.scheduled,
        AppointmentStatus.cancelled,
        AppointmentStatus.missed,
      ]) {
        final appt = makeAppointment(
          id: 1,
          visitType: VetVisitType.followUp,
          scheduledAt: DateTime(2026, 12, 10),
          status: status,
        );
        expect(
          VetPlanner.needsFollowUp(appointment: appt, now: fixedNow),
          isFalse,
        );
      }
    });

    test('returns false for completed appointments that are not followUp type', () {
      for (final type in VetVisitType.values) {
        if (type == VetVisitType.followUp) continue;
        final appt = makeAppointment(
          id: 1,
          visitType: type,
          scheduledAt: DateTime(2026, 12, 10),
          status: AppointmentStatus.completed,
        );
        expect(
          VetPlanner.needsFollowUp(appointment: appt, now: fixedNow),
          isFalse,
        );
      }
    });
  });
}
