import '../models/vet_visit.dart';

/// Monthly budget standing based on spending relative to a monthly limit.
enum BudgetStatus {
  under,
  nearLimit,
  over;

  String get label {
    switch (this) {
      case BudgetStatus.under:
        return 'Under budget';
      case BudgetStatus.nearLimit:
        return 'Near limit';
      case BudgetStatus.over:
        return 'Over budget';
    }
  }
}

/// Aggregated spending summary across general cost entries or vet visits.
class CostSummary {
  const CostSummary({
    required this.total,
    required this.count,
    required this.average,
    required this.byCategory,
    required this.largestAmount,
    required this.largestCategory,
  });

  final double total;
  final int count;
  final double average;
  final Map<String, double> byCategory;
  final double largestAmount;
  final String? largestCategory;
}

/// Pure expense aggregation, budgeting, and money formatting helpers.
abstract final class CostTracker {
  /// Fraction of [monthlyBudget] at or above which status becomes
  /// [BudgetStatus.nearLimit].
  static const double nearLimitThreshold = 0.8;

  static const Map<String, String> _currencySymbols = {
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'INR': '₹',
  };

  /// Summarizes general pet expense entries, ignoring non-finite amounts.
  static CostSummary summarizeCosts(List<CostEntryRecord> entries) {
    final items = <_CostItem>[];
    for (final entry in entries) {
      if (!entry.amount.isFinite) continue;
      final trimmed = entry.category.trim();
      final category = trimmed.isEmpty ? 'Uncategorized' : trimmed;
      items.add(_CostItem(category: category, amount: entry.amount));
    }
    return _buildSummary(items);
  }

  /// Summarizes completed veterinary appointments using
  /// [VetAppointmentRecord.effectiveCost].
  static CostSummary summarizeVetCosts(
    List<VetAppointmentRecord> appointments,
  ) {
    final items = <_CostItem>[];
    for (final appointment in appointments) {
      if (appointment.status != AppointmentStatus.completed) continue;
      final cost = appointment.effectiveCost;
      if (cost == null || !cost.isFinite) continue;
      items.add(_CostItem(category: appointment.visitType.label, amount: cost));
    }
    return _buildSummary(items);
  }

  /// Returns a map containing months `1..12` mapped to total spend in [year].
  static Map<int, double> monthlyTotals(
    List<CostEntryRecord> entries,
    int year,
  ) {
    final totals = <int, double>{
      for (var month = 1; month <= 12; month++) month: 0.0,
    };
    for (final entry in entries) {
      if (entry.spentAt.year != year || !entry.amount.isFinite) continue;
      final month = entry.spentAt.month;
      totals[month] = (totals[month] ?? 0.0) + entry.amount;
    }
    return Map.unmodifiable(totals);
  }

  /// Returns total spend recorded across [entries] in calendar [year].
  static double yearlyTotal(List<CostEntryRecord> entries, int year) {
    var total = 0.0;
    for (final entry in entries) {
      if (entry.spentAt.year != year || !entry.amount.isFinite) continue;
      total += entry.amount;
    }
    return total;
  }

  /// Averages spend across whole calendar months from the earliest entry
  /// through [now] inclusive, with a minimum denominator of `1` month.
  static double averageMonthlyCost(
    List<CostEntryRecord> entries,
    DateTime now,
  ) {
    var total = 0.0;
    DateTime? earliest;

    for (final entry in entries) {
      if (!entry.amount.isFinite) continue;
      total += entry.amount;
      final current = earliest;
      if (current == null || entry.spentAt.isBefore(current)) {
        earliest = entry.spentAt;
      }
    }

    if (earliest == null) return 0.0;

    final rawMonths =
        (now.year - earliest.year) * 12 + (now.month - earliest.month) + 1;
    final months = rawMonths < 1 ? 1 : rawMonths;
    return total / months;
  }

  /// Evaluates monthly spending against [monthlyBudget].
  ///
  /// Returns [BudgetStatus.nearLimit] at or above 80% of [monthlyBudget] up to
  /// 100% inclusive, and [BudgetStatus.over] strictly above [monthlyBudget].
  static BudgetStatus budgetStatus({
    required double spentThisMonth,
    required double monthlyBudget,
  }) {
    if (monthlyBudget <= 0) {
      return spentThisMonth > 0 ? BudgetStatus.over : BudgetStatus.under;
    }
    if (spentThisMonth > monthlyBudget) {
      return BudgetStatus.over;
    }
    if (spentThisMonth >= monthlyBudget * nearLimitThreshold) {
      return BudgetStatus.nearLimit;
    }
    return BudgetStatus.under;
  }

  /// Formats [amount] with 2 decimal places using a symbol for USD/EUR/GBP/INR
  /// or an uppercase currency code prefix for other currencies.
  static String formatMoney(double amount, String currencyCode) {
    final code = currencyCode.trim().toUpperCase();
    final absFormatted = amount.abs().toStringAsFixed(2);
    final sign = amount < 0 && absFormatted != '0.00' ? '-' : '';
    final symbol = _currencySymbols[code];
    if (symbol != null) {
      return '$sign$symbol$absFormatted';
    }
    if (code.isEmpty) {
      return '$sign$absFormatted';
    }
    return '$sign$code $absFormatted';
  }

  static CostSummary _buildSummary(List<_CostItem> items) {
    if (items.isEmpty) {
      return const CostSummary(
        total: 0.0,
        count: 0,
        average: 0.0,
        byCategory: <String, double>{},
        largestAmount: 0.0,
        largestCategory: null,
      );
    }

    var total = 0.0;
    final byCategory = <String, double>{};
    var largestAmount = items.first.amount;
    var largestCategory = items.first.category;

    for (final item in items) {
      total += item.amount;
      byCategory[item.category] = (byCategory[item.category] ?? 0.0) + item.amount;
      if (item.amount > largestAmount) {
        largestAmount = item.amount;
        largestCategory = item.category;
      }
    }

    return CostSummary(
      total: total,
      count: items.length,
      average: total / items.length,
      byCategory: Map.unmodifiable(byCategory),
      largestAmount: largestAmount,
      largestCategory: largestCategory,
    );
  }
}

class _CostItem {
  const _CostItem({required this.category, required this.amount});

  final String category;
  final double amount;
}
