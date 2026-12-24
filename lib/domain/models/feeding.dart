/// Category of a logged feeding event.
enum MealType {
  breakfast,
  lunch,
  dinner,
  snack,
  other;

  String get storageKey {
    switch (this) {
      case MealType.breakfast:
        return 'breakfast';
      case MealType.lunch:
        return 'lunch';
      case MealType.dinner:
        return 'dinner';
      case MealType.snack:
        return 'snack';
      case MealType.other:
        return 'other';
    }
  }

  String get label {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
      case MealType.other:
        return 'Other';
    }
  }

  static MealType fromStorageKey(String? raw) {
    switch (raw) {
      case 'breakfast':
        return MealType.breakfast;
      case 'lunch':
        return MealType.lunch;
      case 'dinner':
        return MealType.dinner;
      case 'snack':
        return MealType.snack;
      case 'other':
        return MealType.other;
      default:
        return MealType.other;
    }
  }

  /// Strict parser used by backup import validation. Returns null on unknown.
  static MealType? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in MealType.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Daily activity level used to scale resting energy requirement.
enum ActivityLevel {
  sedentary,
  light,
  moderate,
  active,
  veryActive;

  String get storageKey {
    switch (this) {
      case ActivityLevel.sedentary:
        return 'sedentary';
      case ActivityLevel.light:
        return 'light';
      case ActivityLevel.moderate:
        return 'moderate';
      case ActivityLevel.active:
        return 'active';
      case ActivityLevel.veryActive:
        return 'very_active';
    }
  }

  String get label {
    switch (this) {
      case ActivityLevel.sedentary:
        return 'Sedentary';
      case ActivityLevel.light:
        return 'Light';
      case ActivityLevel.moderate:
        return 'Moderate';
      case ActivityLevel.active:
        return 'Active';
      case ActivityLevel.veryActive:
        return 'Very active';
    }
  }

  /// Multiplier applied to resting energy requirement (RER) for activity.
  double get calorieFactor {
    switch (this) {
      case ActivityLevel.sedentary:
        return 1.2;
      case ActivityLevel.light:
        return 1.4;
      case ActivityLevel.moderate:
        return 1.6;
      case ActivityLevel.active:
        return 1.8;
      case ActivityLevel.veryActive:
        return 2.0;
    }
  }

  static ActivityLevel fromStorageKey(String? raw) {
    switch (raw) {
      case 'sedentary':
        return ActivityLevel.sedentary;
      case 'light':
        return ActivityLevel.light;
      case 'moderate':
        return ActivityLevel.moderate;
      case 'active':
        return ActivityLevel.active;
      case 'very_active':
      case 'veryActive':
        return ActivityLevel.veryActive;
      default:
        return ActivityLevel.moderate;
    }
  }

  /// Strict parser used by backup import validation. Returns null on unknown.
  static ActivityLevel? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in ActivityLevel.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Physiological life stage used to adjust daily calorie requirements.
enum LifeStage {
  puppyKitten,
  adult,
  senior,
  pregnant,
  nursing;

  String get storageKey {
    switch (this) {
      case LifeStage.puppyKitten:
        return 'puppy_kitten';
      case LifeStage.adult:
        return 'adult';
      case LifeStage.senior:
        return 'senior';
      case LifeStage.pregnant:
        return 'pregnant';
      case LifeStage.nursing:
        return 'nursing';
    }
  }

  String get label {
    switch (this) {
      case LifeStage.puppyKitten:
        return 'Puppy / Kitten';
      case LifeStage.adult:
        return 'Adult';
      case LifeStage.senior:
        return 'Senior';
      case LifeStage.pregnant:
        return 'Pregnant';
      case LifeStage.nursing:
        return 'Nursing';
    }
  }

  /// Life-stage multiplier applied on top of activity-adjusted energy needs.
  double get calorieMultiplier {
    switch (this) {
      case LifeStage.puppyKitten:
        return 2.0;
      case LifeStage.adult:
        return 1.0;
      case LifeStage.senior:
        return 0.9;
      case LifeStage.pregnant:
        return 1.5;
      case LifeStage.nursing:
        return 2.5;
    }
  }

  static LifeStage fromStorageKey(String? raw) {
    switch (raw) {
      case 'puppy_kitten':
      case 'puppyKitten':
        return LifeStage.puppyKitten;
      case 'adult':
        return LifeStage.adult;
      case 'senior':
        return LifeStage.senior;
      case 'pregnant':
        return LifeStage.pregnant;
      case 'nursing':
        return LifeStage.nursing;
      default:
        return LifeStage.adult;
    }
  }

  /// Strict parser used by backup import validation. Returns null on unknown.
  static LifeStage? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in LifeStage.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Immutable record of a single logged meal.
class MealLogRecord {
  const MealLogRecord({
    required this.id,
    required this.petId,
    required this.fedAt,
    required this.foodName,
    required this.grams,
    this.kcalPer100g,
    this.mealType = MealType.other,
    this.notes,
  });

  final int id;
  final int petId;
  final DateTime fedAt;
  final String foodName;
  final double grams;
  final double? kcalPer100g;
  final MealType mealType;
  final String? notes;

  /// Estimated calories for this meal, or `null` when [kcalPer100g] is unset.
  double? get kcal {
    final density = kcalPer100g;
    if (density == null) return null;
    return grams * density / 100.0;
  }
}

/// Immutable feeding plan configuration for a pet.
class FeedingPlanRecord {
  const FeedingPlanRecord({
    required this.id,
    required this.petId,
    required this.mealsPerDay,
    this.foodName,
    this.kcalPer100g,
    this.activityLevel = ActivityLevel.moderate,
    this.lifeStage = LifeStage.adult,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int petId;
  final int mealsPerDay;
  final String? foodName;
  final double? kcalPer100g;
  final ActivityLevel activityLevel;
  final LifeStage lifeStage;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
}
