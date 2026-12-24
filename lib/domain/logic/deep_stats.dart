import '../models/care_type.dart';
import '../models/pet_records.dart';
import '../models/walk.dart';
import 'date_utils.dart';
import 'stats_calculator.dart';

/// Aggregated adherence metrics for care logs within a rolling window.
class AdherenceSummary {
  const AdherenceSummary({
    required this.scheduled,
    required this.completed,
    required this.skipped,
    required this.adherenceRatio,
    required this.bestStreakDays,
  });

  final int scheduled;
  final int completed;
  final int skipped;
  final double adherenceRatio;
  final int bestStreakDays;
}

/// Aggregated walk activity metrics within a rolling window.
class ActivitySummary {
  const ActivitySummary({
    required this.totalWalkKm,
    required this.totalWalkMinutes,
    required this.walkCount,
    required this.averageKmPerWeek,
  });

  final double totalWalkKm;
  final int totalWalkMinutes;
  final int walkCount;
  final double averageKmPerWeek;
}

/// Deeper care adherence, timing, and activity analytics over domain records.
abstract final class DeepStats {
  /// Summarizes completed vs. skipped care logs inside the inclusive rolling
  /// window of [windowDays] calendar days ending on [now].
  static AdherenceSummary careAdherence(
    List<CareLogRecord> logs, {
    DateTime? now,
    int windowDays = 30,
  }) {
    if (windowDays <= 0 || logs.isEmpty) {
      return const AdherenceSummary(
        scheduled: 0,
        completed: 0,
        skipped: 0,
        adherenceRatio: 0.0,
        bestStreakDays: 0,
      );
    }

    final today = PawDateUtils.dateOnly(now ?? DateTime.now());
    final inWindow = _logsInWindow(logs, today, windowDays);
    if (inWindow.isEmpty) {
      return const AdherenceSummary(
        scheduled: 0,
        completed: 0,
        skipped: 0,
        adherenceRatio: 0.0,
        bestStreakDays: 0,
      );
    }

    var completed = 0;
    var skipped = 0;
    for (final log in inWindow) {
      if (log.wasSkipped) {
        skipped += 1;
      } else {
        completed += 1;
      }
    }

    final scheduled = completed + skipped;
    return AdherenceSummary(
      scheduled: scheduled,
      completed: completed,
      skipped: skipped,
      adherenceRatio: scheduled == 0 ? 0.0 : completed / scheduled,
      bestStreakDays: StatsCalculator.computeLongestStreak(inWindow),
    );
  }

  /// Computes adherence ratio (`completed / (completed + skipped)`) per
  /// [CareType] for logs inside the inclusive rolling [windowDays] window
  /// ending on [now]. Only types with at least one log in the window appear.
  static Map<CareType, double> adherenceByType(
    List<CareLogRecord> logs,
    DateTime now, {
    int windowDays = 30,
  }) {
    if (windowDays <= 0 || logs.isEmpty) {
      return <CareType, double>{};
    }

    final today = PawDateUtils.dateOnly(now);
    final inWindow = _logsInWindow(logs, today, windowDays);
    final completedCounts = <CareType, int>{};
    final totalCounts = <CareType, int>{};

    for (final log in inWindow) {
      final type = log.careType;
      totalCounts[type] = (totalCounts[type] ?? 0) + 1;
      if (!log.wasSkipped) {
        completedCounts[type] = (completedCounts[type] ?? 0) + 1;
      }
    }

    final ratios = <CareType, double>{};
    for (final entry in totalCounts.entries) {
      final completed = completedCounts[entry.key] ?? 0;
      ratios[entry.key] = completed / entry.value;
    }
    return ratios;
  }

  /// Summarizes walks inside the inclusive rolling [windowDays] calendar
  /// window ending on [now].
  static ActivitySummary activitySummary(
    List<WalkLogRecord> walks,
    DateTime now, {
    int windowDays = 30,
  }) {
    if (windowDays <= 0 || walks.isEmpty) {
      return const ActivitySummary(
        totalWalkKm: 0.0,
        totalWalkMinutes: 0,
        walkCount: 0,
        averageKmPerWeek: 0.0,
      );
    }

    final today = PawDateUtils.dateOnly(now);
    var totalWalkKm = 0.0;
    var totalWalkMinutes = 0;
    var walkCount = 0;

    for (final walk in walks) {
      final ageDays = PawDateUtils.daysBetween(walk.startedAt, today);
      if (ageDays < 0 || ageDays >= windowDays) continue;
      totalWalkKm += walk.distanceKm;
      totalWalkMinutes += walk.durationMinutes;
      walkCount += 1;
    }

    if (walkCount == 0) {
      return const ActivitySummary(
        totalWalkKm: 0.0,
        totalWalkMinutes: 0,
        walkCount: 0,
        averageKmPerWeek: 0.0,
      );
    }

    final weeks = windowDays / 7.0;
    return ActivitySummary(
      totalWalkKm: totalWalkKm,
      totalWalkMinutes: totalWalkMinutes,
      walkCount: walkCount,
      averageKmPerWeek: totalWalkKm / weeks,
    );
  }

  /// Counts completed (non-skipped) care logs by ISO weekday (`1` = Monday
  /// through `7` = Sunday). All seven keys are always present.
  static Map<int, int> completionByWeekday(List<CareLogRecord> logs) {
    final counts = <int, int>{
      for (var day = DateTime.monday; day <= DateTime.sunday; day++) day: 0,
    };

    for (final log in logs) {
      if (log.wasSkipped) continue;
      final weekday = log.performedAt.weekday;
      counts[weekday] = (counts[weekday] ?? 0) + 1;
    }
    return counts;
  }

  /// Returns the hour of day (`0..23`) with the most completed care logs, or
  /// `null` when there are no completed logs. Ties resolve to the earliest hour.
  static int? busiestHour(List<CareLogRecord> logs) {
    final counts = <int, int>{};
    for (final log in logs) {
      if (log.wasSkipped) continue;
      final hour = log.performedAt.hour;
      counts[hour] = (counts[hour] ?? 0) + 1;
    }
    if (counts.isEmpty) return null;

    var bestHour = 0;
    var bestCount = -1;
    for (var hour = 0; hour < 24; hour++) {
      final count = counts[hour] ?? 0;
      if (count > bestCount) {
        bestCount = count;
        bestHour = hour;
      }
    }
    return bestHour;
  }

  /// Counts completed (non-skipped) care logs per calendar month (`1..12`) for
  /// [year]. All twelve month keys are always present.
  static Map<int, int> monthlyCompletion(List<CareLogRecord> logs, int year) {
    final counts = <int, int>{
      for (var month = 1; month <= 12; month++) month: 0,
    };

    for (final log in logs) {
      if (log.wasSkipped) continue;
      if (log.performedAt.year != year) continue;
      final month = log.performedAt.month;
      counts[month] = (counts[month] ?? 0) + 1;
    }
    return counts;
  }

  static List<CareLogRecord> _logsInWindow(
    List<CareLogRecord> logs,
    DateTime today,
    int windowDays,
  ) {
    return [
      for (final log in logs)
        if (_isWithinWindow(log.performedAt, today, windowDays)) log,
    ];
  }

  static bool _isWithinWindow(
    DateTime timestamp,
    DateTime today,
    int windowDays,
  ) {
    final ageDays = PawDateUtils.daysBetween(timestamp, today);
    return ageDays >= 0 && ageDays < windowDays;
  }
}
