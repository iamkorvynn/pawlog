import '../models/due_status.dart';
import '../models/household.dart';
import '../models/pet_records.dart';
import '../models/species.dart';
import 'date_utils.dart';

/// Pure aggregation helpers for the multi-pet household dashboard.
abstract final class HouseholdDashboard {
  static const int defaultBusiestWindowDays = 14;

  /// Computes a household-wide summary from pets, per-pet summaries, and tasks.
  ///
  /// Task counts and `speciesCounts` reflect active (non-archived) pets only.
  /// `careCompletionRatio` mirrors `ScheduleCalculator.summarizePet`: the ratio
  /// of `upcoming` tasks over all enabled overdue/due-today/upcoming tasks
  /// (`0.0` when there are none).
  static HouseholdSummary summarize({
    required List<PetRecord> pets,
    required List<PetWithSummary> summaries,
    required List<ScheduledTask> tasks,
  }) {
    final totalPets = pets.length;
    var activePets = 0;
    for (final pet in pets) {
      if (!pet.isArchived) activePets += 1;
    }
    final archivedPets = totalPets - activePets;

    var overdueTasks = 0;
    var dueTodayTasks = 0;
    var upcomingTasks = 0;
    for (final task in tasks) {
      if (task.pet.isArchived || !task.schedule.isEnabled) continue;
      switch (task.status) {
        case DueStatus.overdue:
          overdueTasks += 1;
        case DueStatus.dueToday:
          dueTodayTasks += 1;
        case DueStatus.upcoming:
          upcomingTasks += 1;
        case DueStatus.none:
          break;
      }
    }

    final countedTasks = overdueTasks + dueTodayTasks + upcomingTasks;
    final ratio = countedTasks == 0 ? 0.0 : upcomingTasks / countedTasks;
    final attention = petsNeedingAttention(summaries);

    return HouseholdSummary(
      totalPets: totalPets,
      activePets: activePets,
      archivedPets: archivedPets,
      speciesCounts: speciesBreakdown(pets),
      overdueTasks: overdueTasks,
      dueTodayTasks: dueTodayTasks,
      upcomingTasks: upcomingTasks,
      petsNeedingAttention: attention.length,
      careCompletionRatio: ratio,
    );
  }

  /// Active pets with at least one overdue task, sorted by overdue count
  /// descending (then due-today count descending, name ascending, id ascending).
  static List<PetWithSummary> petsNeedingAttention(
    List<PetWithSummary> summaries,
  ) {
    final needing = summaries
        .where((s) => !s.pet.isArchived && s.overdueCount > 0)
        .toList();

    needing.sort((a, b) {
      final overdueCmp = b.overdueCount.compareTo(a.overdueCount);
      if (overdueCmp != 0) return overdueCmp;
      final dueTodayCmp = b.dueTodayCount.compareTo(a.dueTodayCount);
      if (dueTodayCmp != 0) return dueTodayCmp;
      final nameCmp =
          a.pet.name.toLowerCase().compareTo(b.pet.name.toLowerCase());
      if (nameCmp != 0) return nameCmp;
      return a.pet.id.compareTo(b.pet.id);
    });

    return needing;
  }

  /// Counts pets per species, excluding archived pets unless
  /// [includeArchived] is `true`.
  static Map<PetSpecies, int> speciesBreakdown(
    List<PetRecord> pets, {
    bool includeArchived = false,
  }) {
    final counts = <PetSpecies, int>{};
    for (final pet in pets) {
      if (!includeArchived && pet.isArchived) continue;
      counts[pet.species] = (counts[pet.species] ?? 0) + 1;
    }
    return Map<PetSpecies, int>.unmodifiable(counts);
  }

  /// Returns the calendar date in the next [windowDays] (default 14, inclusive
  /// of `now`'s day) with the most scheduled tasks due, or `null` when none
  /// fall in the window. Ties are broken by the earliest date.
  static DateTime? busiestCareDay(
    List<ScheduledTask> tasks, {
    DateTime? now,
    int windowDays = defaultBusiestWindowDays,
  }) {
    if (windowDays <= 0 || tasks.isEmpty) return null;
    final start = PawDateUtils.dateOnly(now ?? DateTime.now());
    final workload = workloadByDay(tasks, start, windowDays);

    DateTime? busiest;
    var maxCount = 0;
    for (final entry in workload.entries) {
      if (entry.value > maxCount) {
        maxCount = entry.value;
        busiest = entry.key;
      }
    }
    return busiest;
  }

  /// Maps each of [days] consecutive calendar dates starting at [start] to the
  /// number of active scheduled tasks due on that date.
  static Map<DateTime, int> workloadByDay(
    List<ScheduledTask> tasks,
    DateTime start,
    int days,
  ) {
    if (days <= 0) {
      return const <DateTime, int>{};
    }

    final startDay = PawDateUtils.dateOnly(start);
    final counts = <DateTime, int>{
      for (var i = 0; i < days; i++) PawDateUtils.addDays(startDay, i): 0,
    };

    for (final task in tasks) {
      if (task.pet.isArchived || !task.schedule.isEnabled) continue;
      if (task.status == DueStatus.none) continue;
      final dueDay = PawDateUtils.dateOnly(task.effectiveDueDate);
      if (counts.containsKey(dueDay)) {
        counts[dueDay] = counts[dueDay]! + 1;
      }
    }

    return Map<DateTime, int>.unmodifiable(counts);
  }

  /// Minimum care streak across active (non-archived) pets, or `0` if there
  /// are no active pets. Negative streak values are clamped to `0`.
  static int householdStreak(List<PetWithSummary> summaries) {
    int? minStreak;
    for (final summary in summaries) {
      if (summary.pet.isArchived) continue;
      final streak = summary.streakDays < 0 ? 0 : summary.streakDays;
      if (minStreak == null || streak < minStreak) {
        minStreak = streak;
      }
    }
    return minStreak ?? 0;
  }
}
