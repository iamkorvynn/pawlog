import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/bulk_care.dart';
import 'package:pawlog/domain/logic/household_validators.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/due_status.dart';
import 'package:pawlog/domain/models/household.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/species.dart';

void main() {
  final createdAt = DateTime(2026, 2, 1, 9, 0);
  final dueToday = DateTime(2026, 12, 26);
  final overdue = DateTime(2026, 12, 24);
  final upcoming = DateTime(2026, 12, 30);

  PetRecord makePet({
    required int id,
    required String name,
    PetSpecies species = PetSpecies.dog,
    bool isArchived = false,
  }) {
    return PetRecord(
      id: id,
      name: name,
      species: species,
      isArchived: isArchived,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }

  ScheduledTask makeTask({
    required int id,
    required PetRecord pet,
    required CareType careType,
    required DueStatus status,
    DateTime? dueDate,
    bool isEnabled = true,
  }) {
    final effective = dueDate ?? dueToday;
    final schedule = CareScheduleRecord(
      id: id,
      petId: pet.id,
      careType: careType,
      intervalDays: 1,
      startDate: createdAt,
      nextDueAt: effective,
      isEnabled: isEnabled,
    );
    return ScheduledTask(
      pet: pet,
      schedule: schedule,
      status: status,
      daysDelta: status == DueStatus.overdue
          ? -2
          : (status == DueStatus.dueToday ? 0 : 4),
      effectiveDueDate: effective,
      isSnoozed: false,
    );
  }

  group('BulkAction', () {
    test('exposes expected storage keys and labels', () {
      expect(BulkAction.complete.storageKey, 'complete');
      expect(BulkAction.snooze.storageKey, 'snooze');
      expect(BulkAction.skip.storageKey, 'skip');
      expect(BulkAction.complete.label, 'Complete');
      expect(BulkAction.snooze.label, 'Snooze');
      expect(BulkAction.skip.label, 'Skip');
    });

    test('tryParseStrict accepts exact storage keys only', () {
      expect(BulkAction.tryParseStrict('complete'), BulkAction.complete);
      expect(BulkAction.tryParseStrict('snooze'), BulkAction.snooze);
      expect(BulkAction.tryParseStrict('skip'), BulkAction.skip);
      expect(BulkAction.tryParseStrict('COMPLETE'), isNull);
      expect(BulkAction.tryParseStrict(' skip '), isNull);
      expect(BulkAction.tryParseStrict('delete'), isNull);
      expect(BulkAction.tryParseStrict(null), isNull);
      expect(BulkAction.tryParseStrict(42), isNull);
    });
  });

  group('BulkCareResult', () {
    test('handles empty result', () {
      const result = BulkCareResult(
        action: BulkAction.complete,
        succeededScheduleIds: [],
        failedScheduleIds: [],
      );
      expect(result.total, 0);
      expect(result.allSucceeded, isTrue);
      expect(result.summary, 'No tasks processed.');
    });

    test('formats singular and plural full-success summaries', () {
      const one = BulkCareResult(
        action: BulkAction.complete,
        succeededScheduleIds: [1],
        failedScheduleIds: [],
      );
      const many = BulkCareResult(
        action: BulkAction.snooze,
        succeededScheduleIds: [1, 2, 3],
        failedScheduleIds: [],
      );
      const skipped = BulkCareResult(
        action: BulkAction.skip,
        succeededScheduleIds: [4, 5],
        failedScheduleIds: [],
      );
      expect(one.total, 1);
      expect(one.allSucceeded, isTrue);
      expect(one.summary, 'Completed 1 task.');
      expect(many.summary, 'Snoozed 3 tasks.');
      expect(skipped.summary, 'Skipped 2 tasks.');
    });

    test('formats partial failure summary', () {
      const result = BulkCareResult(
        action: BulkAction.snooze,
        succeededScheduleIds: [1, 2],
        failedScheduleIds: [3],
      );
      expect(result.total, 3);
      expect(result.allSucceeded, isFalse);
      expect(result.summary, 'Snoozed 2 of 3 tasks (1 failed).');
    });

    test('formats total failure summary for each action', () {
      const completeFail = BulkCareResult(
        action: BulkAction.complete,
        succeededScheduleIds: [],
        failedScheduleIds: [1],
      );
      const skipFail = BulkCareResult(
        action: BulkAction.skip,
        succeededScheduleIds: [],
        failedScheduleIds: [1, 2],
      );
      expect(completeFail.total, 1);
      expect(completeFail.allSucceeded, isFalse);
      expect(completeFail.summary, 'Failed to complete 1 task.');
      expect(skipFail.summary, 'Failed to skip 2 tasks.');
    });
  });

  group('BulkCare.selectableTasks', () {
    final dog = makePet(id: 1, name: 'Milo');
    final cat = makePet(id: 2, name: 'Luna', species: PetSpecies.cat);
    final archived = makePet(id: 3, name: 'Old', isArchived: true);

    final tasks = [
      makeTask(
        id: 1,
        pet: dog,
        careType: CareType.feeding,
        status: DueStatus.overdue,
        dueDate: overdue,
      ),
      makeTask(
        id: 2,
        pet: dog,
        careType: CareType.walk,
        status: DueStatus.dueToday,
        dueDate: dueToday,
      ),
      makeTask(
        id: 3,
        pet: cat,
        careType: CareType.feeding,
        status: DueStatus.upcoming,
        dueDate: upcoming,
      ),
      makeTask(
        id: 4,
        pet: cat,
        careType: CareType.medication,
        status: DueStatus.overdue,
        dueDate: overdue,
      ),
      makeTask(
        id: 5,
        pet: archived,
        careType: CareType.feeding,
        status: DueStatus.overdue,
        dueDate: overdue,
      ),
      makeTask(
        id: 6,
        pet: dog,
        careType: CareType.grooming,
        status: DueStatus.overdue,
        isEnabled: false,
      ),
      makeTask(
        id: 7,
        pet: dog,
        careType: CareType.vet,
        status: DueStatus.none,
      ),
    ];

    test('excludes archived pets, disabled schedules, and none status', () {
      final result = BulkCare.selectableTasks(tasks);
      expect(result.map((t) => t.schedule.id).toList(), [1, 2, 3, 4]);
    });

    test('filters by careType', () {
      final result = BulkCare.selectableTasks(
        tasks,
        careType: CareType.feeding,
      );
      expect(result.map((t) => t.schedule.id).toList(), [1, 3]);
    });

    test('filters by onlyOverdue', () {
      final result = BulkCare.selectableTasks(tasks, onlyOverdue: true);
      expect(result.map((t) => t.schedule.id).toList(), [1, 4]);
    });

    test('filters by petIds set', () {
      final result = BulkCare.selectableTasks(tasks, petIds: const {2});
      expect(result.map((t) => t.schedule.id).toList(), [3, 4]);
    });

    test('returns empty list when petIds is empty set', () {
      final result = BulkCare.selectableTasks(tasks, petIds: const {});
      expect(result, isEmpty);
    });

    test('combines careType, onlyOverdue, and petIds filters', () {
      final result = BulkCare.selectableTasks(
        tasks,
        careType: CareType.feeding,
        onlyOverdue: true,
        petIds: const {1, 2},
      );
      expect(result.map((t) => t.schedule.id).toList(), [1]);
    });

    test('returns empty list for empty input', () {
      expect(BulkCare.selectableTasks(const []), isEmpty);
    });
  });

  group('BulkCare grouping', () {
    final dog = makePet(id: 1, name: 'Milo');
    final cat = makePet(id: 2, name: 'Luna', species: PetSpecies.cat);
    final t1 = makeTask(
      id: 1,
      pet: dog,
      careType: CareType.feeding,
      status: DueStatus.overdue,
    );
    final t2 = makeTask(
      id: 2,
      pet: cat,
      careType: CareType.feeding,
      status: DueStatus.dueToday,
    );
    final t3 = makeTask(
      id: 3,
      pet: dog,
      careType: CareType.walk,
      status: DueStatus.upcoming,
    );

    test('groupByPet returns empty map for empty list', () {
      expect(BulkCare.groupByPet(const []), isEmpty);
    });

    test('groupByPet groups tasks by pet id preserving order', () {
      final grouped = BulkCare.groupByPet([t1, t2, t3]);
      expect(grouped.keys.toList(), [1, 2]);
      expect(grouped[1]!.map((t) => t.schedule.id).toList(), [1, 3]);
      expect(grouped[2]!.map((t) => t.schedule.id).toList(), [2]);
    });

    test('groupByCareType returns empty map for empty list', () {
      expect(BulkCare.groupByCareType(const []), isEmpty);
    });

    test('groupByCareType groups tasks by care type preserving order', () {
      final grouped = BulkCare.groupByCareType([t1, t2, t3]);
      expect(grouped.keys.toList(), [CareType.feeding, CareType.walk]);
      expect(
        grouped[CareType.feeding]!.map((t) => t.schedule.id).toList(),
        [1, 2],
      );
      expect(grouped[CareType.walk]!.map((t) => t.schedule.id).toList(), [3]);
    });
  });

  group('BulkCare.validateBulkSelection', () {
    final dog = makePet(id: 1, name: 'Milo');

    List<ScheduledTask> generateTasks(int count) {
      return List.generate(
        count,
        (i) => makeTask(
          id: i + 1,
          pet: dog,
          careType: CareType.feeding,
          status: DueStatus.dueToday,
        ),
      );
    }

    test('rejects empty selection', () {
      expect(BulkCare.validateBulkSelection(const []), isNotNull);
    });

    test('accepts 1 and 100 selected tasks', () {
      expect(BulkCare.validateBulkSelection(generateTasks(1)), isNull);
      expect(BulkCare.validateBulkSelection(generateTasks(100)), isNull);
    });

    test('rejects selections above 100 tasks', () {
      final error = BulkCare.validateBulkSelection(generateTasks(101));
      expect(error, isNotNull);
      expect(error, contains('100'));
    });
  });

  group('BulkCare.describeBulkAction', () {
    test('handles zero or negative counts', () {
      expect(
        BulkCare.describeBulkAction(BulkAction.complete, 0),
        'No tasks selected.',
      );
      expect(
        BulkCare.describeBulkAction(BulkAction.snooze, -2),
        'No tasks selected.',
      );
    });

    test('formats singular confirmation copy for each action', () {
      expect(
        BulkCare.describeBulkAction(BulkAction.complete, 1),
        'Mark 1 task as completed?',
      );
      expect(
        BulkCare.describeBulkAction(BulkAction.snooze, 1),
        'Snooze 1 task?',
      );
      expect(
        BulkCare.describeBulkAction(BulkAction.skip, 1),
        'Skip 1 task?',
      );
    });

    test('formats plural confirmation copy for each action', () {
      expect(
        BulkCare.describeBulkAction(BulkAction.complete, 4),
        'Mark 4 tasks as completed?',
      );
      expect(
        BulkCare.describeBulkAction(BulkAction.snooze, 2),
        'Snooze 2 tasks?',
      );
      expect(
        BulkCare.describeBulkAction(BulkAction.skip, 10),
        'Skip 10 tasks?',
      );
    });
  });

  group('HouseholdValidators.validateBulkSnoozeDays', () {
    test('rejects null', () {
      expect(HouseholdValidators.validateBulkSnoozeDays(null), isNotNull);
    });

    test('rejects values outside 1..30', () {
      expect(HouseholdValidators.validateBulkSnoozeDays(0), isNotNull);
      expect(HouseholdValidators.validateBulkSnoozeDays(-5), isNotNull);
      expect(HouseholdValidators.validateBulkSnoozeDays(31), isNotNull);
    });

    test('accepts inclusive bounds 1..30', () {
      expect(HouseholdValidators.validateBulkSnoozeDays(1), isNull);
      expect(HouseholdValidators.validateBulkSnoozeDays(7), isNull);
      expect(HouseholdValidators.validateBulkSnoozeDays(30), isNull);
    });
  });

  group('HouseholdValidators.validateHouseholdName', () {
    test('treats null, empty, and whitespace-only names as valid (optional)', () {
      expect(HouseholdValidators.validateHouseholdName(null), isNull);
      expect(HouseholdValidators.validateHouseholdName(''), isNull);
      expect(HouseholdValidators.validateHouseholdName('   '), isNull);
    });

    test('accepts trimmed names up to 60 characters', () {
      expect(HouseholdValidators.validateHouseholdName('Smith Home'), isNull);
      expect(HouseholdValidators.validateHouseholdName('A' * 60), isNull);
      expect(
        HouseholdValidators.validateHouseholdName('  ${'A' * 60}  '),
        isNull,
      );
    });

    test('rejects names longer than 60 characters after trimming', () {
      final error = HouseholdValidators.validateHouseholdName('A' * 61);
      expect(error, isNotNull);
      expect(error, contains('60'));
    });
  });
}
