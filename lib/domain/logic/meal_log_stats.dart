import '../models/feeding.dart';
import 'date_utils.dart';

/// Aggregated meal totals for a single calendar day.
class MealDaySummary {
  const MealDaySummary({
    required this.date,
    required this.mealCount,
    required this.totalGrams,
    this.totalKcal,
    required this.byType,
  });

  final DateTime date;
  final int mealCount;
  final double totalGrams;
  final double? totalKcal;
  final Map<MealType, int> byType;
}

/// Pure aggregation and streak analytics over logged meals.
abstract final class MealLogStats {
  /// Summarizes all meals recorded on the calendar day of [day].
  ///
  /// [MealDaySummary.totalKcal] is `null` when none of the day's meals have a
  /// known calorie density.
  static MealDaySummary summarizeDay(
    List<MealLogRecord> meals,
    DateTime day,
  ) {
    final target = PawDateUtils.dateOnly(day);
    final dayMeals = [
      for (final meal in meals)
        if (PawDateUtils.isSameDay(meal.fedAt, target)) meal,
    ];
    return _buildSummary(target, dayMeals);
  }

  /// Summarizes each calendar day with at least one meal inside `[start, end]`
  /// (inclusive), ordered chronologically.
  ///
  /// Returns an empty list when [end] precedes [start] or no meals match.
  static List<MealDaySummary> summarizeRange(
    List<MealLogRecord> meals,
    DateTime start,
    DateTime end,
  ) {
    final startDay = PawDateUtils.dateOnly(start);
    final endDay = PawDateUtils.dateOnly(end);
    if (endDay.isBefore(startDay)) return const <MealDaySummary>[];

    final grouped = <DateTime, List<MealLogRecord>>{};
    for (final meal in meals) {
      final day = PawDateUtils.dateOnly(meal.fedAt);
      if (day.isBefore(startDay) || day.isAfter(endDay)) continue;
      grouped.putIfAbsent(day, () => <MealLogRecord>[]).add(meal);
    }

    final sortedDays = grouped.keys.toList()..sort();
    return [
      for (final day in sortedDays) _buildSummary(day, grouped[day]!),
    ];
  }

  /// Computes average grams across [meals] divided by [days].
  ///
  /// Returns `0.0` when [meals] is empty or [days] is not positive.
  static double averageGramsPerDay(List<MealLogRecord> meals, int days) {
    if (meals.isEmpty || days <= 0) return 0.0;
    var totalGrams = 0.0;
    for (final meal in meals) {
      totalGrams += meal.grams;
    }
    return totalGrams / days;
  }

  /// Computes consecutive calendar days ending today (or yesterday if nothing
  /// has been logged today) with at least one recorded meal.
  static int feedingStreakDays(List<MealLogRecord> meals, DateTime now) {
    final fedDays = <DateTime>{
      for (final meal in meals) PawDateUtils.dateOnly(meal.fedAt),
    };
    if (fedDays.isEmpty) return 0;

    final today = PawDateUtils.dateOnly(now);
    final yesterday = PawDateUtils.addDays(today, -1);

    DateTime cursor;
    if (fedDays.contains(today)) {
      cursor = today;
    } else if (fedDays.contains(yesterday)) {
      cursor = yesterday;
    } else {
      return 0;
    }

    var streak = 0;
    while (fedDays.contains(cursor)) {
      streak += 1;
      cursor = PawDateUtils.addDays(cursor, -1);
    }
    return streak;
  }

  /// Returns the latest [MealLogRecord.fedAt] timestamp, or `null` if empty.
  static DateTime? lastFedAt(List<MealLogRecord> meals) {
    if (meals.isEmpty) return null;
    var latest = meals.first.fedAt;
    for (var i = 1; i < meals.length; i++) {
      final candidate = meals[i].fedAt;
      if (candidate.isAfter(latest)) {
        latest = candidate;
      }
    }
    return latest;
  }

  /// Returns elapsed hours from the latest meal until [now], or `null` when
  /// [meals] is empty. Clamps future meal timestamps to `0.0`.
  static double? hoursSinceLastMeal(List<MealLogRecord> meals, DateTime now) {
    final last = lastFedAt(meals);
    if (last == null) return null;
    final diffMicros = now.difference(last).inMicroseconds;
    if (diffMicros <= 0) return 0.0;
    return diffMicros / Duration.microsecondsPerHour;
  }

  static MealDaySummary _buildSummary(
    DateTime date,
    List<MealLogRecord> dayMeals,
  ) {
    var totalGrams = 0.0;
    var totalKcal = 0.0;
    var hasKcal = false;
    final byType = <MealType, int>{};

    for (final meal in dayMeals) {
      totalGrams += meal.grams;
      final kcal = meal.kcal;
      if (kcal != null) {
        totalKcal += kcal;
        hasKcal = true;
      }
      byType[meal.mealType] = (byType[meal.mealType] ?? 0) + 1;
    }

    return MealDaySummary(
      date: date,
      mealCount: dayMeals.length,
      totalGrams: totalGrams,
      totalKcal: hasKcal ? totalKcal : null,
      byType: Map.unmodifiable(byType),
    );
  }
}
