import 'validators.dart';
import 'weight_goal_validators.dart';

/// Pure inline validation functions for feeding plans and meal logs.
abstract final class FeedingValidators {
  static const int maxFoodNameLength = PawValidators.maxNameLength;
  static const double minGrams = 1.0;
  static const double maxGrams = 5000.0;
  static const double minKcalPer100g = 1.0;
  static const double maxKcalPer100g = 900.0;
  static const int minMealsPerDay = 1;
  static const int maxMealsPerDay = 8;
  static const double minWeightKg = WeightGoalValidators.minWeightKg;
  static const double maxWeightKg = WeightGoalValidators.maxWeightKg;

  static String? validateFoodName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a food name.';
    }
    if (trimmed.length > maxFoodNameLength) {
      return 'Food name must be $maxFoodNameLength characters or fewer.';
    }
    return null;
  }

  /// Validates a required meal portion in grams (`1..5000`).
  static String? validateGrams(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a portion in grams.';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid number.';
    }
    if (parsed < minGrams) {
      return 'Portion must be at least ${minGrams.toInt()} g.';
    }
    if (parsed > maxGrams) {
      return 'Portion must be ${maxGrams.toInt()} g or less.';
    }
    return null;
  }

  /// Validates an optional food energy density in kcal/100g (`1..900`).
  static String? validateKcalPer100g(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid number.';
    }
    if (parsed < minKcalPer100g) {
      return 'Calories must be at least ${minKcalPer100g.toInt()} kcal/100g.';
    }
    if (parsed > maxKcalPer100g) {
      return 'Calories must be ${maxKcalPer100g.toInt()} kcal/100g or less.';
    }
    return null;
  }

  /// Validates the number of scheduled meals per day (`1..8`).
  static String? validateMealsPerDay(int? meals) {
    if (meals == null) {
      return 'Enter meals per day between $minMealsPerDay and $maxMealsPerDay.';
    }
    if (meals < minMealsPerDay || meals > maxMealsPerDay) {
      return 'Meals per day must be between $minMealsPerDay and $maxMealsPerDay.';
    }
    return null;
  }

  /// Validates a pet weight in kg reusing [WeightGoalValidators.validateWeightKg].
  static String? validateWeightKg(String? raw) {
    return WeightGoalValidators.validateWeightKg(raw);
  }
}
