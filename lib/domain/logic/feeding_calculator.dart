import 'dart:math' as math;

import '../models/feeding.dart';

/// Pure energy requirement, portioning, hydration, and safety-warning calculator.
abstract final class FeedingCalculator {
  static const double defaultGramsPerCup = 110.0;

  /// Neutered adjustment applied in [dailyCalories] (5% reduction vs. intact).
  static const double neuteredFactor = 0.95;

  /// Recommended maximum fraction of daily calories coming from treats (10%).
  static const double treatBudgetFraction = 0.10;

  /// Baseline daily water intake guideline in milliliters per kilogram.
  static const double waterMlPerKg = 50.0;

  static const double _smallWeightWarningKg = 0.5;
  static const double _largeWeightWarningKg = 100.0;
  static const double _tinyMealGramsPerKgThreshold = 1.0;
  static const double _heavyMealGramsPerKgThreshold = 40.0;

  /// Computes resting energy requirement (RER) in kcal/day as
  /// `70 * weightKg^0.75`.
  ///
  /// Throws [ArgumentError] when [weightKg] is non-positive or non-finite, or
  /// when the computed value overflows finite double range.
  static double restingEnergyRequirement(double weightKg) {
    _requirePositiveFinite(weightKg, 'weightKg');
    final result = 70.0 * math.pow(weightKg, 0.75).toDouble();
    _requireFiniteResult(result, 'restingEnergyRequirement');
    return result;
  }

  /// Computes estimated daily energy requirement (kcal/day) using:
  ///
  /// `RER * activityLevel.calorieFactor * lifeStage.calorieMultiplier * (neutered ? 0.95 : 1.0)`
  ///
  /// where `RER = restingEnergyRequirement(weightKg)`. The [neutered] flag
  /// defaults to `false` and applies a modest `0.95` multiplier when `true`
  /// to reflect lower maintenance energy needs after spaying or neutering.
  ///
  /// Throws [ArgumentError] when [weightKg] is non-positive or non-finite, or
  /// when the computed value overflows finite double range.
  static double dailyCalories({
    required double weightKg,
    required ActivityLevel activityLevel,
    required LifeStage lifeStage,
    bool neutered = false,
  }) {
    final rer = restingEnergyRequirement(weightKg);
    final result =
        rer *
        activityLevel.calorieFactor *
        lifeStage.calorieMultiplier *
        (neutered ? neuteredFactor : 1.0);
    _requireFiniteResult(result, 'dailyCalories');
    return result;
  }

  /// Converts a [dailyKcal] target into total grams of food per day using the
  /// food's energy density ([kcalPer100g]).
  ///
  /// Throws [ArgumentError] when either input is non-positive or non-finite,
  /// or when the computed value overflows finite double range.
  static double gramsPerDay({
    required double dailyKcal,
    required double kcalPer100g,
  }) {
    _requirePositiveFinite(dailyKcal, 'dailyKcal');
    _requirePositiveFinite(kcalPer100g, 'kcalPer100g');
    final result = (dailyKcal / kcalPer100g) * 100.0;
    _requireFiniteResult(result, 'gramsPerDay');
    return result;
  }

  /// Splits [gramsPerDay] evenly across [mealsPerDay].
  ///
  /// Throws [ArgumentError] when [gramsPerDay] is non-positive or non-finite,
  /// or when [mealsPerDay] is not greater than zero.
  static double gramsPerMeal({
    required double gramsPerDay,
    required int mealsPerDay,
  }) {
    _requirePositiveFinite(gramsPerDay, 'gramsPerDay');
    if (mealsPerDay <= 0) {
      throw ArgumentError.value(
        mealsPerDay,
        'mealsPerDay',
        'Must be greater than 0.',
      );
    }
    final result = gramsPerDay / mealsPerDay;
    _requireFiniteResult(result, 'gramsPerMeal');
    return result;
  }

  /// Converts [gramsPerDay] into approximate cups per day using [gramsPerCup]
  /// (defaults to `110.0` g/cup for typical dry kibble).
  ///
  /// Throws [ArgumentError] when either input is non-positive or non-finite,
  /// or when the computed value overflows finite double range.
  static double cupsPerDay({
    required double gramsPerDay,
    double gramsPerCup = defaultGramsPerCup,
  }) {
    _requirePositiveFinite(gramsPerDay, 'gramsPerDay');
    _requirePositiveFinite(gramsPerCup, 'gramsPerCup');
    final result = gramsPerDay / gramsPerCup;
    _requireFiniteResult(result, 'cupsPerDay');
    return result;
  }

  /// Returns the suggested daily treat calorie budget (10% of [dailyKcal]).
  ///
  /// Throws [ArgumentError] when [dailyKcal] is non-positive or non-finite.
  static double treatBudgetKcal(double dailyKcal) {
    _requirePositiveFinite(dailyKcal, 'dailyKcal');
    return dailyKcal * treatBudgetFraction;
  }

  /// Returns the baseline daily water target in mL (`50 mL/kg`).
  ///
  /// Throws [ArgumentError] when [weightKg] is non-positive or non-finite, or
  /// when the computed value overflows finite double range.
  static double waterMlPerDay(double weightKg) {
    _requirePositiveFinite(weightKg, 'weightKg');
    final result = weightKg * waterMlPerKg;
    _requireFiniteResult(result, 'waterMlPerDay');
    return result;
  }

  /// Returns human-readable sanity warnings for a single meal portion and body
  /// weight, or an empty list when values fall within typical ranges.
  static List<String> portionWarnings({
    required double gramsPerMeal,
    required double weightKg,
  }) {
    final messages = <String>[];

    final validWeight = weightKg.isFinite && weightKg > 0;
    final validGrams = gramsPerMeal.isFinite && gramsPerMeal > 0;

    if (!validWeight) {
      messages.add(
        'Weight must be a positive number — check with your vet before setting portions.',
      );
    } else if (weightKg < _smallWeightWarningKg) {
      messages.add(
        'Very small body weight (< 0.5 kg) — double-check the scale reading and check with your vet.',
      );
    } else if (weightKg > _largeWeightWarningKg) {
      messages.add(
        'Very large body weight (> 100 kg) — double-check the unit and check with your vet.',
      );
    }

    if (!validGrams) {
      messages.add(
        'Meal portion must be a positive amount — check with your vet before feeding.',
      );
    }

    if (validWeight && validGrams) {
      final gramsPerKg = gramsPerMeal / weightKg;
      if (gramsPerKg > _heavyMealGramsPerKgThreshold) {
        messages.add(
          'Large single portion (${gramsPerMeal.toStringAsFixed(0)} g for ${weightKg.toStringAsFixed(1)} kg) — consider splitting into smaller meals and check with your vet.',
        );
      } else if (gramsPerKg < _tinyMealGramsPerKgThreshold) {
        messages.add(
          'Very small single portion (${gramsPerMeal.toStringAsFixed(1)} g for ${weightKg.toStringAsFixed(1)} kg) — verify food calorie density and check with your vet.',
        );
      }
    }

    return messages;
  }

  static void _requirePositiveFinite(double value, String name) {
    if (!value.isFinite || value <= 0) {
      throw ArgumentError.value(
        value,
        name,
        'Must be a positive finite number.',
      );
    }
  }

  static void _requireFiniteResult(double value, String context) {
    if (!value.isFinite) {
      throw ArgumentError('Computed $context overflows finite range.');
    }
  }
}
