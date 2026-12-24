import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/feeding_calculator.dart';
import 'package:pawlog/domain/models/feeding.dart';

void main() {
  group('FeedingCalculator.restingEnergyRequirement', () {
    test('computes exact values for fourth-power weights', () {
      expect(FeedingCalculator.restingEnergyRequirement(1.0), closeTo(70.0, 1e-9));
      expect(FeedingCalculator.restingEnergyRequirement(16.0), closeTo(560.0, 1e-9));
      expect(FeedingCalculator.restingEnergyRequirement(81.0), closeTo(1890.0, 1e-9));
      expect(FeedingCalculator.restingEnergyRequirement(0.0625), closeTo(8.75, 1e-9));
    });

    test('computes expected RER for common cat and dog weights', () {
      expect(
        FeedingCalculator.restingEnergyRequirement(4.0),
        closeTo(197.98989873, 1e-5),
      );
      expect(
        FeedingCalculator.restingEnergyRequirement(10.0),
        closeTo(393.63892763, 1e-5),
      );
      expect(
        FeedingCalculator.restingEnergyRequirement(25.0),
        closeTo(782.62379212, 1e-5),
      );
    });

    test('increases monotonically with weight', () {
      final small = FeedingCalculator.restingEnergyRequirement(3.0);
      final medium = FeedingCalculator.restingEnergyRequirement(12.0);
      final large = FeedingCalculator.restingEnergyRequirement(35.0);
      expect(medium, greaterThan(small));
      expect(large, greaterThan(medium));
    });

    test('throws ArgumentError on zero weight', () {
      expect(
        () => FeedingCalculator.restingEnergyRequirement(0),
        throwsArgumentError,
      );
    });

    test('throws ArgumentError on negative weight', () {
      expect(
        () => FeedingCalculator.restingEnergyRequirement(-5.0),
        throwsArgumentError,
      );
    });

    test('throws ArgumentError on non-finite weights', () {
      expect(
        () => FeedingCalculator.restingEnergyRequirement(double.nan),
        throwsArgumentError,
      );
      expect(
        () => FeedingCalculator.restingEnergyRequirement(double.infinity),
        throwsArgumentError,
      );
      expect(
        () => FeedingCalculator.restingEnergyRequirement(double.negativeInfinity),
        throwsArgumentError,
      );
    });
  });

  group('FeedingCalculator.dailyCalories', () {
    test('scales RER by each activity level factor for intact adult', () {
      const expected = <ActivityLevel, double>{
        ActivityLevel.sedentary: 672.0,
        ActivityLevel.light: 784.0,
        ActivityLevel.moderate: 896.0,
        ActivityLevel.active: 1008.0,
        ActivityLevel.veryActive: 1120.0,
      };
      for (final entry in expected.entries) {
        final actual = FeedingCalculator.dailyCalories(
          weightKg: 16.0,
          activityLevel: entry.key,
          lifeStage: LifeStage.adult,
          neutered: false,
        );
        expect(actual, closeTo(entry.value, 1e-9), reason: entry.key.name);
      }
    });

    test('scales RER by each life stage multiplier for intact moderate pet', () {
      const expected = <LifeStage, double>{
        LifeStage.puppyKitten: 1792.0,
        LifeStage.adult: 896.0,
        LifeStage.senior: 806.4,
        LifeStage.pregnant: 1344.0,
        LifeStage.nursing: 2240.0,
      };
      for (final entry in expected.entries) {
        final actual = FeedingCalculator.dailyCalories(
          weightKg: 16.0,
          activityLevel: ActivityLevel.moderate,
          lifeStage: entry.key,
          neutered: false,
        );
        expect(actual, closeTo(entry.value, 1e-9), reason: entry.key.name);
      }
    });

    test('applies 0.95 factor when neutered is true', () {
      final intact = FeedingCalculator.dailyCalories(
        weightKg: 16.0,
        activityLevel: ActivityLevel.moderate,
        lifeStage: LifeStage.adult,
        neutered: false,
      );
      final neutered = FeedingCalculator.dailyCalories(
        weightKg: 16.0,
        activityLevel: ActivityLevel.moderate,
        lifeStage: LifeStage.adult,
        neutered: true,
      );
      expect(neutered, closeTo(intact * 0.95, 1e-9));
      expect(neutered, closeTo(851.2, 1e-9));
    });

    test('defaults neutered to false', () {
      final withDefault = FeedingCalculator.dailyCalories(
        weightKg: 16.0,
        activityLevel: ActivityLevel.light,
        lifeStage: LifeStage.adult,
      );
      final explicitFalse = FeedingCalculator.dailyCalories(
        weightKg: 16.0,
        activityLevel: ActivityLevel.light,
        lifeStage: LifeStage.adult,
        neutered: false,
      );
      expect(withDefault, closeTo(explicitFalse, 1e-9));
    });

    test('combines activity, life stage, and neutered multipliers', () {
      final actual = FeedingCalculator.dailyCalories(
        weightKg: 16.0,
        activityLevel: ActivityLevel.active,
        lifeStage: LifeStage.senior,
        neutered: true,
      );
      expect(actual, closeTo(560.0 * 1.8 * 0.9 * 0.95, 1e-9));
    });

    test('throws ArgumentError on invalid weight', () {
      expect(
        () => FeedingCalculator.dailyCalories(
          weightKg: 0,
          activityLevel: ActivityLevel.moderate,
          lifeStage: LifeStage.adult,
        ),
        throwsArgumentError,
      );
      expect(
        () => FeedingCalculator.dailyCalories(
          weightKg: double.nan,
          activityLevel: ActivityLevel.moderate,
          lifeStage: LifeStage.adult,
        ),
        throwsArgumentError,
      );
    });
  });

  group('FeedingCalculator.gramsPerDay', () {
    test('converts daily calories to grams per day', () {
      expect(
        FeedingCalculator.gramsPerDay(dailyKcal: 700.0, kcalPer100g: 350.0),
        closeTo(200.0, 1e-9),
      );
      expect(
        FeedingCalculator.gramsPerDay(dailyKcal: 896.0, kcalPer100g: 400.0),
        closeTo(224.0, 1e-9),
      );
      expect(
        FeedingCalculator.gramsPerDay(dailyKcal: 250.0, kcalPer100g: 100.0),
        closeTo(250.0, 1e-9),
      );
    });

    test('handles low-density wet food properly', () {
      expect(
        FeedingCalculator.gramsPerDay(dailyKcal: 255.0, kcalPer100g: 85.0),
        closeTo(300.0, 1e-9),
      );
    });

    test('throws ArgumentError for non-positive or non-finite inputs', () {
      expect(
        () => FeedingCalculator.gramsPerDay(dailyKcal: 0, kcalPer100g: 350),
        throwsArgumentError,
      );
      expect(
        () => FeedingCalculator.gramsPerDay(dailyKcal: -100, kcalPer100g: 350),
        throwsArgumentError,
      );
      expect(
        () => FeedingCalculator.gramsPerDay(dailyKcal: 500, kcalPer100g: 0),
        throwsArgumentError,
      );
      expect(
        () => FeedingCalculator.gramsPerDay(
          dailyKcal: double.infinity,
          kcalPer100g: 350,
        ),
        throwsArgumentError,
      );
      expect(
        () => FeedingCalculator.gramsPerDay(
          dailyKcal: 500,
          kcalPer100g: double.nan,
        ),
        throwsArgumentError,
      );
    });
  });

  group('FeedingCalculator.gramsPerMeal', () {
    test('divides daily grams evenly across meals', () {
      expect(
        FeedingCalculator.gramsPerMeal(gramsPerDay: 240.0, mealsPerDay: 2),
        closeTo(120.0, 1e-9),
      );
      expect(
        FeedingCalculator.gramsPerMeal(gramsPerDay: 240.0, mealsPerDay: 3),
        closeTo(80.0, 1e-9),
      );
      expect(
        FeedingCalculator.gramsPerMeal(gramsPerDay: 150.0, mealsPerDay: 1),
        closeTo(150.0, 1e-9),
      );
    });

    test('throws ArgumentError when mealsPerDay is zero or negative', () {
      expect(
        () => FeedingCalculator.gramsPerMeal(gramsPerDay: 200, mealsPerDay: 0),
        throwsArgumentError,
      );
      expect(
        () => FeedingCalculator.gramsPerMeal(gramsPerDay: 200, mealsPerDay: -2),
        throwsArgumentError,
      );
    });

    test('throws ArgumentError when gramsPerDay is invalid', () {
      expect(
        () => FeedingCalculator.gramsPerMeal(gramsPerDay: 0, mealsPerDay: 2),
        throwsArgumentError,
      );
      expect(
        () => FeedingCalculator.gramsPerMeal(
          gramsPerDay: double.negativeInfinity,
          mealsPerDay: 2,
        ),
        throwsArgumentError,
      );
    });
  });

  group('FeedingCalculator.cupsPerDay', () {
    test('uses default 110g per cup when omitted', () {
      expect(
        FeedingCalculator.cupsPerDay(gramsPerDay: 220.0),
        closeTo(2.0, 1e-9),
      );
      expect(
        FeedingCalculator.cupsPerDay(gramsPerDay: 165.0),
        closeTo(1.5, 1e-9),
      );
    });

    test('accepts custom gramsPerCup', () {
      expect(
        FeedingCalculator.cupsPerDay(gramsPerDay: 240.0, gramsPerCup: 120.0),
        closeTo(2.0, 1e-9),
      );
      expect(
        FeedingCalculator.cupsPerDay(gramsPerDay: 90.0, gramsPerCup: 100.0),
        closeTo(0.9, 1e-9),
      );
    });

    test('throws ArgumentError on non-positive or non-finite inputs', () {
      expect(
        () => FeedingCalculator.cupsPerDay(gramsPerDay: 0),
        throwsArgumentError,
      );
      expect(
        () => FeedingCalculator.cupsPerDay(gramsPerDay: 200, gramsPerCup: 0),
        throwsArgumentError,
      );
      expect(
        () => FeedingCalculator.cupsPerDay(gramsPerDay: 200, gramsPerCup: -10),
        throwsArgumentError,
      );
      expect(
        () => FeedingCalculator.cupsPerDay(
          gramsPerDay: double.nan,
          gramsPerCup: 110,
        ),
        throwsArgumentError,
      );
    });
  });

  group('FeedingCalculator.treatBudgetKcal', () {
    test('returns 10 percent of daily calories', () {
      expect(FeedingCalculator.treatBudgetKcal(600.0), closeTo(60.0, 1e-9));
      expect(FeedingCalculator.treatBudgetKcal(250.0), closeTo(25.0, 1e-9));
    });

    test('throws ArgumentError on non-positive or non-finite dailyKcal', () {
      expect(() => FeedingCalculator.treatBudgetKcal(0), throwsArgumentError);
      expect(() => FeedingCalculator.treatBudgetKcal(-50), throwsArgumentError);
      expect(
        () => FeedingCalculator.treatBudgetKcal(double.infinity),
        throwsArgumentError,
      );
    });
  });

  group('FeedingCalculator.waterMlPerDay', () {
    test('returns 50 ml per kg of body weight', () {
      expect(FeedingCalculator.waterMlPerDay(10.0), closeTo(500.0, 1e-9));
      expect(FeedingCalculator.waterMlPerDay(4.5), closeTo(225.0, 1e-9));
    });

    test('throws ArgumentError on non-positive or non-finite weight', () {
      expect(() => FeedingCalculator.waterMlPerDay(0), throwsArgumentError);
      expect(() => FeedingCalculator.waterMlPerDay(-2), throwsArgumentError);
      expect(
        () => FeedingCalculator.waterMlPerDay(double.nan),
        throwsArgumentError,
      );
    });
  });

  group('FeedingCalculator.portionWarnings', () {
    test('returns empty list for typical dog dry-food portion', () {
      final warnings = FeedingCalculator.portionWarnings(
        gramsPerMeal: 85.0,
        weightKg: 10.0,
      );
      expect(warnings, isEmpty);
    });

    test('returns empty list for typical cat wet-food portion', () {
      final warnings = FeedingCalculator.portionWarnings(
        gramsPerMeal: 130.0,
        weightKg: 4.0,
      );
      expect(warnings, isEmpty);
    });

    test('warns on very small body weight with vet wording', () {
      final warnings = FeedingCalculator.portionWarnings(
        gramsPerMeal: 5.0,
        weightKg: 0.3,
      );
      expect(warnings, hasLength(1));
      expect(warnings.single.toLowerCase(), contains('check with your vet'));
    });

    test('warns on very large body weight with vet wording', () {
      final warnings = FeedingCalculator.portionWarnings(
        gramsPerMeal: 1200.0,
        weightKg: 120.0,
      );
      expect(warnings, hasLength(1));
      expect(warnings.single.toLowerCase(), contains('check with your vet'));
    });

    test('warns on disproportionately large single meal', () {
      final warnings = FeedingCalculator.portionWarnings(
        gramsPerMeal: 500.0,
        weightKg: 10.0,
      );
      expect(warnings, hasLength(1));
      expect(warnings.single.toLowerCase(), contains('large single portion'));
      expect(warnings.single.toLowerCase(), contains('check with your vet'));
    });

    test('warns on disproportionately small single meal', () {
      final warnings = FeedingCalculator.portionWarnings(
        gramsPerMeal: 5.0,
        weightKg: 10.0,
      );
      expect(warnings, hasLength(1));
      expect(warnings.single.toLowerCase(), contains('very small single portion'));
      expect(warnings.single.toLowerCase(), contains('check with your vet'));
    });

    test('returns vet warnings for non-positive or non-finite inputs', () {
      final warnings = FeedingCalculator.portionWarnings(
        gramsPerMeal: -10.0,
        weightKg: double.nan,
      );
      expect(warnings, hasLength(2));
      for (final message in warnings) {
        expect(message.toLowerCase(), contains('check with your vet'));
      }
    });
  });
}
