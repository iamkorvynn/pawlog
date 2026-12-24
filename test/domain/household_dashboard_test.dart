import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/household_dashboard.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/due_status.dart';
import 'package:pawlog/domain/models/household.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/species.dart';

void main() {
  final fixedNow = DateTime(2026, 12, 26, 10, 0);
  final createdAt = DateTime(2026, 1, 15, 9, 0);

  PetRecord makePet({
    required int id,
    required String name,
    required PetSpecies species,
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
    required DateTime dueDate,
    required DueStatus status,
    CareType careType = CareType.feeding,
    bool isEnabled = true,
    bool isSnoozed = false,
  }) {
    final day = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final nowDay = DateTime(fixedNow.year, fixedNow.month, fixedNow.day);
    final delta = DateTime.utc(day.year, day.month, day.day)
        .difference(DateTime.utc(nowDay.year, nowDay.month, nowDay.day))
        .inDays;
    final schedule = CareScheduleRecord(
      id: id,
      petId: pet.id,
      careType: careType,
      intervalDays: 1,
      startDate: createdAt,
      nextDueAt: day,
      isEnabled: isEnabled,
    );
    return ScheduledTask(
      pet: pet,
      schedule: schedule,
      status: status,
      daysDelta: delta,
      effectiveDueDate: day,
      isSnoozed: isSnoozed,
    );
  }

  PetWithSummary makeSummary({
    required PetRecord pet,
    int overdueCount = 0,
    int dueTodayCount = 0,
    int upcomingCount = 0,
    int streakDays = 0,
    List<ScheduledTask> tasks = const [],
  }) {
    final total = overdueCount + dueTodayCount + upcomingCount;
    final DueStatus overall;
    if (overdueCount > 0) {
      overall = DueStatus.overdue;
    } else if (dueTodayCount > 0) {
      overall = DueStatus.dueToday;
    } else if (upcomingCount > 0) {
      overall = DueStatus.upcoming;
    } else {
      overall = DueStatus.none;
    }
    return PetWithSummary(
      pet: pet,
      schedules: [for (final t in tasks) t.schedule],
      tasks: tasks,
      overallStatus: overall,
      nextDueTask: tasks.isEmpty ? null : tasks.first,
      overdueCount: overdueCount,
      dueTodayCount: dueTodayCount,
      upcomingCount: upcomingCount,
      careCompletionRatio: total == 0 ? 0.0 : upcomingCount / total,
      streakDays: streakDays,
    );
  }

  group('HouseholdSummary getters', () {
    test('isEmpty is true only when totalPets is zero', () {
      const empty = HouseholdSummary(
        totalPets: 0,
        activePets: 0,
        archivedPets: 0,
        speciesCounts: {},
        overdueTasks: 0,
        dueTodayTasks: 0,
        upcomingTasks: 0,
        petsNeedingAttention: 0,
        careCompletionRatio: 0.0,
      );
      const archivedOnly = HouseholdSummary(
        totalPets: 1,
        activePets: 0,
        archivedPets: 1,
        speciesCounts: {},
        overdueTasks: 0,
        dueTodayTasks: 0,
        upcomingTasks: 0,
        petsNeedingAttention: 0,
        careCompletionRatio: 0.0,
      );
      expect(empty.isEmpty, isTrue);
      expect(archivedOnly.isEmpty, isFalse);
    });

    test('attentionRatio returns 0.0 when no active pets exist', () {
      const summary = HouseholdSummary(
        totalPets: 2,
        activePets: 0,
        archivedPets: 2,
        speciesCounts: {},
        overdueTasks: 0,
        dueTodayTasks: 0,
        upcomingTasks: 0,
        petsNeedingAttention: 1,
        careCompletionRatio: 0.0,
      );
      expect(summary.attentionRatio, 0.0);
    });

    test('attentionRatio computes petsNeedingAttention / activePets', () {
      const summary = HouseholdSummary(
        totalPets: 5,
        activePets: 4,
        archivedPets: 1,
        speciesCounts: {PetSpecies.dog: 2, PetSpecies.cat: 2},
        overdueTasks: 3,
        dueTodayTasks: 1,
        upcomingTasks: 2,
        petsNeedingAttention: 1,
        careCompletionRatio: 0.33,
      );
      expect(summary.attentionRatio, closeTo(0.25, 1e-9));
    });

    test('attentionRatio clamps above 1.0 safely', () {
      const summary = HouseholdSummary(
        totalPets: 2,
        activePets: 2,
        archivedPets: 0,
        speciesCounts: {PetSpecies.dog: 2},
        overdueTasks: 4,
        dueTodayTasks: 0,
        upcomingTasks: 0,
        petsNeedingAttention: 3,
        careCompletionRatio: 0.0,
      );
      expect(summary.attentionRatio, 1.0);
    });
  });

  group('HouseholdDashboard.summarize', () {
    test('returns empty summary for empty household', () {
      final result = HouseholdDashboard.summarize(
        pets: const [],
        summaries: const [],
        tasks: const [],
      );
      expect(result.isEmpty, isTrue);
      expect(result.totalPets, 0);
      expect(result.activePets, 0);
      expect(result.archivedPets, 0);
      expect(result.speciesCounts, isEmpty);
      expect(result.overdueTasks, 0);
      expect(result.dueTodayTasks, 0);
      expect(result.upcomingTasks, 0);
      expect(result.petsNeedingAttention, 0);
      expect(result.careCompletionRatio, 0.0);
      expect(result.attentionRatio, 0.0);
    });

    test('counts active vs archived pets correctly', () {
      final dog = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final cat = makePet(id: 2, name: 'Luna', species: PetSpecies.cat);
      final oldBird = makePet(
        id: 3,
        name: 'Pip',
        species: PetSpecies.bird,
        isArchived: true,
      );
      final result = HouseholdDashboard.summarize(
        pets: [dog, cat, oldBird],
        summaries: const [],
        tasks: const [],
      );
      expect(result.isEmpty, isFalse);
      expect(result.totalPets, 3);
      expect(result.activePets, 2);
      expect(result.archivedPets, 1);
      expect(result.speciesCounts, {PetSpecies.dog: 1, PetSpecies.cat: 1});
    });

    test('counts task statuses and computes careCompletionRatio', () {
      final dog = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final tasks = [
        makeTask(
          id: 1,
          pet: dog,
          dueDate: DateTime(2026, 12, 24),
          status: DueStatus.overdue,
        ),
        makeTask(
          id: 2,
          pet: dog,
          dueDate: DateTime(2026, 12, 26),
          status: DueStatus.dueToday,
        ),
        makeTask(
          id: 3,
          pet: dog,
          dueDate: DateTime(2026, 12, 28),
          status: DueStatus.upcoming,
        ),
        makeTask(
          id: 4,
          pet: dog,
          dueDate: DateTime(2026, 12, 30),
          status: DueStatus.upcoming,
        ),
      ];
      final result = HouseholdDashboard.summarize(
        pets: [dog],
        summaries: [makeSummary(pet: dog, overdueCount: 1, dueTodayCount: 1, upcomingCount: 2)],
        tasks: tasks,
      );
      expect(result.overdueTasks, 1);
      expect(result.dueTodayTasks, 1);
      expect(result.upcomingTasks, 2);
      expect(result.careCompletionRatio, closeTo(0.5, 1e-9));
      expect(result.petsNeedingAttention, 1);
      expect(result.attentionRatio, 1.0);
    });

    test('excludes archived pet tasks, disabled schedules, and none status', () {
      final active = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final archived = makePet(
        id: 2,
        name: 'Rex',
        species: PetSpecies.dog,
        isArchived: true,
      );
      final tasks = [
        makeTask(
          id: 1,
          pet: active,
          dueDate: DateTime(2026, 12, 29),
          status: DueStatus.upcoming,
        ),
        makeTask(
          id: 2,
          pet: archived,
          dueDate: DateTime(2026, 12, 20),
          status: DueStatus.overdue,
        ),
        makeTask(
          id: 3,
          pet: active,
          dueDate: DateTime(2026, 12, 20),
          status: DueStatus.overdue,
          isEnabled: false,
        ),
        makeTask(
          id: 4,
          pet: active,
          dueDate: DateTime(2026, 12, 26),
          status: DueStatus.none,
        ),
      ];
      final result = HouseholdDashboard.summarize(
        pets: [active, archived],
        summaries: [
          makeSummary(pet: active, upcomingCount: 1),
          makeSummary(pet: archived, overdueCount: 3),
        ],
        tasks: tasks,
      );
      expect(result.overdueTasks, 0);
      expect(result.dueTodayTasks, 0);
      expect(result.upcomingTasks, 1);
      expect(result.careCompletionRatio, 1.0);
      expect(result.petsNeedingAttention, 0);
    });

    test('returns 0.0 careCompletionRatio when all tasks are overdue or due today', () {
      final cat = makePet(id: 1, name: 'Luna', species: PetSpecies.cat);
      final tasks = [
        makeTask(
          id: 1,
          pet: cat,
          dueDate: DateTime(2026, 12, 24),
          status: DueStatus.overdue,
        ),
        makeTask(
          id: 2,
          pet: cat,
          dueDate: DateTime(2026, 12, 26),
          status: DueStatus.dueToday,
        ),
      ];
      final result = HouseholdDashboard.summarize(
        pets: [cat],
        summaries: [makeSummary(pet: cat, overdueCount: 1, dueTodayCount: 1)],
        tasks: tasks,
      );
      expect(result.careCompletionRatio, 0.0);
    });

    test('handles archived-only household with zero active pets', () {
      final archived = makePet(
        id: 1,
        name: 'Old',
        species: PetSpecies.fish,
        isArchived: true,
      );
      final result = HouseholdDashboard.summarize(
        pets: [archived],
        summaries: [makeSummary(pet: archived, overdueCount: 2)],
        tasks: const [],
      );
      expect(result.isEmpty, isFalse);
      expect(result.totalPets, 1);
      expect(result.activePets, 0);
      expect(result.archivedPets, 1);
      expect(result.petsNeedingAttention, 0);
      expect(result.attentionRatio, 0.0);
      expect(result.speciesCounts, isEmpty);
    });

    test('returns unmodifiable speciesCounts map', () {
      final dog = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final result = HouseholdDashboard.summarize(
        pets: [dog],
        summaries: const [],
        tasks: const [],
      );
      expect(
        () => result.speciesCounts[PetSpecies.cat] = 1,
        throwsUnsupportedError,
      );
    });
  });

  group('HouseholdDashboard.petsNeedingAttention', () {
    test('returns empty list for empty summaries', () {
      expect(HouseholdDashboard.petsNeedingAttention(const []), isEmpty);
    });

    test('excludes pets without overdue tasks', () {
      final a = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final b = makePet(id: 2, name: 'Luna', species: PetSpecies.cat);
      final result = HouseholdDashboard.petsNeedingAttention([
        makeSummary(pet: a, dueTodayCount: 2, upcomingCount: 1),
        makeSummary(pet: b, upcomingCount: 3),
      ]);
      expect(result, isEmpty);
    });

    test('excludes archived pets even when they have overdue tasks', () {
      final active = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final archived = makePet(
        id: 2,
        name: 'Ghost',
        species: PetSpecies.cat,
        isArchived: true,
      );
      final result = HouseholdDashboard.petsNeedingAttention([
        makeSummary(pet: active, overdueCount: 1),
        makeSummary(pet: archived, overdueCount: 5),
      ]);
      expect(result.map((s) => s.pet.id).toList(), [1]);
    });

    test('sorts by overdue count descending', () {
      final p1 = makePet(id: 1, name: 'Alpha', species: PetSpecies.dog);
      final p2 = makePet(id: 2, name: 'Beta', species: PetSpecies.cat);
      final p3 = makePet(id: 3, name: 'Gamma', species: PetSpecies.bird);
      final result = HouseholdDashboard.petsNeedingAttention([
        makeSummary(pet: p1, overdueCount: 1),
        makeSummary(pet: p2, overdueCount: 4),
        makeSummary(pet: p3, overdueCount: 2),
      ]);
      expect(result.map((s) => s.pet.id).toList(), [2, 3, 1]);
    });

    test('breaks overdue ties by dueToday desc, then name asc, then id asc', () {
      final p1 = makePet(id: 1, name: 'Zoe', species: PetSpecies.dog);
      final p2 = makePet(id: 2, name: 'bobby', species: PetSpecies.cat);
      final p3 = makePet(id: 3, name: 'Amy', species: PetSpecies.bird);
      final p4 = makePet(id: 4, name: 'Amy', species: PetSpecies.fish);
      final result = HouseholdDashboard.petsNeedingAttention([
        makeSummary(pet: p1, overdueCount: 2, dueTodayCount: 3),
        makeSummary(pet: p2, overdueCount: 2, dueTodayCount: 1),
        makeSummary(pet: p4, overdueCount: 2, dueTodayCount: 1),
        makeSummary(pet: p3, overdueCount: 2, dueTodayCount: 1),
      ]);
      expect(result.map((s) => s.pet.id).toList(), [1, 3, 4, 2]);
    });
  });

  group('HouseholdDashboard.speciesBreakdown', () {
    test('returns empty map for empty pet list', () {
      expect(HouseholdDashboard.speciesBreakdown(const []), isEmpty);
    });

    test('counts active pets by species and omits absent species', () {
      final pets = [
        makePet(id: 1, name: 'Milo', species: PetSpecies.dog),
        makePet(id: 2, name: 'Max', species: PetSpecies.dog),
        makePet(id: 3, name: 'Luna', species: PetSpecies.cat),
        makePet(id: 4, name: 'Kiwi', species: PetSpecies.bird, isArchived: true),
      ];
      expect(HouseholdDashboard.speciesBreakdown(pets), {
        PetSpecies.dog: 2,
        PetSpecies.cat: 1,
      });
    });

    test('includes archived pets when includeArchived is true', () {
      final pets = [
        makePet(id: 1, name: 'Milo', species: PetSpecies.dog),
        makePet(id: 2, name: 'Old', species: PetSpecies.dog, isArchived: true),
        makePet(id: 3, name: 'Kiwi', species: PetSpecies.bird, isArchived: true),
      ];
      expect(
        HouseholdDashboard.speciesBreakdown(pets, includeArchived: true),
        {PetSpecies.dog: 2, PetSpecies.bird: 1},
      );
    });

    test('returns an unmodifiable map', () {
      final pets = [makePet(id: 1, name: 'Milo', species: PetSpecies.dog)];
      final breakdown = HouseholdDashboard.speciesBreakdown(pets);
      expect(
        () => breakdown[PetSpecies.fish] = 1,
        throwsUnsupportedError,
      );
    });
  });

  group('HouseholdDashboard.workloadByDay', () {
    test('returns empty map when days is zero or negative', () {
      final dog = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final task = makeTask(
        id: 1,
        pet: dog,
        dueDate: DateTime(2026, 12, 26),
        status: DueStatus.dueToday,
      );
      expect(HouseholdDashboard.workloadByDay([task], fixedNow, 0), isEmpty);
      expect(HouseholdDashboard.workloadByDay([task], fixedNow, -3), isEmpty);
    });

    test('initializes every day in range to zero when tasks are empty', () {
      final result = HouseholdDashboard.workloadByDay(
        const [],
        DateTime(2026, 12, 26, 15, 30),
        3,
      );
      expect(result, {
        DateTime(2026, 12, 26): 0,
        DateTime(2026, 12, 27): 0,
        DateTime(2026, 12, 28): 0,
      });
    });

    test('normalizes start and due times to calendar dates', () {
      final dog = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final tasks = [
        makeTask(
          id: 1,
          pet: dog,
          dueDate: DateTime(2026, 12, 27, 23, 59),
          status: DueStatus.upcoming,
        ),
        makeTask(
          id: 2,
          pet: dog,
          dueDate: DateTime(2026, 12, 27, 0, 1),
          status: DueStatus.upcoming,
        ),
      ];
      final result = HouseholdDashboard.workloadByDay(
        tasks,
        DateTime(2026, 12, 26, 18, 0),
        3,
      );
      expect(result[DateTime(2026, 12, 26)], 0);
      expect(result[DateTime(2026, 12, 27)], 2);
      expect(result[DateTime(2026, 12, 28)], 0);
    });

    test('excludes tasks outside range, archived pets, disabled, and none', () {
      final active = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final archived = makePet(
        id: 2,
        name: 'Old',
        species: PetSpecies.cat,
        isArchived: true,
      );
      final tasks = [
        makeTask(
          id: 1,
          pet: active,
          dueDate: DateTime(2026, 12, 25),
          status: DueStatus.overdue,
        ),
        makeTask(
          id: 2,
          pet: active,
          dueDate: DateTime(2026, 12, 26),
          status: DueStatus.dueToday,
        ),
        makeTask(
          id: 3,
          pet: active,
          dueDate: DateTime(2026, 12, 29),
          status: DueStatus.upcoming,
        ),
        makeTask(
          id: 4,
          pet: archived,
          dueDate: DateTime(2026, 12, 27),
          status: DueStatus.upcoming,
        ),
        makeTask(
          id: 5,
          pet: active,
          dueDate: DateTime(2026, 12, 27),
          status: DueStatus.upcoming,
          isEnabled: false,
        ),
        makeTask(
          id: 6,
          pet: active,
          dueDate: DateTime(2026, 12, 27),
          status: DueStatus.none,
        ),
      ];
      final result = HouseholdDashboard.workloadByDay(
        tasks,
        DateTime(2026, 12, 26),
        3,
      );
      expect(result, {
        DateTime(2026, 12, 26): 1,
        DateTime(2026, 12, 27): 0,
        DateTime(2026, 12, 28): 0,
      });
    });
  });

  group('HouseholdDashboard.busiestCareDay', () {
    test('returns null when task list is empty', () {
      expect(
        HouseholdDashboard.busiestCareDay(const [], now: fixedNow),
        isNull,
      );
    });

    test('returns null when windowDays is non-positive', () {
      final dog = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final task = makeTask(
        id: 1,
        pet: dog,
        dueDate: DateTime(2026, 12, 27),
        status: DueStatus.upcoming,
      );
      expect(
        HouseholdDashboard.busiestCareDay([task], now: fixedNow, windowDays: 0),
        isNull,
      );
    });

    test('ignores tasks before today and on or after day 14', () {
      final dog = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final tasks = [
        makeTask(
          id: 1,
          pet: dog,
          dueDate: DateTime(2026, 12, 25),
          status: DueStatus.overdue,
        ),
        makeTask(
          id: 2,
          pet: dog,
          dueDate: DateTime(2027, 1, 9), // exactly 14 days after 2026-12-26
          status: DueStatus.upcoming,
        ),
      ];
      expect(HouseholdDashboard.busiestCareDay(tasks, now: fixedNow), isNull);
    });

    test('includes day 0 and day 13 boundaries in 14-day window', () {
      final dog = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final day13 = DateTime(2027, 1, 8);
      final tasks = [
        makeTask(
          id: 1,
          pet: dog,
          dueDate: DateTime(2026, 12, 26),
          status: DueStatus.dueToday,
        ),
        makeTask(
          id: 2,
          pet: dog,
          dueDate: day13,
          status: DueStatus.upcoming,
        ),
        makeTask(
          id: 3,
          pet: dog,
          dueDate: day13,
          status: DueStatus.upcoming,
          careType: CareType.walk,
        ),
      ];
      expect(HouseholdDashboard.busiestCareDay(tasks, now: fixedNow), day13);
    });

    test('returns earliest date on a tie', () {
      final dog = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final first = DateTime(2026, 12, 28);
      final second = DateTime(2026, 12, 31);
      final tasks = [
        makeTask(id: 1, pet: dog, dueDate: second, status: DueStatus.upcoming),
        makeTask(id: 2, pet: dog, dueDate: second, status: DueStatus.upcoming),
        makeTask(id: 3, pet: dog, dueDate: first, status: DueStatus.upcoming),
        makeTask(id: 4, pet: dog, dueDate: first, status: DueStatus.upcoming),
      ];
      expect(HouseholdDashboard.busiestCareDay(tasks, now: fixedNow), first);
    });
  });

  group('HouseholdDashboard.householdStreak', () {
    test('returns 0 when there are no summaries', () {
      expect(HouseholdDashboard.householdStreak(const []), 0);
    });

    test('returns 0 when all pets are archived', () {
      final archived = makePet(
        id: 1,
        name: 'Old',
        species: PetSpecies.cat,
        isArchived: true,
      );
      expect(
        HouseholdDashboard.householdStreak([
          makeSummary(pet: archived, streakDays: 12),
        ]),
        0,
      );
    });

    test('returns minimum streak among active pets ignoring archived', () {
      final p1 = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final p2 = makePet(id: 2, name: 'Luna', species: PetSpecies.cat);
      final p3 = makePet(id: 3, name: 'Pip', species: PetSpecies.bird);
      final archived = makePet(
        id: 4,
        name: 'Old',
        species: PetSpecies.fish,
        isArchived: true,
      );
      expect(
        HouseholdDashboard.householdStreak([
          makeSummary(pet: p1, streakDays: 10),
          makeSummary(pet: p2, streakDays: 4),
          makeSummary(pet: p3, streakDays: 7),
          makeSummary(pet: archived, streakDays: 0),
        ]),
        4,
      );
    });

    test('clamps negative streak days to 0', () {
      final p1 = makePet(id: 1, name: 'Milo', species: PetSpecies.dog);
      final p2 = makePet(id: 2, name: 'Luna', species: PetSpecies.cat);
      expect(
        HouseholdDashboard.householdStreak([
          makeSummary(pet: p1, streakDays: 5),
          makeSummary(pet: p2, streakDays: -2),
        ]),
        0,
      );
    });
  });
}
