import '../models/grooming.dart';
import 'date_utils.dart';

/// Aggregated metrics across a collection of logged grooming sessions.
class GroomingSummary {
  const GroomingSummary({
    required this.totalSessions,
    required this.totalCost,
    required this.averageCost,
    required this.byService,
    this.lastGroomedAt,
    required this.sessionsThisYear,
  });

  final int totalSessions;
  final double totalCost;

  /// Average cost across sessions with a recorded cost (`0.0` when none are
  /// priced).
  final double averageCost;

  final Map<GroomingService, int> byService;
  final DateTime? lastGroomedAt;
  final int sessionsThisYear;
}

/// Pure aggregation, cost, frequency, and interval analytics for grooming logs.
abstract final class GroomingStats {
  /// Summarizes all sessions in [logs] relative to [now].
  static GroomingSummary summarize(
    List<GroomingLogRecord> logs,
    DateTime now,
  ) {
    if (logs.isEmpty) {
      return const GroomingSummary(
        totalSessions: 0,
        totalCost: 0.0,
        averageCost: 0.0,
        byService: <GroomingService, int>{},
        lastGroomedAt: null,
        sessionsThisYear: 0,
      );
    }

    var totalCost = 0.0;
    var pricedCount = 0;
    var sessionsThisYear = 0;
    DateTime latest = logs.first.groomedAt;
    final byService = <GroomingService, int>{};

    for (final log in logs) {
      final cost = log.cost;
      if (cost != null && cost.isFinite) {
        totalCost += cost;
        pricedCount += 1;
      }
      if (log.groomedAt.isAfter(latest)) {
        latest = log.groomedAt;
      }
      if (log.groomedAt.year == now.year) {
        sessionsThisYear += 1;
      }
      byService[log.service] = (byService[log.service] ?? 0) + 1;
    }

    return GroomingSummary(
      totalSessions: logs.length,
      totalCost: totalCost,
      averageCost: pricedCount == 0 ? 0.0 : totalCost / pricedCount,
      byService: Map.unmodifiable(byService),
      lastGroomedAt: latest,
      sessionsThisYear: sessionsThisYear,
    );
  }

  /// Sums recorded costs for sessions occurring on calendar days within
  /// `[start, end]` inclusive.
  ///
  /// Returns `0.0` when [end] precedes [start] or no priced sessions match.
  static double costInRange(
    List<GroomingLogRecord> logs,
    DateTime start,
    DateTime end,
  ) {
    final startDay = PawDateUtils.dateOnly(start);
    final endDay = PawDateUtils.dateOnly(end);
    if (endDay.isBefore(startDay)) return 0.0;

    var total = 0.0;
    for (final log in logs) {
      final cost = log.cost;
      if (cost == null || !cost.isFinite) continue;
      final day = PawDateUtils.dateOnly(log.groomedAt);
      if (day.isBefore(startDay) || day.isAfter(endDay)) continue;
      total += cost;
    }
    return total;
  }

  /// Returns the most frequently logged [GroomingService], or `null` when
  /// [logs] is empty. Ties break by [GroomingService.index].
  static GroomingService? mostFrequentService(List<GroomingLogRecord> logs) {
    if (logs.isEmpty) return null;

    final counts = <GroomingService, int>{};
    for (final log in logs) {
      counts[log.service] = (counts[log.service] ?? 0) + 1;
    }

    GroomingService? best;
    var bestCount = 0;
    for (final service in GroomingService.values) {
      final count = counts[service] ?? 0;
      if (count > bestCount) {
        bestCount = count;
        best = service;
      }
    }
    return best;
  }

  /// Computes the average calendar-day interval between consecutive logged
  /// sessions of [service], or `null` when fewer than 2 matching logs exist.
  static double? averageIntervalDays(
    List<GroomingLogRecord> logs,
    GroomingService service,
  ) {
    final matching = [
      for (final log in logs)
        if (log.service == service) log,
    ];
    if (matching.length < 2) return null;

    matching.sort((a, b) => a.groomedAt.compareTo(b.groomedAt));

    var totalDays = 0;
    for (var i = 1; i < matching.length; i++) {
      totalDays += PawDateUtils.daysBetween(
        matching[i - 1].groomedAt,
        matching[i].groomedAt,
      );
    }
    return totalDays / (matching.length - 1);
  }
}
