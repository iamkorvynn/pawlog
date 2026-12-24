import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/feeding_validators.dart';
import 'package:pawlog/domain/logic/meal_log_stats.dart';
import 'package:pawlog/domain/models/feeding.dart';

void main() {
  MealLogRecord makeMeal({
    required int id,
    required DateTime fedAt,
    double grams = 100.0,
    double? kcalPer100g = 350.0,
    MealType mealType = MealType.breakfast,
    String foodName = 'Chicken Kibble',
    String? notes,
  }) {
    return MealLogRecord(
      id: id,
      petId: 1,
      fedAt: fedAt,
      foodName: foodName,
      grams: grams,
      kcalPer100g: kcalPer100g,
      mealType: mealType,
      notes: notes,
    );
  }

  group('MealType', () {
    test('exposes expected storage keys and labels', () {
      expect(MealType.breakfast.storageKey, 'breakfast');
      expect(MealType.lunch.storageKey, 'lunch');
      expect(MealType.dinner.storageKey, 'dinner');
      expect(MealType.snack.storageKey, 'snack');
      expect(MealType.other.storageKey, 'other');

      expect(MealType.breakfast.label, 'Breakfast');
      expect(MealType.lunch.label, 'Lunch');
      expect(MealType.dinner.label, 'Dinner');
      expect(MealType.snack.label, 'Snack');
      expect(MealType.other.label, 'Other');
    });

    test('fromStorageKey parses known values and defaults to other', () {
      expect(MealType.fromStorageKey('breakfast'), MealType.breakfast);
      expect(MealType.fromStorageKey('lunch'), MealType.lunch);
      expect(MealType.fromStorageKey('dinner'), MealType.dinner);
      expect(MealType.fromStorageKey('snack'), MealType.snack);
      expect(MealType.fromStorageKey('other'), MealType.other);
      expect(MealType.fromStorageKey(null), MealType.other);
      expect(MealType.fromStorageKey('BREAKFAST'), MealType.other);
      expect(MealType.fromStorageKey('unknown'), MealType.other);
    });

    test('tryParseStrict accepts exact storage keys only', () {
      for (final value in MealType.values) {
        expect(MealType.tryParseStrict(value.storageKey), value);
      }
      expect(MealType.tryParseStrict('BREAKFAST'), isNull);
      expect(MealType.tryParseStrict(' lunch '), isNull);
      expect(MealType.tryParseStrict(null), isNull);
      expect(MealType.tryParseStrict(42), isNull);
    });
  });

  group('ActivityLevel', () {
    test('exposes expected factors, storage keys, and labels', () {
      expect(ActivityLevel.sedentary.calorieFactor, 1.2);
      expect(ActivityLevel.light.calorieFactor, 1.4);
      expect(ActivityLevel.moderate.calorieFactor, 1.6);
      expect(ActivityLevel.active.calorieFactor, 1.8);
      expect(ActivityLevel.veryActive.calorieFactor, 2.0);
      expect(ActivityLevel.veryActive.storageKey, 'very_active');
      expect(ActivityLevel.veryActive.label, 'Very active');
    });

    test('fromStorageKey handles snake_case, camelCase, and fallback', () {
      expect(ActivityLevel.fromStorageKey('very_active'), ActivityLevel.veryActive);
      expect(ActivityLevel.fromStorageKey('veryActive'), ActivityLevel.veryActive);
      expect(ActivityLevel.fromStorageKey('unknown'), ActivityLevel.moderate);
      expect(ActivityLevel.fromStorageKey(null), ActivityLevel.moderate);
    });

    test('tryParseStrict accepts exact storage keys only', () {
      for (final value in ActivityLevel.values) {
        expect(ActivityLevel.tryParseStrict(value.storageKey), value);
      }
      expect(ActivityLevel.tryParseStrict('veryActive'), isNull);
      expect(ActivityLevel.tryParseStrict('ACTIVE'), isNull);
      expect(ActivityLevel.tryParseStrict(null), isNull);
    });
  });

  group('LifeStage', () {
    test('exposes expected multipliers, storage keys, and labels', () {
      expect(LifeStage.puppyKitten.calorieMultiplier, 2.0);
      expect(LifeStage.adult.calorieMultiplier, 1.0);
      expect(LifeStage.senior.calorieMultiplier, 0.9);
      expect(LifeStage.pregnant.calorieMultiplier, 1.5);
      expect(LifeStage.nursing.calorieMultiplier, 2.5);
      expect(LifeStage.puppyKitten.storageKey, 'puppy_kitten');
      expect(LifeStage.puppyKitten.label, 'Puppy / Kitten');
    });

    test('fromStorageKey handles snake_case, camelCase, and fallback', () {
      expect(LifeStage.fromStorageKey('puppy_kitten'), LifeStage.puppyKitten);
      expect(LifeStage.fromStorageKey('puppyKitten'), LifeStage.puppyKitten);
      expect(LifeStage.fromStorageKey('unknown'), LifeStage.adult);
      expect(LifeStage.fromStorageKey(null), LifeStage.adult);
    });

    test('tryParseStrict accepts exact storage keys only', () {
      for (final value in LifeStage.values) {
        expect(LifeStage.tryParseStrict(value.storageKey), value);
      }
      expect(LifeStage.tryParseStrict('puppyKitten'), isNull);
      expect(LifeStage.tryParseStrict('SENIOR'), isNull);
      expect(LifeStage.tryParseStrict(1), isNull);
    });
  });

  group('Feeding models', () {
    test('MealLogRecord.kcal computes grams * kcalPer100g / 100 or null', () {
      final withKcal = makeMeal(
        id: 1,
        fedAt: DateTime(2026, 12, 10, 8, 0),
        grams: 120.0,
        kcalPer100g: 350.0,
      );
      final withoutKcal = makeMeal(
        id: 2,
        fedAt: DateTime(2026, 12, 10, 12, 0),
        grams: 85.0,
        kcalPer100g: null,
      );
      expect(withKcal.kcal, closeTo(420.0, 1e-9));
      expect(withoutKcal.kcal, isNull);
    });

    test('FeedingPlanRecord applies expected defaults', () {
      final created = DateTime(2026, 12, 1, 9, 0);
      final plan = FeedingPlanRecord(
        id: 1,
        petId: 2,
        mealsPerDay: 2,
        createdAt: created,
        updatedAt: created,
      );
      expect(plan.foodName, isNull);
      expect(plan.kcalPer100g, isNull);
      expect(plan.activityLevel, ActivityLevel.moderate);
      expect(plan.lifeStage, LifeStage.adult);
      expect(plan.isActive, isTrue);
    });
  });

  group('MealLogStats.summarizeDay', () {
    test('returns empty summary when no meals match the day', () {
      final meals = [
        makeMeal(id: 1, fedAt: DateTime(2026, 12, 9, 19, 0)),
      ];
      final summary = MealLogStats.summarizeDay(
        meals,
        DateTime(2026, 12, 10, 14, 30),
      );
      expect(summary.date, DateTime(2026, 12, 10));
      expect(summary.mealCount, 0);
      expect(summary.totalGrams, 0.0);
      expect(summary.totalKcal, isNull);
      expect(summary.byType, isEmpty);
    });

    test('aggregates grams, kcal, and meal types for a single day', () {
      final meals = [
        makeMeal(
          id: 1,
          fedAt: DateTime(2026, 12, 10, 7, 30),
          grams: 100.0,
          kcalPer100g: 350.0,
          mealType: MealType.breakfast,
        ),
        makeMeal(
          id: 2,
          fedAt: DateTime(2026, 12, 10, 13, 0),
          grams: 20.0,
          kcalPer100g: 300.0,
          mealType: MealType.snack,
        ),
        makeMeal(
          id: 3,
          fedAt: DateTime(2026, 12, 10, 18, 30),
          grams: 100.0,
          kcalPer100g: null,
          mealType: MealType.dinner,
        ),
        makeMeal(
          id: 4,
          fedAt: DateTime(2026, 12, 10, 21, 0),
          grams: 10.0,
          kcalPer100g: 400.0,
          mealType: MealType.snack,
        ),
        makeMeal(
          id: 5,
          fedAt: DateTime(2026, 12, 11, 7, 0),
          grams: 100.0,
          kcalPer100g: 350.0,
          mealType: MealType.breakfast,
        ),
      ];
      final summary = MealLogStats.summarizeDay(meals, DateTime(2026, 12, 10));
      expect(summary.date, DateTime(2026, 12, 10));
      expect(summary.mealCount, 4);
      expect(summary.totalGrams, closeTo(230.0, 1e-9));
      expect(summary.totalKcal, closeTo(350.0 + 60.0 + 40.0, 1e-9));
      expect(summary.byType, {
        MealType.breakfast: 1,
        MealType.snack: 2,
        MealType.dinner: 1,
      });
    });

    test('returns null totalKcal when all meals on the day lack kcal density', () {
      final meals = [
        makeMeal(
          id: 1,
          fedAt: DateTime(2026, 12, 10, 8, 0),
          grams: 90.0,
          kcalPer100g: null,
        ),
        makeMeal(
          id: 2,
          fedAt: DateTime(2026, 12, 10, 18, 0),
          grams: 110.0,
          kcalPer100g: null,
          mealType: MealType.dinner,
        ),
      ];
      final summary = MealLogStats.summarizeDay(meals, DateTime(2026, 12, 10));
      expect(summary.mealCount, 2);
      expect(summary.totalGrams, closeTo(200.0, 1e-9));
      expect(summary.totalKcal, isNull);
    });
  });

  group('MealLogStats.summarizeRange', () {
    test('returns chronological summaries only for days with meals', () {
      final meals = [
        makeMeal(id: 1, fedAt: DateTime(2026, 12, 5, 8, 0), grams: 100.0),
        makeMeal(id: 2, fedAt: DateTime(2026, 12, 1, 8, 0), grams: 80.0),
        makeMeal(id: 3, fedAt: DateTime(2026, 12, 3, 9, 0), grams: 90.0),
        makeMeal(
          id: 4,
          fedAt: DateTime(2026, 12, 3, 19, 0),
          grams: 110.0,
          mealType: MealType.dinner,
        ),
        makeMeal(id: 5, fedAt: DateTime(2026, 12, 6, 8, 0), grams: 100.0),
      ];
      final summaries = MealLogStats.summarizeRange(
        meals,
        DateTime(2026, 12, 1, 23, 59),
        DateTime(2026, 12, 5, 0, 0),
      );
      expect(summaries.map((s) => s.date).toList(), [
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 3),
        DateTime(2026, 12, 5),
      ]);
      expect(summaries[0].totalGrams, closeTo(80.0, 1e-9));
      expect(summaries[1].mealCount, 2);
      expect(summaries[1].totalGrams, closeTo(200.0, 1e-9));
      expect(summaries[2].totalGrams, closeTo(100.0, 1e-9));
    });

    test('returns empty list when end date precedes start date', () {
      final meals = [
        makeMeal(id: 1, fedAt: DateTime(2026, 12, 3, 8, 0)),
      ];
      final summaries = MealLogStats.summarizeRange(
        meals,
        DateTime(2026, 12, 5),
        DateTime(2026, 12, 1),
      );
      expect(summaries, isEmpty);
    });
  });

  group('MealLogStats.averageGramsPerDay', () {
    test('divides total grams by requested day count', () {
      final meals = [
        makeMeal(id: 1, fedAt: DateTime(2026, 12, 1, 8, 0), grams: 200.0),
        makeMeal(id: 2, fedAt: DateTime(2026, 12, 2, 8, 0), grams: 300.0),
        makeMeal(id: 3, fedAt: DateTime(2026, 12, 4, 8, 0), grams: 200.0),
      ];
      expect(MealLogStats.averageGramsPerDay(meals, 7), closeTo(100.0, 1e-9));
      expect(MealLogStats.averageGramsPerDay(meals, 2), closeTo(350.0, 1e-9));
    });

    test('returns 0.0 for empty meals or non-positive days', () {
      final meals = [
        makeMeal(id: 1, fedAt: DateTime(2026, 12, 1, 8, 0), grams: 200.0),
      ];
      expect(MealLogStats.averageGramsPerDay(const [], 7), 0.0);
      expect(MealLogStats.averageGramsPerDay(meals, 0), 0.0);
      expect(MealLogStats.averageGramsPerDay(meals, -3), 0.0);
    });
  });

  group('MealLogStats.feedingStreakDays', () {
    test('returns 0 when meals list is empty', () {
      expect(
        MealLogStats.feedingStreakDays(const [], DateTime(2026, 12, 10, 12, 0)),
        0,
      );
    });

    test('counts consecutive days ending today and deduplicates same day', () {
      final meals = [
        makeMeal(id: 1, fedAt: DateTime(2026, 12, 10, 8, 0)),
        makeMeal(id: 2, fedAt: DateTime(2026, 12, 10, 18, 0)),
        makeMeal(id: 3, fedAt: DateTime(2026, 12, 9, 9, 0)),
        makeMeal(id: 4, fedAt: DateTime(2026, 12, 8, 20, 0)),
        makeMeal(id: 5, fedAt: DateTime(2026, 12, 6, 8, 0)),
      ];
      expect(
        MealLogStats.feedingStreakDays(meals, DateTime(2026, 12, 10, 21, 0)),
        3,
      );
    });

    test('counts streak ending yesterday when nothing logged today yet', () {
      final meals = [
        makeMeal(id: 1, fedAt: DateTime(2026, 12, 9, 18, 0)),
        makeMeal(id: 2, fedAt: DateTime(2026, 12, 8, 12, 0)),
      ];
      expect(
        MealLogStats.feedingStreakDays(meals, DateTime(2026, 12, 10, 7, 0)),
        2,
      );
    });

    test('returns 0 when last meal was two or more days ago', () {
      final meals = [
        makeMeal(id: 1, fedAt: DateTime(2026, 12, 8, 23, 59)),
        makeMeal(id: 2, fedAt: DateTime(2026, 12, 7, 12, 0)),
      ];
      expect(
        MealLogStats.feedingStreakDays(meals, DateTime(2026, 12, 10, 0, 1)),
        0,
      );
    });

    test('handles month boundary and ignores future meals', () {
      final meals = [
        makeMeal(id: 1, fedAt: DateTime(2026, 3, 2, 8, 0)),
        makeMeal(id: 2, fedAt: DateTime(2026, 3, 1, 8, 0)),
        makeMeal(id: 3, fedAt: DateTime(2026, 2, 28, 8, 0)),
        makeMeal(id: 4, fedAt: DateTime(2026, 2, 27, 8, 0)),
      ];
      expect(
        MealLogStats.feedingStreakDays(meals, DateTime(2026, 3, 1, 15, 0)),
        3,
      );
    });
  });

  group('MealLogStats.lastFedAt and hoursSinceLastMeal', () {
    test('returns null for empty meal lists', () {
      expect(MealLogStats.lastFedAt(const []), isNull);
      expect(
        MealLogStats.hoursSinceLastMeal(const [], DateTime(2026, 12, 10, 12, 0)),
        isNull,
      );
    });

    test('finds latest meal regardless of input order', () {
      final latest = DateTime(2026, 12, 10, 18, 30);
      final meals = [
        makeMeal(id: 1, fedAt: DateTime(2026, 12, 9, 8, 0)),
        makeMeal(id: 2, fedAt: latest),
        makeMeal(id: 3, fedAt: DateTime(2026, 12, 10, 7, 15)),
      ];
      expect(MealLogStats.lastFedAt(meals), latest);
    });

    test('computes fractional elapsed hours since last meal', () {
      final meals = [
        makeMeal(id: 1, fedAt: DateTime(2026, 12, 10, 8, 0)),
        makeMeal(id: 2, fedAt: DateTime(2026, 12, 10, 14, 15)),
      ];
      final hours = MealLogStats.hoursSinceLastMeal(
        meals,
        DateTime(2026, 12, 10, 18, 45),
      );
      expect(hours, closeTo(4.5, 1e-9));
    });

    test('clamps future meal timestamp delta to 0.0 hours', () {
      final meals = [
        makeMeal(id: 1, fedAt: DateTime(2026, 12, 10, 18, 0)),
      ];
      final hours = MealLogStats.hoursSinceLastMeal(
        meals,
        DateTime(2026, 12, 10, 17, 30),
      );
      expect(hours, 0.0);
    });
  });

  group('FeedingValidators', () {
    test('validateFoodName accepts trimmed valid names and rejects empty or long', () {
      expect(FeedingValidators.validateFoodName('Salmon & Rice'), isNull);
      expect(FeedingValidators.validateFoodName('  Wet Food  '), isNull);
      expect(FeedingValidators.validateFoodName('a' * 80), isNull);
      expect(FeedingValidators.validateFoodName(null), isNotNull);
      expect(FeedingValidators.validateFoodName('   '), isNotNull);
      expect(FeedingValidators.validateFoodName('a' * 81), isNotNull);
    });

    test('validateGrams enforces 1..5000 inclusive', () {
      expect(FeedingValidators.validateGrams('1'), isNull);
      expect(FeedingValidators.validateGrams('125.5'), isNull);
      expect(FeedingValidators.validateGrams('5000'), isNull);
      expect(FeedingValidators.validateGrams(null), isNotNull);
      expect(FeedingValidators.validateGrams(''), isNotNull);
      expect(FeedingValidators.validateGrams('abc'), isNotNull);
      expect(FeedingValidators.validateGrams('NaN'), isNotNull);
      expect(FeedingValidators.validateGrams('0.99'), isNotNull);
      expect(FeedingValidators.validateGrams('0'), isNotNull);
      expect(FeedingValidators.validateGrams('-5'), isNotNull);
      expect(FeedingValidators.validateGrams('5000.1'), isNotNull);
    });

    test('validateKcalPer100g is optional and enforces 1..900 inclusive', () {
      expect(FeedingValidators.validateKcalPer100g(null), isNull);
      expect(FeedingValidators.validateKcalPer100g(''), isNull);
      expect(FeedingValidators.validateKcalPer100g('   '), isNull);
      expect(FeedingValidators.validateKcalPer100g('1'), isNull);
      expect(FeedingValidators.validateKcalPer100g('375.5'), isNull);
      expect(FeedingValidators.validateKcalPer100g('900'), isNull);
      expect(FeedingValidators.validateKcalPer100g('0.5'), isNotNull);
      expect(FeedingValidators.validateKcalPer100g('901'), isNotNull);
      expect(FeedingValidators.validateKcalPer100g('Infinity'), isNotNull);
      expect(FeedingValidators.validateKcalPer100g('xyz'), isNotNull);
    });

    test('validateMealsPerDay enforces 1..8 inclusive', () {
      expect(FeedingValidators.validateMealsPerDay(1), isNull);
      expect(FeedingValidators.validateMealsPerDay(3), isNull);
      expect(FeedingValidators.validateMealsPerDay(8), isNull);
      expect(FeedingValidators.validateMealsPerDay(null), isNotNull);
      expect(FeedingValidators.validateMealsPerDay(0), isNotNull);
      expect(FeedingValidators.validateMealsPerDay(-1), isNotNull);
      expect(FeedingValidators.validateMealsPerDay(9), isNotNull);
    });

    test('validateWeightKg reuses WeightGoalValidators range 0.01..500', () {
      expect(FeedingValidators.validateWeightKg('0.01'), isNull);
      expect(FeedingValidators.validateWeightKg('12.5'), isNull);
      expect(FeedingValidators.validateWeightKg('500'), isNull);
      expect(FeedingValidators.validateWeightKg(null), isNotNull);
      expect(FeedingValidators.validateWeightKg(''), isNotNull);
      expect(FeedingValidators.validateWeightKg('0'), isNotNull);
      expect(FeedingValidators.validateWeightKg('0.009'), isNotNull);
      expect(FeedingValidators.validateWeightKg('500.1'), isNotNull);
      expect(FeedingValidators.validateWeightKg('abc'), isNotNull);
    });
  });
}
