import 'species.dart';

/// Supported bulk care operations across multiple scheduled tasks.
enum BulkAction {
  complete,
  snooze,
  skip;

  String get storageKey {
    switch (this) {
      case BulkAction.complete:
        return 'complete';
      case BulkAction.snooze:
        return 'snooze';
      case BulkAction.skip:
        return 'skip';
    }
  }

  String get label {
    switch (this) {
      case BulkAction.complete:
        return 'Complete';
      case BulkAction.snooze:
        return 'Snooze';
      case BulkAction.skip:
        return 'Skip';
    }
  }

  /// Strict parser returning `null` for non-strings or unknown keys.
  static BulkAction? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in BulkAction.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Immutable household-wide snapshot aggregated across pets and care tasks.
class HouseholdSummary {
  const HouseholdSummary({
    required this.totalPets,
    required this.activePets,
    required this.archivedPets,
    required this.speciesCounts,
    required this.overdueTasks,
    required this.dueTodayTasks,
    required this.upcomingTasks,
    required this.petsNeedingAttention,
    required this.careCompletionRatio,
  });

  final int totalPets;
  final int activePets;
  final int archivedPets;
  final Map<PetSpecies, int> speciesCounts;
  final int overdueTasks;
  final int dueTodayTasks;
  final int upcomingTasks;
  final int petsNeedingAttention;
  final double careCompletionRatio;

  /// Whether the household has no pets at all (active or archived).
  bool get isEmpty => totalPets == 0;

  /// Fraction of active pets currently needing attention in `[0.0, 1.0]`.
  double get attentionRatio {
    if (activePets <= 0) return 0.0;
    return (petsNeedingAttention / activePets).clamp(0.0, 1.0);
  }
}

/// Outcome summary of applying a [BulkAction] to a batch of schedules.
class BulkCareResult {
  const BulkCareResult({
    required this.action,
    required this.succeededScheduleIds,
    required this.failedScheduleIds,
  });

  final BulkAction action;
  final List<int> succeededScheduleIds;
  final List<int> failedScheduleIds;

  int get total => succeededScheduleIds.length + failedScheduleIds.length;

  bool get allSucceeded => failedScheduleIds.isEmpty;

  String get summary {
    final succeeded = succeededScheduleIds.length;
    final failed = failedScheduleIds.length;
    if (total == 0) {
      return 'No tasks processed.';
    }
    final verb = _pastTenseVerb(action);
    if (failed == 0) {
      return '$verb $succeeded ${_taskWord(succeeded)}.';
    }
    if (succeeded == 0) {
      return 'Failed to ${action.storageKey} $failed ${_taskWord(failed)}.';
    }
    return '$verb $succeeded of $total ${_taskWord(total)} ($failed failed).';
  }

  static String _pastTenseVerb(BulkAction action) {
    switch (action) {
      case BulkAction.complete:
        return 'Completed';
      case BulkAction.snooze:
        return 'Snoozed';
      case BulkAction.skip:
        return 'Skipped';
    }
  }

  static String _taskWord(int count) => count == 1 ? 'task' : 'tasks';
}
