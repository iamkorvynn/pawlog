import '../models/pet_records.dart';

/// Direction of a pet's weight trend.
enum WeightTrendDirection {
  up,
  down,
  steady,
  none;

  String get label {
    switch (this) {
      case WeightTrendDirection.up:
        return 'Trending up';
      case WeightTrendDirection.down:
        return 'Trending down';
      case WeightTrendDirection.steady:
        return 'Steady';
      case WeightTrendDirection.none:
        return 'No trend yet';
    }
  }
}

/// Summary metrics computed over chronological weight entries (in kg).
class WeightTrendSummary {
  const WeightTrendSummary({
    required this.chronological,
    this.latestKg,
    this.previousKg,
    this.minKg,
    this.maxKg,
    this.deltaKg,
    this.deltaPercent,
    this.direction = WeightTrendDirection.none,
  });

  final List<WeightEntryRecord> chronological;
  final double? latestKg;
  final double? previousKg;
  final double? minKg;
  final double? maxKg;
  final double? deltaKg;
  final double? deltaPercent;
  final WeightTrendDirection direction;

  bool get hasData => chronological.isNotEmpty;
  bool get hasTrend => chronological.length >= 2;
}

/// Pure trend calculator for pet weight measurements.
abstract final class WeightTrends {
  static WeightTrendSummary summarize(List<WeightEntryRecord> entries) {
    if (entries.isEmpty) {
      return const WeightTrendSummary(chronological: []);
    }

    final sorted = [...entries]
      ..sort((a, b) {
        final cmp = a.recordedAt.compareTo(b.recordedAt);
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

    var minKg = sorted.first.weightKg;
    var maxKg = sorted.first.weightKg;
    for (final entry in sorted) {
      if (entry.weightKg < minKg) minKg = entry.weightKg;
      if (entry.weightKg > maxKg) maxKg = entry.weightKg;
    }

    final latest = sorted.last.weightKg;
    double? previous;
    double? delta;
    double? deltaPercent;
    var direction = WeightTrendDirection.none;

    if (sorted.length >= 2) {
      previous = sorted[sorted.length - 2].weightKg;
      delta = latest - previous;
      if (previous > 0) {
        deltaPercent = (delta / previous) * 100.0;
      }
      if (delta.abs() < 0.05) {
        direction = WeightTrendDirection.steady;
      } else if (delta > 0) {
        direction = WeightTrendDirection.up;
      } else {
        direction = WeightTrendDirection.down;
      }
    }

    return WeightTrendSummary(
      chronological: sorted,
      latestKg: latest,
      previousKg: previous,
      minKg: minKg,
      maxKg: maxKg,
      deltaKg: delta,
      deltaPercent: deltaPercent,
      direction: direction,
    );
  }
}
