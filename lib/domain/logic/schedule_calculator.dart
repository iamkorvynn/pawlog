import '../models/due_status.dart';
import '../models/pet_records.dart';
import 'date_utils.dart';

/// Pure scheduling rules for due status, snoozing, skipping, completing, and
/// computing per-pet summaries.
///
/// Skip policy (documented): skipping a scheduled task advances `nextDueAt`
/// from the later of today or the current due date by `intervalDays`, clears
/// any snooze, and writes a `CareLogRecord` with `wasSkipped = true` so users
/// have an auditable history and can undo the skip if done accidentally.
abstract final class ScheduleCalculator {
  /// Evaluates [DueStatus] for a target due date relative to [now].
  static DueStatus statusForDate(DateTime? dueDate, {DateTime? now}) {
    if (dueDate == null) return DueStatus.none;
    final today = PawDateUtils.dateOnly(now ?? DateTime.now());
    final delta = PawDateUtils.daysBetween(today, dueDate);
    if (delta < 0) return DueStatus.overdue;
    if (delta == 0) return DueStatus.dueToday;
    return DueStatus.upcoming;
  }

  /// Evaluates a [CareScheduleRecord] respecting snooze dates.
  static DueStatus statusForSchedule(
    CareScheduleRecord schedule, {
    DateTime? now,
  }) {
    if (!schedule.isEnabled) return DueStatus.none;
    return statusForDate(schedule.effectiveDueAt, now: now);
  }

  /// Computes next due date after completing a task at [completedAt].
  static DateTime nextDueAfterComplete({
    required DateTime completedAt,
    required int intervalDays,
  }) {
    final safeInterval = intervalDays < 1 ? 1 : intervalDays;
    return PawDateUtils.addDays(PawDateUtils.dateOnly(completedAt), safeInterval);
  }

  /// Computes next due date after skipping a task.
  ///
  /// Uses the later of today or the schedule's current due date as the anchor
  /// so skipping an overdue task pushes it forward cleanly instead of leaving
  /// it immediately overdue again.
  static DateTime nextDueAfterSkip({
    required DateTime currentDueAt,
    required int intervalDays,
    DateTime? now,
  }) {
    final safeInterval = intervalDays < 1 ? 1 : intervalDays;
    final today = PawDateUtils.dateOnly(now ?? DateTime.now());
    final current = PawDateUtils.dateOnly(currentDueAt);
    final anchor = current.isAfter(today) ? current : today;
    return PawDateUtils.addDays(anchor, safeInterval);
  }

  /// Computes the snoozed-until date from the later of today or [currentDueAt].
  static DateTime snoozeUntil({
    required DateTime currentDueAt,
    required int days,
    DateTime? now,
  }) {
    final safeDays = days < 1 ? 1 : days;
    final today = PawDateUtils.dateOnly(now ?? DateTime.now());
    final current = PawDateUtils.dateOnly(currentDueAt);
    final anchor = current.isAfter(today) ? current : today;
    return PawDateUtils.addDays(anchor, safeDays);
  }

  /// Builds a [ScheduledTask] view for a single schedule belonging to [pet].
  static ScheduledTask buildTask(
    PetRecord pet,
    CareScheduleRecord schedule, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final today = PawDateUtils.dateOnly(reference);
    final effective = PawDateUtils.dateOnly(schedule.effectiveDueAt);
    final isSnoozed = schedule.snoozedUntil != null &&
        PawDateUtils.dateOnly(schedule.snoozedUntil!)
            .isAfter(PawDateUtils.dateOnly(schedule.nextDueAt));
    final delta = PawDateUtils.daysBetween(today, effective);
    final status = schedule.isEnabled ? statusForDate(effective, now: today) : DueStatus.none;
    return ScheduledTask(
      pet: pet,
      schedule: schedule,
      status: status,
      daysDelta: delta,
      effectiveDueDate: effective,
      isSnoozed: isSnoozed,
    );
  }

  /// All enabled tasks across non-archived pets, ordered by urgency then date
  /// then pet name.
  static List<ScheduledTask> allActiveTasks(
    List<PetRecord> pets,
    List<CareScheduleRecord> schedules, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final activePets = {
      for (final p in pets)
        if (!p.isArchived) p.id: p,
    };

    final tasks = <ScheduledTask>[];
    for (final s in schedules) {
      if (!s.isEnabled) continue;
      final pet = activePets[s.petId];
      if (pet == null) continue;
      tasks.add(buildTask(pet, s, now: reference));
    }

    tasks.sort((a, b) {
      final rankCmp = a.status.sortRank.compareTo(b.status.sortRank);
      if (rankCmp != 0) return rankCmp;
      final dateCmp = a.effectiveDueDate.compareTo(b.effectiveDueDate);
      if (dateCmp != 0) return dateCmp;
      final petCmp = a.pet.name.toLowerCase().compareTo(b.pet.name.toLowerCase());
      if (petCmp != 0) return petCmp;
      return a.schedule.displayTitle
          .toLowerCase()
          .compareTo(b.schedule.displayTitle.toLowerCase());
    });
    return tasks;
  }

  /// Groups active tasks into overdue, dueToday, and upcoming buckets.
  static Map<DueStatus, List<ScheduledTask>> groupByStatus(
    List<ScheduledTask> tasks,
  ) {
    final grouped = <DueStatus, List<ScheduledTask>>{
      DueStatus.overdue: [],
      DueStatus.dueToday: [],
      DueStatus.upcoming: [],
    };
    for (final task in tasks) {
      if (grouped.containsKey(task.status)) {
        grouped[task.status]!.add(task);
      }
    }
    return grouped;
  }

  /// Computes care streak in consecutive calendar days ending today (or
  /// yesterday if nothing logged yet today) with at least one completed log.
  static int computeStreak(
    List<CareLogRecord> logs, {
    DateTime? now,
  }) {
    final completedDays = <DateTime>{};
    for (final log in logs) {
      if (log.wasSkipped) continue;
      completedDays.add(PawDateUtils.dateOnly(log.performedAt));
    }
    if (completedDays.isEmpty) return 0;

    final today = PawDateUtils.dateOnly(now ?? DateTime.now());
    var cursor = completedDays.contains(today)
        ? today
        : PawDateUtils.addDays(today, -1);

    if (!completedDays.contains(cursor)) return 0;

    var streak = 0;
    while (completedDays.contains(cursor)) {
      streak += 1;
      cursor = PawDateUtils.addDays(cursor, -1);
    }
    return streak;
  }

  /// Summarizes a single pet's schedules, urgency, care completion ratio, and streak.
  static PetWithSummary summarizePet(
    PetRecord pet,
    List<CareScheduleRecord> allSchedules,
    List<CareLogRecord> allLogs, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final petSchedules = allSchedules.where((s) => s.petId == pet.id).toList();
    final tasks = petSchedules
        .where((s) => s.isEnabled)
        .map((s) => buildTask(pet, s, now: reference))
        .toList()
      ..sort((a, b) {
        final rankCmp = a.status.sortRank.compareTo(b.status.sortRank);
        if (rankCmp != 0) return rankCmp;
        return a.effectiveDueDate.compareTo(b.effectiveDueDate);
      });

    var overdueCount = 0;
    var dueTodayCount = 0;
    var upcomingCount = 0;
    for (final t in tasks) {
      switch (t.status) {
        case DueStatus.overdue:
          overdueCount += 1;
        case DueStatus.dueToday:
          dueTodayCount += 1;
        case DueStatus.upcoming:
          upcomingCount += 1;
        case DueStatus.none:
          break;
      }
    }

    final overallStatus = tasks.isEmpty ? DueStatus.none : tasks.first.status;
    final nextDueTask = tasks.isEmpty ? null : tasks.first;

    // Care ring ratio: portion of enabled schedules currently up-to-date
    // (upcoming) out of all enabled schedules. If a pet has no schedules, show 0.
    final petLogs = allLogs.where((l) => l.petId == pet.id).toList();
    final double ratio;
    if (tasks.isEmpty) {
      ratio = 0.0;
    } else {
      ratio = upcomingCount / tasks.length;
    }

    final streak = computeStreak(petLogs, now: reference);

    return PetWithSummary(
      pet: pet,
      schedules: petSchedules,
      tasks: tasks,
      overallStatus: overallStatus,
      nextDueTask: nextDueTask,
      overdueCount: overdueCount,
      dueTodayCount: dueTodayCount,
      upcomingCount: upcomingCount,
      careCompletionRatio: ratio,
      streakDays: streak,
    );
  }
}
