import '../models/training.dart';
import 'date_utils.dart';

/// Aggregated metrics across a collection of logged training sessions.
class TrainingSummary {
  const TrainingSummary({
    required this.totalSessions,
    required this.totalMinutes,
    required this.averageSuccessRate,
    required this.milestoneCount,
    required this.sessionsThisWeek,
    required this.currentStreakDays,
    required this.byCategory,
  });

  final int totalSessions;
  final int totalMinutes;

  /// Mean success ratio (`0.0..1.0`) across entries with finite success rates.
  final double averageSuccessRate;

  final int milestoneCount;
  final int sessionsThisWeek;
  final int currentStreakDays;
  final Map<TrainingCategory, int> byCategory;
}

/// Per-skill training history and suggested proficiency level.
class SkillProgress {
  const SkillProgress({
    required this.skill,
    required this.sessions,
    required this.averageSuccessRate,
    required this.bestSuccessRate,
    this.lastTrainedAt,
    required this.suggestedLevel,
  });

  final String skill;
  final int sessions;
  final double averageSuccessRate;
  final double bestSuccessRate;
  final DateTime? lastTrainedAt;
  final SkillLevel suggestedLevel;
}

/// Pure aggregation, streak, milestone, and skill-progress analytics for
/// training entries.
abstract final class TrainingStats {
  /// Summarizes all records in [entries] relative to [now].
  ///
  /// [TrainingSummary.sessionsThisWeek] counts sessions falling in the
  /// Monday–Sunday calendar week containing [now].
  /// [TrainingSummary.currentStreakDays] counts consecutive calendar days
  /// ending today (or yesterday if nothing was logged today).
  static TrainingSummary summarize(
    List<TrainingEntryRecord> entries,
    DateTime now,
  ) {
    if (entries.isEmpty) {
      return const TrainingSummary(
        totalSessions: 0,
        totalMinutes: 0,
        averageSuccessRate: 0.0,
        milestoneCount: 0,
        sessionsThisWeek: 0,
        currentStreakDays: 0,
        byCategory: <TrainingCategory, int>{},
      );
    }

    final weekStart = PawDateUtils.startOfWeek(now);
    final weekEnd = PawDateUtils.addDays(weekStart, 6);

    var totalMinutes = 0;
    var rateSum = 0.0;
    var rateCount = 0;
    var milestoneCount = 0;
    var sessionsThisWeek = 0;
    final trainingDays = <DateTime>{};
    final byCategory = <TrainingCategory, int>{};

    for (final entry in entries) {
      totalMinutes += entry.durationMinutes;
      if (entry.successRate.isFinite) {
        rateSum += entry.successRate;
        rateCount += 1;
      }
      if (entry.isMilestone) {
        milestoneCount += 1;
      }

      final day = PawDateUtils.dateOnly(entry.trainedAt);
      trainingDays.add(day);
      if (!day.isBefore(weekStart) && !day.isAfter(weekEnd)) {
        sessionsThisWeek += 1;
      }

      byCategory[entry.category] = (byCategory[entry.category] ?? 0) + 1;
    }

    return TrainingSummary(
      totalSessions: entries.length,
      totalMinutes: totalMinutes,
      averageSuccessRate: rateCount == 0 ? 0.0 : rateSum / rateCount,
      milestoneCount: milestoneCount,
      sessionsThisWeek: sessionsThisWeek,
      currentStreakDays: _currentStreakDays(trainingDays, now),
      byCategory: Map.unmodifiable(byCategory),
    );
  }

  /// Computes proficiency statistics and a suggested [SkillLevel] for [skill].
  ///
  /// Skill matching is trimmed and case-insensitive.
  static SkillProgress skillProgress(
    List<TrainingEntryRecord> entries,
    String skill,
  ) {
    final displaySkill = skill.trim();
    final target = displaySkill.toLowerCase();
    if (target.isEmpty) {
      return SkillProgress(
        skill: displaySkill,
        sessions: 0,
        averageSuccessRate: 0.0,
        bestSuccessRate: 0.0,
        lastTrainedAt: null,
        suggestedLevel: SkillLevel.beginner,
      );
    }

    var sessions = 0;
    var rateSum = 0.0;
    var rateCount = 0;
    var bestRate = 0.0;
    DateTime? latest;

    for (final entry in entries) {
      if (entry.skill.trim().toLowerCase() != target) continue;
      sessions += 1;
      if (entry.successRate.isFinite) {
        rateSum += entry.successRate;
        rateCount += 1;
        if (rateCount == 1 || entry.successRate > bestRate) {
          bestRate = entry.successRate;
        }
      }
      if (latest == null || entry.trainedAt.isAfter(latest)) {
        latest = entry.trainedAt;
      }
    }

    if (sessions == 0) {
      return SkillProgress(
        skill: displaySkill,
        sessions: 0,
        averageSuccessRate: 0.0,
        bestSuccessRate: 0.0,
        lastTrainedAt: null,
        suggestedLevel: SkillLevel.beginner,
      );
    }

    final avgRate = rateCount == 0 ? 0.0 : rateSum / rateCount;
    return SkillProgress(
      skill: displaySkill,
      sessions: sessions,
      averageSuccessRate: avgRate,
      bestSuccessRate: bestRate,
      lastTrainedAt: latest,
      suggestedLevel: _suggestLevel(avgRate, sessions),
    );
  }

  /// Returns entries marked as milestones, sorted most recent first (ties
  /// broken by higher [TrainingEntryRecord.id] first).
  static List<TrainingEntryRecord> milestones(
    List<TrainingEntryRecord> entries,
  ) {
    final result = [
      for (final entry in entries)
        if (entry.isMilestone) entry,
    ];
    result.sort((a, b) {
      final cmp = b.trainedAt.compareTo(a.trainedAt);
      if (cmp != 0) return cmp;
      return b.id.compareTo(a.id);
    });
    return result;
  }

  /// Sums [TrainingEntryRecord.durationMinutes] for entries occurring on
  /// calendar days within `[start, end]` inclusive.
  ///
  /// Returns `0` when [end] precedes [start] or no entries match.
  static int minutesInRange(
    List<TrainingEntryRecord> entries,
    DateTime start,
    DateTime end,
  ) {
    final startDay = PawDateUtils.dateOnly(start);
    final endDay = PawDateUtils.dateOnly(end);
    if (endDay.isBefore(startDay)) return 0;

    var total = 0;
    for (final entry in entries) {
      final day = PawDateUtils.dateOnly(entry.trainedAt);
      if (day.isBefore(startDay) || day.isAfter(endDay)) continue;
      total += entry.durationMinutes;
    }
    return total;
  }

  /// Returns the most frequently practised skill name, or `null` when
  /// [entries] has no non-blank skills.
  ///
  /// Grouping is trimmed and case-insensitive; ties break alphabetically by
  /// normalized skill name.
  static String? mostPractisedSkill(List<TrainingEntryRecord> entries) {
    if (entries.isEmpty) return null;

    final counts = <String, int>{};
    final displayNames = <String, String>{};

    for (final entry in entries) {
      final trimmed = entry.skill.trim();
      if (trimmed.isEmpty) continue;
      final key = trimmed.toLowerCase();
      displayNames.putIfAbsent(key, () => trimmed);
      counts[key] = (counts[key] ?? 0) + 1;
    }

    if (counts.isEmpty) return null;

    String? bestKey;
    var bestCount = 0;
    for (final item in counts.entries) {
      if (bestKey == null ||
          item.value > bestCount ||
          (item.value == bestCount && item.key.compareTo(bestKey) < 0)) {
        bestKey = item.key;
        bestCount = item.value;
      }
    }
    return displayNames[bestKey];
  }

  static int _currentStreakDays(Set<DateTime> trainingDays, DateTime now) {
    if (trainingDays.isEmpty) return 0;

    final today = PawDateUtils.dateOnly(now);
    final yesterday = PawDateUtils.addDays(today, -1);

    DateTime cursor;
    if (trainingDays.contains(today)) {
      cursor = today;
    } else if (trainingDays.contains(yesterday)) {
      cursor = yesterday;
    } else {
      return 0;
    }

    var streak = 0;
    while (trainingDays.contains(cursor)) {
      streak += 1;
      cursor = PawDateUtils.addDays(cursor, -1);
    }
    return streak;
  }

  static SkillLevel _suggestLevel(double averageSuccessRate, int sessions) {
    if (sessions >= 10 && averageSuccessRate >= 0.90) {
      return SkillLevel.mastered;
    }
    if (sessions >= 5 && averageSuccessRate >= 0.75) {
      return SkillLevel.reliable;
    }
    if (sessions >= 2 && averageSuccessRate >= 0.45) {
      return SkillLevel.learning;
    }
    return SkillLevel.beginner;
  }
}
