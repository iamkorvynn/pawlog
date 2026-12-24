import '../models/grooming.dart';
import 'date_utils.dart';

/// Due urgency status for a recurring grooming plan.
enum GroomingDueStatus {
  overdue,
  dueToday,
  dueSoon,
  scheduled;

  String get label {
    switch (this) {
      case GroomingDueStatus.overdue:
        return 'Overdue';
      case GroomingDueStatus.dueToday:
        return 'Due today';
      case GroomingDueStatus.dueSoon:
        return 'Due soon';
      case GroomingDueStatus.scheduled:
        return 'Scheduled';
    }
  }
}

/// Pure grooming interval, due-date, plan-sorting, and seasonal care helper.
abstract final class GroomingPlanner {
  static const int defaultDueSoonWindowDays = 7;

  /// Returns the recommended interval in days for [service] and [coatType],
  /// rounded to the nearest whole day with a minimum of `1`.
  static int recommendedIntervalDays({
    required GroomingService service,
    required CoatType coatType,
  }) {
    final rounded = (service.defaultIntervalDays * coatType.intervalFactor).round();
    return rounded < 1 ? 1 : rounded;
  }

  /// Returns the next due calendar date after [lastGroomedAt] (DST-safe).
  ///
  /// Uses [customIntervalDays] when provided; otherwise computes the interval
  /// with [recommendedIntervalDays]. Throws [ArgumentError] when
  /// [customIntervalDays] is not positive.
  static DateTime nextDue({
    required DateTime lastGroomedAt,
    required GroomingService service,
    required CoatType coatType,
    int? customIntervalDays,
  }) {
    final int intervalDays;
    if (customIntervalDays != null) {
      if (customIntervalDays <= 0) {
        throw ArgumentError.value(
          customIntervalDays,
          'customIntervalDays',
          'Must be greater than 0.',
        );
      }
      intervalDays = customIntervalDays;
    } else {
      intervalDays = recommendedIntervalDays(
        service: service,
        coatType: coatType,
      );
    }
    return PawDateUtils.addDays(lastGroomedAt, intervalDays);
  }

  /// Calendar-day delta from [now] to [plan.nextDueAt].
  ///
  /// Negative values indicate overdue days, `0` indicates due today, and
  /// positive values indicate days remaining.
  static int daysUntilDue({
    required GroomingPlanRecord plan,
    required DateTime now,
  }) {
    return PawDateUtils.daysBetween(now, plan.nextDueAt);
  }

  /// Evaluates the [GroomingDueStatus] for [plan] relative to [now].
  ///
  /// Throws [ArgumentError] when [dueSoonWindowDays] is negative.
  static GroomingDueStatus dueStatus({
    required GroomingPlanRecord plan,
    required DateTime now,
    int dueSoonWindowDays = defaultDueSoonWindowDays,
  }) {
    if (dueSoonWindowDays < 0) {
      throw ArgumentError.value(
        dueSoonWindowDays,
        'dueSoonWindowDays',
        'Must be non-negative.',
      );
    }
    final delta = daysUntilDue(plan: plan, now: now);
    if (delta < 0) return GroomingDueStatus.overdue;
    if (delta == 0) return GroomingDueStatus.dueToday;
    if (delta <= dueSoonWindowDays) return GroomingDueStatus.dueSoon;
    return GroomingDueStatus.scheduled;
  }

  /// Returns active plans due today or later, sorted soonest due first (then
  /// by [GroomingPlanRecord.id]).
  static List<GroomingPlanRecord> upcomingPlans(
    List<GroomingPlanRecord> plans,
    DateTime now,
  ) {
    final result = [
      for (final plan in plans)
        if (plan.isActive && daysUntilDue(plan: plan, now: now) >= 0) plan,
    ];
    result.sort((a, b) {
      final cmp = daysUntilDue(plan: a, now: now)
          .compareTo(daysUntilDue(plan: b, now: now));
      if (cmp != 0) return cmp;
      return a.id.compareTo(b.id);
    });
    return result;
  }

  /// Returns active plans past due on [now], sorted most overdue first (then
  /// by [GroomingPlanRecord.id]).
  static List<GroomingPlanRecord> overduePlans(
    List<GroomingPlanRecord> plans,
    DateTime now,
  ) {
    final result = [
      for (final plan in plans)
        if (plan.isOverdueOn(now)) plan,
    ];
    result.sort((a, b) {
      final cmp = daysUntilDue(plan: a, now: now)
          .compareTo(daysUntilDue(plan: b, now: now));
      if (cmp != 0) return cmp;
      return a.id.compareTo(b.id);
    });
    return result;
  }

  /// Returns a general seasonal grooming tip for [coatType] and calendar
  /// [month] (`1..12`, Northern Hemisphere seasons).
  ///
  /// Throws [ArgumentError] when [month] is outside `1..12`.
  static String seasonalTip({
    required CoatType coatType,
    required int month,
  }) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(
        month,
        'month',
        'Must be between 1 and 12.',
      );
    }

    // Winter: Dec-Feb (12, 1, 2)
    if (month == 12 || month <= 2) {
      switch (coatType) {
        case CoatType.short:
          return 'Winter: wipe salt and grit from paws after walks and use a gentle moisturizing shampoo sparingly.';
        case CoatType.medium:
          return 'Winter: dry the coat thoroughly after wet outings and watch for dry skin from indoor heating.';
        case CoatType.long:
          return 'Winter: trim excess fur between paw pads to prevent ice balls and brush out winter tangles regularly.';
        case CoatType.doubleCoat:
          return 'Winter: brush weekly to preserve loft in the undercoat and avoid shaving the insulating layer.';
        case CoatType.curly:
          return 'Winter: check under coats and harnesses for friction mats and keep curls brushed and dry.';
        case CoatType.hairless:
          return 'Winter: bathe less frequently with mild cleanser and apply pet-safe moisturizer to protect exposed skin.';
      }
    }

    // Spring: Mar-May (3, 4, 5)
    if (month <= 5) {
      switch (coatType) {
        case CoatType.short:
          return 'Spring: use a rubber curry brush weekly to clear shedding hairs and inspect skin for ticks.';
        case CoatType.medium:
          return 'Spring: increase brushing during seasonal shedding and rinse pollen from paws after outdoor play.';
        case CoatType.long:
          return 'Spring: detangle daily to stop shedding hair and burrs from forming mats and check ears for pollen.';
        case CoatType.doubleCoat:
          return 'Spring: start frequent de-shedding sessions to remove loose undercoat and improve airflow.';
        case CoatType.curly:
          return 'Spring: schedule a tidy trim around paws and eyes and rinse mud and pollen from curls after walks.';
        case CoatType.hairless:
          return 'Spring: wash skin gently to remove seasonal pollen and monitor for mild sun exposure on bright days.';
      }
    }

    // Summer: Jun-Aug (6, 7, 8)
    if (month <= 8) {
      switch (coatType) {
        case CoatType.short:
          return 'Summer: keep baths light and refreshing, check for fleas and ticks, and protect thin coat areas from sun.';
        case CoatType.medium:
          return 'Summer: brush regularly to remove dead hair and rinse thoroughly after swimming to prevent skin irritation.';
        case CoatType.long:
          return 'Summer: consider a manageable trim for airflow, dry the coat completely after water play, and check for grass awns.';
        case CoatType.doubleCoat:
          return 'Summer: rake out loose undercoat to aid cooling rather than shaving, which can disturb temperature regulation.';
        case CoatType.curly:
          return 'Summer: trim curls slightly shorter for comfort and check ears closely for moisture after baths or swims.';
        case CoatType.hairless:
          return 'Summer: protect bare skin with shade or pet-safe sunscreen and wipe away sweat oils to prevent clogged pores.';
      }
    }

    // Autumn: Sep-Nov (9, 10, 11)
    switch (coatType) {
      case CoatType.short:
        return 'Autumn: refresh the coat with gentle brushing as dry air returns and keep nails trimmed for wet footing.';
      case CoatType.medium:
        return 'Autumn: brush out leaves and seeds after walks and clear loose coat during the seasonal shift.';
      case CoatType.long:
        return 'Autumn: inspect feathers and tail for twigs and burrs after every outing and keep under-ear fur mat-free.';
      case CoatType.doubleCoat:
        return 'Autumn: de-shed old summer fluff so the incoming winter undercoat stays clean and well-ventilated.';
      case CoatType.curly:
        return 'Autumn: dry damp curls completely after rainy walks to prevent odor and matting behind the ears.';
      case CoatType.hairless:
        return 'Autumn: transition to gentler, less frequent bathing and keep skin clean and lightly hydrated in cooler air.';
    }
  }
}
