import '../models/walk.dart';
import 'date_utils.dart';

/// Aggregated walk metrics across a collection or period of logged walks.
class WalkPeriodSummary {
  const WalkPeriodSummary({
    required this.walkCount,
    required this.totalKm,
    required this.totalMinutes,
    required this.averageKm,
    required this.averageMinutes,
    required this.longestKm,
    required this.activeDays,
  });

  final int walkCount;
  final double totalKm;
  final int totalMinutes;
  final double averageKm;
  final double averageMinutes;
  final double longestKm;
  final int activeDays;
}

/// Progress metrics against a [WalkGoalRecord] for a given week and day.
class WalkGoalProgress {
  const WalkGoalProgress({
    required this.distanceRatio,
    required this.minutesRatio,
    required this.walksToday,
    required this.dailyGoalMet,
    required this.weeklyGoalMet,
  });

  /// Uncapped ratio of weekly distance logged to target distance (`0.0` when
  /// target distance is not positive).
  final double distanceRatio;

  /// Uncapped ratio of weekly minutes logged to target minutes (`0.0` when
  /// target minutes is not positive).
  final double minutesRatio;

  final int walksToday;
  final bool dailyGoalMet;
  final bool weeklyGoalMet;
}

/// Pure aggregation, goal-tracking, and streak analytics over logged walks.
abstract final class WalkStats {
  /// Summarizes all records in [walks].
  static WalkPeriodSummary summarize(List<WalkLogRecord> walks) {
    if (walks.isEmpty) {
      return const WalkPeriodSummary(
        walkCount: 0,
        totalKm: 0.0,
        totalMinutes: 0,
        averageKm: 0.0,
        averageMinutes: 0.0,
        longestKm: 0.0,
        activeDays: 0,
      );
    }

    var totalKm = 0.0;
    var totalMinutes = 0;
    var longestKm = 0.0;
    final activeDays = <DateTime>{};

    for (final walk in walks) {
      totalKm += walk.distanceKm;
      totalMinutes += walk.durationMinutes;
      if (walk.distanceKm > longestKm) {
        longestKm = walk.distanceKm;
      }
      activeDays.add(PawDateUtils.dateOnly(walk.startedAt));
    }

    final count = walks.length;
    return WalkPeriodSummary(
      walkCount: count,
      totalKm: totalKm,
      totalMinutes: totalMinutes,
      averageKm: totalKm / count,
      averageMinutes: totalMinutes / count,
      longestKm: longestKm,
      activeDays: activeDays.length,
    );
  }

  /// Summarizes walks occurring within the 7-day inclusive calendar window
  /// `[weekStart, weekStart + 6]`.
  static WalkPeriodSummary summarizeWeek(
    List<WalkLogRecord> walks,
    DateTime weekStart,
  ) {
    final startDay = PawDateUtils.dateOnly(weekStart);
    final endDay = PawDateUtils.addDays(startDay, 6);
    final weekWalks = [
      for (final walk in walks)
        if (!_isOutsideRange(walk.startedAt, startDay, endDay)) walk,
    ];
    return summarize(weekWalks);
  }

  /// Evaluates progress against [goal] for the week beginning at [weekStart].
  ///
  /// Uses [now] (or `DateTime.now()` when omitted) to count [WalkGoalProgress.walksToday].
  static WalkGoalProgress goalProgress({
    required WalkGoalRecord goal,
    required List<WalkLogRecord> walks,
    required DateTime weekStart,
    DateTime? now,
  }) {
    final weekSummary = summarizeWeek(walks, weekStart);
    final referenceDay = PawDateUtils.dateOnly(now ?? DateTime.now());
    final walksToday = walksOnDay(walks, referenceDay).length;

    final hasDistanceTarget = goal.weeklyDistanceKm > 0;
    final hasMinutesTarget = goal.weeklyMinutes > 0;

    final distanceRatio = hasDistanceTarget
        ? weekSummary.totalKm / goal.weeklyDistanceKm
        : 0.0;
    final minutesRatio = hasMinutesTarget
        ? weekSummary.totalMinutes / goal.weeklyMinutes
        : 0.0;

    final dailyGoalMet = goal.dailyWalks > 0 && walksToday >= goal.dailyWalks;
    final weeklyGoalMet = (hasDistanceTarget || hasMinutesTarget) &&
        (!hasDistanceTarget || distanceRatio >= 1.0) &&
        (!hasMinutesTarget || minutesRatio >= 1.0);

    return WalkGoalProgress(
      distanceRatio: distanceRatio,
      minutesRatio: minutesRatio,
      walksToday: walksToday,
      dailyGoalMet: dailyGoalMet,
      weeklyGoalMet: weeklyGoalMet,
    );
  }

  /// Computes consecutive calendar days ending today (or yesterday if nothing
  /// has been logged today) with at least one recorded walk.
  static int currentStreakDays(List<WalkLogRecord> walks, DateTime now) {
    final walkDays = <DateTime>{
      for (final walk in walks) PawDateUtils.dateOnly(walk.startedAt),
    };
    if (walkDays.isEmpty) return 0;

    final today = PawDateUtils.dateOnly(now);
    final yesterday = PawDateUtils.addDays(today, -1);

    DateTime cursor;
    if (walkDays.contains(today)) {
      cursor = today;
    } else if (walkDays.contains(yesterday)) {
      cursor = yesterday;
    } else {
      return 0;
    }

    var streak = 0;
    while (walkDays.contains(cursor)) {
      streak += 1;
      cursor = PawDateUtils.addDays(cursor, -1);
    }
    return streak;
  }

  /// Returns the highest total distance in kilometers logged on a single
  /// calendar day, or `0.0` when [walks] is empty.
  static double bestDayKm(List<WalkLogRecord> walks) {
    if (walks.isEmpty) return 0.0;

    final dailyTotals = <DateTime, double>{};
    for (final walk in walks) {
      final day = PawDateUtils.dateOnly(walk.startedAt);
      dailyTotals[day] = (dailyTotals[day] ?? 0.0) + walk.distanceKm;
    }

    var best = 0.0;
    for (final total in dailyTotals.values) {
      if (total > best) {
        best = total;
      }
    }
    return best;
  }

  /// Returns all walks recorded on the calendar day of [day], sorted
  /// chronologically by [WalkLogRecord.startedAt] (then [WalkLogRecord.id]).
  static List<WalkLogRecord> walksOnDay(
    List<WalkLogRecord> walks,
    DateTime day,
  ) {
    final target = PawDateUtils.dateOnly(day);
    final matches = [
      for (final walk in walks)
        if (PawDateUtils.isSameDay(walk.startedAt, target)) walk,
    ];
    matches.sort((a, b) {
      final cmp = a.startedAt.compareTo(b.startedAt);
      if (cmp != 0) return cmp;
      return a.id.compareTo(b.id);
    });
    return matches;
  }

  static bool _isOutsideRange(
    DateTime timestamp,
    DateTime startDay,
    DateTime endDay,
  ) {
    final day = PawDateUtils.dateOnly(timestamp);
    return day.isBefore(startDay) || day.isAfter(endDay);
  }
}
