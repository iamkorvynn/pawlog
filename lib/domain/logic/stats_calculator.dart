import '../models/care_type.dart';
import '../models/pet_records.dart';
import 'date_utils.dart';
import 'schedule_calculator.dart';

/// A single day's bar data for the weekly care chart.
class DailyCareCount {
  const DailyCareCount({
    required this.day,
    required this.completed,
    required this.skipped,
  });

  final DateTime day;
  final int completed;
  final int skipped;

  int get total => completed + skipped;
}

/// Aggregated care statistics for dashboard and History/Stats screens.
class CareStatsSummary {
  const CareStatsSummary({
    required this.totalCompleted,
    required this.totalSkipped,
    required this.completedToday,
    required this.completedLast7Days,
    required this.completedLast30Days,
    required this.currentStreakDays,
    required this.longestStreakDays,
    required this.countsByType,
    required this.weeklySeries,
  });

  final int totalCompleted;
  final int totalSkipped;
  final int completedToday;
  final int completedLast7Days;
  final int completedLast30Days;
  final int currentStreakDays;
  final int longestStreakDays;
  final Map<CareType, int> countsByType;
  final List<DailyCareCount> weeklySeries;

  int get maxByType {
    var max = 0;
    for (final value in countsByType.values) {
      if (value > max) max = value;
    }
    return max;
  }

  int get maxWeeklyCompleted {
    var max = 0;
    for (final entry in weeklySeries) {
      if (entry.completed > max) max = entry.completed;
    }
    return max;
  }
}

/// Pure analytics calculator over care logs.
abstract final class StatsCalculator {
  static int completedOnDay(
    List<CareLogRecord> logs, {
    required DateTime day,
  }) {
    final target = PawDateUtils.dateOnly(day);
    return logs
        .where((l) => !l.wasSkipped && PawDateUtils.isSameDay(l.performedAt, target))
        .length;
  }

  static double dailyCompletionRatio({
    required int doneToday,
    required int dueRemaining,
  }) {
    final total = doneToday + dueRemaining;
    if (total <= 0) return 0.0;
    return (doneToday / total).clamp(0.0, 1.0);
  }

  static int computeLongestStreak(List<CareLogRecord> logs) {
    final days = <DateTime>{
      for (final log in logs)
        if (!log.wasSkipped) PawDateUtils.dateOnly(log.performedAt),
    }.toList()
      ..sort();

    if (days.isEmpty) return 0;

    var longest = 1;
    var current = 1;
    for (var i = 1; i < days.length; i++) {
      final gap = PawDateUtils.daysBetween(days[i - 1], days[i]);
      if (gap == 1) {
        current += 1;
        if (current > longest) longest = current;
      } else if (gap > 1) {
        current = 1;
      }
    }
    return longest;
  }

  /// Builds a 7-day rolling series ending on [now].
  static List<DailyCareCount> weeklySeries(
    List<CareLogRecord> logs, {
    DateTime? now,
  }) {
    final today = PawDateUtils.dateOnly(now ?? DateTime.now());
    final completedMap = <DateTime, int>{};
    final skippedMap = <DateTime, int>{};

    for (final log in logs) {
      final day = PawDateUtils.dateOnly(log.performedAt);
      if (log.wasSkipped) {
        skippedMap[day] = (skippedMap[day] ?? 0) + 1;
      } else {
        completedMap[day] = (completedMap[day] ?? 0) + 1;
      }
    }

    return List.generate(7, (index) {
      final day = PawDateUtils.addDays(today, index - 6);
      return DailyCareCount(
        day: day,
        completed: completedMap[day] ?? 0,
        skipped: skippedMap[day] ?? 0,
      );
    });
  }

  static CareStatsSummary summarize(
    List<CareLogRecord> logs, {
    DateTime? now,
    CareType? filterType,
  }) {
    final reference = now ?? DateTime.now();
    final today = PawDateUtils.dateOnly(reference);
    final scoped = filterType == null
        ? logs
        : logs.where((l) => l.careType == filterType).toList();

    var totalCompleted = 0;
    var totalSkipped = 0;
    var completedToday = 0;
    var completedLast7Days = 0;
    var completedLast30Days = 0;
    final countsByType = <CareType, int>{};

    for (final log in scoped) {
      if (log.wasSkipped) {
        totalSkipped += 1;
        continue;
      }
      totalCompleted += 1;
      countsByType[log.careType] = (countsByType[log.careType] ?? 0) + 1;

      final ageDays = PawDateUtils.daysBetween(log.performedAt, today);
      if (ageDays == 0) completedToday += 1;
      if (ageDays >= 0 && ageDays < 7) completedLast7Days += 1;
      if (ageDays >= 0 && ageDays < 30) completedLast30Days += 1;
    }

    return CareStatsSummary(
      totalCompleted: totalCompleted,
      totalSkipped: totalSkipped,
      completedToday: completedToday,
      completedLast7Days: completedLast7Days,
      completedLast30Days: completedLast30Days,
      currentStreakDays: ScheduleCalculator.computeStreak(scoped, now: today),
      longestStreakDays: computeLongestStreak(scoped),
      countsByType: countsByType,
      weeklySeries: weeklySeries(scoped, now: today),
    );
  }
}
