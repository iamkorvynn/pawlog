import '../models/care_type.dart';
import '../models/due_status.dart';
import '../models/household.dart';
import '../models/pet_records.dart';

/// Pure filtering, grouping, validation, and copy helpers for bulk care tasks.
abstract final class BulkCare {
  static const int maxSelectionCount = 100;

  /// Filters [tasks] to active, enabled, actionable-or-upcoming tasks matching
  /// the optional [careType], [onlyOverdue], and [petIds] criteria.
  ///
  /// Passing `null` for [petIds] matches all active pets; passing an empty set
  /// matches none.
  static List<ScheduledTask> selectableTasks(
    List<ScheduledTask> tasks, {
    CareType? careType,
    bool onlyOverdue = false,
    Set<int>? petIds,
  }) {
    final result = <ScheduledTask>[];
    for (final task in tasks) {
      if (task.pet.isArchived || !task.schedule.isEnabled) continue;
      if (task.status == DueStatus.none) continue;
      if (careType != null && task.schedule.careType != careType) continue;
      if (onlyOverdue && task.status != DueStatus.overdue) continue;
      if (petIds != null && !petIds.contains(task.pet.id)) continue;
      result.add(task);
    }
    return result;
  }

  /// Groups [tasks] by owning pet ID, preserving encounter order within each
  /// group.
  static Map<int, List<ScheduledTask>> groupByPet(List<ScheduledTask> tasks) {
    final grouped = <int, List<ScheduledTask>>{};
    for (final task in tasks) {
      grouped.putIfAbsent(task.pet.id, () => <ScheduledTask>[]).add(task);
    }
    return grouped;
  }

  /// Groups [tasks] by [CareType], preserving encounter order within each
  /// group.
  static Map<CareType, List<ScheduledTask>> groupByCareType(
    List<ScheduledTask> tasks,
  ) {
    final grouped = <CareType, List<ScheduledTask>>{};
    for (final task in tasks) {
      grouped
          .putIfAbsent(task.schedule.careType, () => <ScheduledTask>[])
          .add(task);
    }
    return grouped;
  }

  /// Validates a bulk selection count (`1..100`). Returns `null` when valid.
  static String? validateBulkSelection(List<ScheduledTask> tasks) {
    if (tasks.isEmpty) {
      return 'Select at least one task.';
    }
    if (tasks.length > maxSelectionCount) {
      return 'You can select up to $maxSelectionCount tasks at a time.';
    }
    return null;
  }

  /// Confirmation prompt describing a pending bulk [action] on [count] tasks.
  static String describeBulkAction(BulkAction action, int count) {
    if (count <= 0) {
      return 'No tasks selected.';
    }
    final noun = count == 1 ? 'task' : 'tasks';
    switch (action) {
      case BulkAction.complete:
        return 'Mark $count $noun as completed?';
      case BulkAction.snooze:
        return 'Snooze $count $noun?';
      case BulkAction.skip:
        return 'Skip $count $noun?';
    }
  }
}
