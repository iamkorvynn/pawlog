import '../models/body_condition.dart';
import '../models/pet_records.dart';

/// Summary statistics over a pet's body condition score entries.
class BodyConditionSummary {
  const BodyConditionSummary({
    required this.count,
    this.latest,
    this.average,
    required this.trend,
    required this.needsAttention,
  });

  final int count;
  final BodyCondition? latest;
  final double? average;
  final int trend;
  final bool needsAttention;

  bool get hasData => count > 0;
}

/// Overall span summary across chronological weight measurements (in kg).
///
/// Unlike `WeightTrendSummary`, which compares the last two entries, this
/// summarizes the full change from the earliest entry to the latest entry.
class WeightChangeSummary {
  const WeightChangeSummary({
    required this.count,
    this.firstKg,
    this.lastKg,
    this.deltaKg,
    this.deltaPercent,
    this.minKg,
    this.maxKg,
  });

  final int count;
  final double? firstKg;
  final double? lastKg;
  final double? deltaKg;
  final double? deltaPercent;
  final double? minKg;
  final double? maxKg;

  bool get hasData => count > 0;
}

/// Pure trend and summary helpers for body condition and weight-span history.
abstract final class BodyConditionTrends {
  /// Returns the chronologically latest body condition score, or `null`.
  static BodyCondition? latestScore(List<BodyConditionEntry> entries) {
    if (entries.isEmpty) return null;
    return _sortEntries(entries).last.score;
  }

  /// Returns `latest.score - earliest.score`, or `0` when fewer than 2 entries.
  static int scoreTrend(List<BodyConditionEntry> entries) {
    if (entries.length < 2) return 0;
    final sorted = _sortEntries(entries);
    return sorted.last.score.score - sorted.first.score.score;
  }

  /// Returns the arithmetic mean numeric score (`1..9`), or `null` if empty.
  static double? averageScore(List<BodyConditionEntry> entries) {
    if (entries.isEmpty) return null;
    var total = 0;
    for (final entry in entries) {
      total += entry.score.score;
    }
    return total / entries.length;
  }

  /// Counts distinct calendar days whose latest recorded score is ideal.
  static int daysAtIdeal(List<BodyConditionEntry> entries) {
    if (entries.isEmpty) return 0;
    final sorted = _sortEntries(entries);
    final byDay = <DateTime, BodyCondition>{};
    for (final entry in sorted) {
      final dt = entry.recordedAt;
      byDay[DateTime.utc(dt.year, dt.month, dt.day)] = entry.score;
    }
    var count = 0;
    for (final score in byDay.values) {
      if (score.isIdeal) count += 1;
    }
    return count;
  }

  /// Computes a [BodyConditionSummary] over [entries].
  static BodyConditionSummary summarize(List<BodyConditionEntry> entries) {
    if (entries.isEmpty) {
      return const BodyConditionSummary(
        count: 0,
        trend: 0,
        needsAttention: false,
      );
    }

    final sorted = _sortEntries(entries);
    final latest = sorted.last.score;
    var total = 0;
    for (final entry in sorted) {
      total += entry.score.score;
    }
    final trend = sorted.length < 2
        ? 0
        : latest.score - sorted.first.score.score;

    return BodyConditionSummary(
      count: sorted.length,
      latest: latest,
      average: total / sorted.length,
      trend: trend,
      needsAttention: latest.needsAttention,
    );
  }

  /// Computes overall change from earliest to latest entry in [entries].
  ///
  /// Returns `count: 0` with all nullable metrics set to `null` when empty.
  /// For a single entry, `deltaKg` is `0.0` and `deltaPercent` is `0.0` when
  /// `firstKg > 0`.
  static WeightChangeSummary weightChangeSummary(
    List<WeightEntryRecord> entries,
  ) {
    if (entries.isEmpty) {
      return const WeightChangeSummary(count: 0);
    }

    final sorted = [...entries]
      ..sort((a, b) {
        final cmp = a.recordedAt.compareTo(b.recordedAt);
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

    final firstKg = sorted.first.weightKg;
    final lastKg = sorted.last.weightKg;
    var minKg = firstKg;
    var maxKg = firstKg;

    for (final entry in sorted) {
      if (entry.weightKg < minKg) minKg = entry.weightKg;
      if (entry.weightKg > maxKg) maxKg = entry.weightKg;
    }

    final deltaKg = lastKg - firstKg;
    final deltaPercent = firstKg > 0 ? (deltaKg / firstKg) * 100.0 : null;

    return WeightChangeSummary(
      count: sorted.length,
      firstKg: firstKg,
      lastKg: lastKg,
      deltaKg: deltaKg,
      deltaPercent: deltaPercent,
      minKg: minKg,
      maxKg: maxKg,
    );
  }

  static List<BodyConditionEntry> _sortEntries(
    List<BodyConditionEntry> entries,
  ) {
    return [...entries]
      ..sort((a, b) {
        final cmp = a.recordedAt.compareTo(b.recordedAt);
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });
  }
}
