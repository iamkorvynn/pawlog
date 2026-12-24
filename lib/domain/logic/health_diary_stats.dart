import '../models/health_diary.dart';
import 'date_utils.dart';

/// Aggregated tracking metrics across a collection of health diary entries.
class HealthSummary {
  const HealthSummary({
    required this.totalEntries,
    required this.last7Days,
    required this.last30Days,
    this.mostCommonSymptom,
    required this.averageSeverity,
    required this.vetContactedCount,
    required this.currentStreakDaysWithoutSymptoms,
  });

  final int totalEntries;

  /// Count of entries on calendar days `[now - 6 days, now]` inclusive.
  final int last7Days;

  /// Count of entries on calendar days `[now - 29 days, now]` inclusive.
  final int last30Days;

  /// Most frequently logged [SymptomType], or `null` when empty.
  final SymptomType? mostCommonSymptom;

  /// Mean [Severity.level] across all entries (`0.0` when empty).
  final double averageSeverity;

  /// Count of entries where [SymptomEntryRecord.vetContacted] is `true`.
  final int vetContactedCount;

  /// Whole calendar days since the latest entry on or before [now] (`0` when
  /// empty, when an entry occurred on [now], or when only future entries
  /// exist).
  final int currentStreakDaysWithoutSymptoms;
}

/// Pure aggregation, trend, and streak analytics for health diary entries.
abstract final class HealthDiaryStats {
  /// Summarizes all entries in [entries] relative to [now].
  static HealthSummary summarize(
    List<SymptomEntryRecord> entries,
    DateTime now,
  ) {
    if (entries.isEmpty) {
      return const HealthSummary(
        totalEntries: 0,
        last7Days: 0,
        last30Days: 0,
        mostCommonSymptom: null,
        averageSeverity: 0.0,
        vetContactedCount: 0,
        currentStreakDaysWithoutSymptoms: 0,
      );
    }

    var last7Days = 0;
    var last30Days = 0;
    var totalSeverity = 0;
    var vetContactedCount = 0;
    DateTime? latestOnOrBeforeToday;

    for (final entry in entries) {
      final daysAgo = PawDateUtils.daysBetween(entry.observedAt, now);
      if (daysAgo >= 0 && daysAgo < 7) {
        last7Days += 1;
      }
      if (daysAgo >= 0 && daysAgo < 30) {
        last30Days += 1;
      }
      if (daysAgo >= 0) {
        if (latestOnOrBeforeToday == null ||
            entry.observedAt.isAfter(latestOnOrBeforeToday)) {
          latestOnOrBeforeToday = entry.observedAt;
        }
      }
      totalSeverity += entry.severity.level;
      if (entry.vetContacted) {
        vetContactedCount += 1;
      }
    }

    final frequency = symptomFrequency(entries);
    SymptomType? mostCommon;
    var bestCount = 0;
    for (final type in SymptomType.values) {
      final count = frequency[type] ?? 0;
      if (count > bestCount) {
        bestCount = count;
        mostCommon = type;
      }
    }

    final streakDays = latestOnOrBeforeToday == null
        ? 0
        : PawDateUtils.daysBetween(latestOnOrBeforeToday, now);

    return HealthSummary(
      totalEntries: entries.length,
      last7Days: last7Days,
      last30Days: last30Days,
      mostCommonSymptom: mostCommon,
      averageSeverity: totalSeverity / entries.length,
      vetContactedCount: vetContactedCount,
      currentStreakDaysWithoutSymptoms: streakDays,
    );
  }

  /// Returns entries whose calendar day falls within `[start, end]` inclusive,
  /// sorted chronologically by [SymptomEntryRecord.observedAt] (ties by `id`).
  ///
  /// Returns an empty list when [end] precedes [start] or no entries match.
  static List<SymptomEntryRecord> entriesInRange(
    List<SymptomEntryRecord> entries,
    DateTime start,
    DateTime end,
  ) {
    final startDay = PawDateUtils.dateOnly(start);
    final endDay = PawDateUtils.dateOnly(end);
    if (endDay.isBefore(startDay)) return const <SymptomEntryRecord>[];

    final matches = [
      for (final entry in entries)
        if (!PawDateUtils.dateOnly(entry.observedAt).isBefore(startDay) &&
            !PawDateUtils.dateOnly(entry.observedAt).isAfter(endDay))
          entry,
    ];
    matches.sort((a, b) {
      final timeCompare = a.observedAt.compareTo(b.observedAt);
      if (timeCompare != 0) return timeCompare;
      return a.id.compareTo(b.id);
    });
    return matches;
  }

  /// Returns an unmodifiable count map of each logged [SymptomType].
  static Map<SymptomType, int> symptomFrequency(
    List<SymptomEntryRecord> entries,
  ) {
    final counts = <SymptomType, int>{};
    for (final entry in entries) {
      counts[entry.symptom] = (counts[entry.symptom] ?? 0) + 1;
    }
    return Map.unmodifiable(counts);
  }

  /// Computes the difference between average severity in the last 7 calendar
  /// days (`daysAgo` in `0..6`) and the prior 7 calendar days (`daysAgo` in
  /// `7..13`) relative to [now].
  ///
  /// An empty window contributes an average of `0.0`.
  static double severityTrend(
    List<SymptomEntryRecord> entries,
    DateTime now,
  ) {
    var recentSum = 0;
    var recentCount = 0;
    var priorSum = 0;
    var priorCount = 0;

    for (final entry in entries) {
      final daysAgo = PawDateUtils.daysBetween(entry.observedAt, now);
      if (daysAgo >= 0 && daysAgo < 7) {
        recentSum += entry.severity.level;
        recentCount += 1;
      } else if (daysAgo >= 7 && daysAgo < 14) {
        priorSum += entry.severity.level;
        priorCount += 1;
      }
    }

    final recentAvg = recentCount == 0 ? 0.0 : recentSum / recentCount;
    final priorAvg = priorCount == 0 ? 0.0 : priorSum / priorCount;
    return recentAvg - priorAvg;
  }

  /// Returns symptoms recorded at least [minCount] times, ordered by count
  /// descending and then by [SymptomType.index].
  ///
  /// Returns an empty list when [entries] is empty or [minCount] is less than
  /// `1`.
  static List<SymptomType> recurringSymptoms(
    List<SymptomEntryRecord> entries, {
    int minCount = 3,
  }) {
    if (entries.isEmpty || minCount < 1) return const <SymptomType>[];

    final counts = symptomFrequency(entries);
    final recurring = [
      for (final type in SymptomType.values)
        if ((counts[type] ?? 0) >= minCount) type,
    ];
    recurring.sort((a, b) {
      final countCompare = counts[b]!.compareTo(counts[a]!);
      if (countCompare != 0) return countCompare;
      return a.index.compareTo(b.index);
    });
    return recurring;
  }

  /// Returns calendar days elapsed since the latest entry in [entries] relative
  /// to [now], or `null` when [entries] is empty. Clamps future entries to `0`.
  static int? daysSinceLastEntry(
    List<SymptomEntryRecord> entries,
    DateTime now,
  ) {
    if (entries.isEmpty) return null;

    var latest = entries.first.observedAt;
    for (var i = 1; i < entries.length; i++) {
      final candidate = entries[i].observedAt;
      if (candidate.isAfter(latest)) {
        latest = candidate;
      }
    }

    final diff = PawDateUtils.daysBetween(latest, now);
    return diff < 0 ? 0 : diff;
  }
}
