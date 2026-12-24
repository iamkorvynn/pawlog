import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/schedule_calculator.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/due_status.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/species.dart';

PetRecord _pet(int id, String name, {bool archived = false}) => PetRecord(
      id: id,
      name: name,
      species: PetSpecies.dog,
      isArchived: archived,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );

CareScheduleRecord _sched(
  int id,
  int petId,
  CareType type,
  DateTime nextDue, {
  int interval = 7,
  DateTime? snoozedUntil,
  bool enabled = true,
  String? label,
}) =>
    CareScheduleRecord(
      id: id,
      petId: petId,
      careType: type,
      label: label,
      intervalDays: interval,
      startDate: DateTime(2026, 1, 1),
      nextDueAt: nextDue,
      snoozedUntil: snoozedUntil,
      isEnabled: enabled,
    );

void main() {
  final today = DateTime(2026, 12, 25);

  group('ScheduleCalculator status & date math', () {
    test('statusForDate classifies null, overdue, dueToday, and upcoming', () {
      expect(ScheduleCalculator.statusForDate(null, now: today), DueStatus.none);
      expect(
        ScheduleCalculator.statusForDate(DateTime(2026, 12, 24), now: today),
        DueStatus.overdue,
      );
      expect(
        ScheduleCalculator.statusForDate(DateTime(2026, 12, 25, 23), now: today),
        DueStatus.dueToday,
      );
      expect(
        ScheduleCalculator.statusForDate(DateTime(2026, 12, 26), now: today),
        DueStatus.upcoming,
      );
    });

    test('statusForSchedule respects snooze date and disabled flag', () {
      final overdue = _sched(1, 1, CareType.walk, DateTime(2026, 12, 22));
      expect(ScheduleCalculator.statusForSchedule(overdue, now: today), DueStatus.overdue);

      final snoozed = _sched(
        2,
        1,
        CareType.walk,
        DateTime(2026, 12, 22),
        snoozedUntil: DateTime(2026, 12, 28),
      );
      expect(ScheduleCalculator.statusForSchedule(snoozed, now: today), DueStatus.upcoming);

      final disabled = _sched(
        3,
        1,
        CareType.walk,
        DateTime(2026, 12, 22),
        enabled: false,
      );
      expect(ScheduleCalculator.statusForSchedule(disabled, now: today), DueStatus.none);
    });

    test('nextDueAfterComplete clamps interval to at least 1 day', () {
      expect(
        ScheduleCalculator.nextDueAfterComplete(completedAt: today, intervalDays: 3),
        DateTime(2026, 12, 28),
      );
      expect(
        ScheduleCalculator.nextDueAfterComplete(completedAt: today, intervalDays: 0),
        DateTime(2026, 12, 26),
      );
    });

    test('nextDueAfterSkip anchors on later of today or current due date', () {
      // Overdue task anchors on today
      expect(
        ScheduleCalculator.nextDueAfterSkip(
          currentDueAt: DateTime(2026, 12, 10),
          intervalDays: 5,
          now: today,
        ),
        DateTime(2026, 12, 30),
      );
      // Future task anchors on current due date
      expect(
        ScheduleCalculator.nextDueAfterSkip(
          currentDueAt: DateTime(2026, 12, 28),
          intervalDays: 5,
          now: today,
        ),
        DateTime(2027, 1, 2),
      );
    });

    test('snoozeUntil anchors on later of today or current due date', () {
      expect(
        ScheduleCalculator.snoozeUntil(
          currentDueAt: DateTime(2026, 12, 20),
          days: 2,
          now: today,
        ),
        DateTime(2026, 12, 27),
      );
      expect(
        ScheduleCalculator.snoozeUntil(
          currentDueAt: DateTime(2026, 12, 30),
          days: 2,
          now: today,
        ),
        DateTime(2027, 1, 1),
      );
    });
  });

  group('allActiveTasks & grouping', () {
    test('excludes archived pets and disabled schedules, orders by urgency', () {
      final pets = [
        _pet(1, 'Bravo'),
        _pet(2, 'Alpha'),
        _pet(3, 'Archived', archived: true),
      ];
      final schedules = [
        _sched(1, 1, CareType.grooming, DateTime(2026, 12, 30)),
        _sched(2, 2, CareType.feeding, DateTime(2026, 12, 25)),
        _sched(3, 1, CareType.medication, DateTime(2026, 12, 23)),
        _sched(4, 3, CareType.walk, DateTime(2026, 12, 20)),
        _sched(5, 2, CareType.vet, DateTime(2026, 12, 21), enabled: false),
      ];

      final tasks = ScheduleCalculator.allActiveTasks(pets, schedules, now: today);
      expect(tasks.length, 3);
      expect(tasks.map((t) => t.status).toList(), [
        DueStatus.overdue,
        DueStatus.dueToday,
        DueStatus.upcoming,
      ]);

      final grouped = ScheduleCalculator.groupByStatus(tasks);
      expect(grouped[DueStatus.overdue]!.length, 1);
      expect(grouped[DueStatus.dueToday]!.length, 1);
      expect(grouped[DueStatus.upcoming]!.length, 1);
    });
  });

  group('computeStreak & summarizePet', () {
    test('streak ignores skipped logs and tolerates nothing logged yet today', () {
      final logs = [
        CareLogRecord(id: 1, petId: 1, careType: CareType.walk, performedAt: DateTime(2026, 12, 24)),
        CareLogRecord(id: 2, petId: 1, careType: CareType.feeding, performedAt: DateTime(2026, 12, 23)),
        CareLogRecord(id: 3, petId: 1, careType: CareType.feeding, performedAt: DateTime(2026, 12, 22), wasSkipped: true),
        CareLogRecord(id: 4, petId: 1, careType: CareType.feeding, performedAt: DateTime(2026, 12, 21)),
      ];
      expect(ScheduleCalculator.computeStreak(logs, now: today), 2);
    });

    test('streak counts multiple same-day logs as one day', () {
      final logs = [
        CareLogRecord(id: 1, petId: 1, careType: CareType.feeding, performedAt: DateTime(2026, 12, 25, 8)),
        CareLogRecord(id: 2, petId: 1, careType: CareType.walk, performedAt: DateTime(2026, 12, 25, 18)),
        CareLogRecord(id: 3, petId: 1, careType: CareType.feeding, performedAt: DateTime(2026, 12, 24, 8)),
      ];
      expect(ScheduleCalculator.computeStreak(logs, now: today), 2);
    });

    test('summarizePet computes care ring ratio and counts accurately', () {
      final pet = _pet(1, 'Alpha');
      final schedules = [
        _sched(1, 1, CareType.feeding, DateTime(2026, 12, 27)),
        _sched(2, 1, CareType.walk, DateTime(2026, 12, 28)),
        _sched(3, 1, CareType.medication, DateTime(2026, 12, 24)),
        _sched(4, 1, CareType.grooming, DateTime(2026, 12, 25)),
      ];
      final summary = ScheduleCalculator.summarizePet(pet, schedules, const [], now: today);
      expect(summary.overdueCount, 1);
      expect(summary.dueTodayCount, 1);
      expect(summary.upcomingCount, 2);
      expect(summary.overallStatus, DueStatus.overdue);
      expect(summary.careCompletionRatio, closeTo(0.5, 1e-6));
    });
  });
}
