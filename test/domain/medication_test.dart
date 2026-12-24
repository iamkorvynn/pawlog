import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/dosage_calculator.dart';
import 'package:pawlog/domain/logic/medication_validators.dart';
import 'package:pawlog/domain/models/medication.dart';

void main() {
  final baseStart = DateTime(2026, 12, 1, 8, 0);
  final baseCreated = DateTime(2026, 11, 30, 9, 0);

  MedicationPlanRecord makePlan({
    DateTime? startDate,
    DateTime? endDate,
    int frequencyHours = 12,
    bool isActive = true,
  }) {
    return MedicationPlanRecord(
      id: 1,
      petId: 10,
      name: 'Amoxicillin',
      doseMgPerKg: 10.0,
      concentrationMgPerMl: 50.0,
      tabletStrengthMg: 100.0,
      frequencyHours: frequencyHours,
      startDate: startDate ?? baseStart,
      endDate: endDate,
      instructions: 'Give with food.',
      isActive: isActive,
      createdAt: baseCreated,
      updatedAt: baseCreated,
    );
  }

  MedicationDoseRecord makeDose({
    required int id,
    required DoseStatus status,
    DateTime? givenAt,
  }) {
    return MedicationDoseRecord(
      id: id,
      planId: 1,
      petId: 10,
      givenAt: givenAt ?? baseStart,
      doseMg: 100.0,
      volumeMl: 2.0,
      status: status,
    );
  }

  group('DoseStatus', () {
    test('exposes expected storage keys and labels', () {
      expect(DoseStatus.given.storageKey, 'given');
      expect(DoseStatus.missed.storageKey, 'missed');
      expect(DoseStatus.skipped.storageKey, 'skipped');
      expect(DoseStatus.given.label, 'Given');
      expect(DoseStatus.missed.label, 'Missed');
      expect(DoseStatus.skipped.label, 'Skipped');
    });

    test('fromStorageKey parses known values', () {
      expect(DoseStatus.fromStorageKey('given'), DoseStatus.given);
      expect(DoseStatus.fromStorageKey('missed'), DoseStatus.missed);
      expect(DoseStatus.fromStorageKey('skipped'), DoseStatus.skipped);
    });

    test('fromStorageKey defaults to given for unknown or null values', () {
      expect(DoseStatus.fromStorageKey(null), DoseStatus.given);
      expect(DoseStatus.fromStorageKey(''), DoseStatus.given);
      expect(DoseStatus.fromStorageKey('GIVEN'), DoseStatus.given);
      expect(DoseStatus.fromStorageKey('unknown'), DoseStatus.given);
    });

    test('tryParseStrict accepts exact storage keys only', () {
      expect(DoseStatus.tryParseStrict('given'), DoseStatus.given);
      expect(DoseStatus.tryParseStrict('missed'), DoseStatus.missed);
      expect(DoseStatus.tryParseStrict('skipped'), DoseStatus.skipped);
      expect(DoseStatus.tryParseStrict('GIVEN'), isNull);
      expect(DoseStatus.tryParseStrict(' given '), isNull);
      expect(DoseStatus.tryParseStrict(null), isNull);
      expect(DoseStatus.tryParseStrict(123), isNull);
      expect(DoseStatus.tryParseStrict('other'), isNull);
    });
  });

  group('MedicationPlanRecord', () {
    test('isCourseActiveOn includes start and end dates inclusively', () {
      final plan = makePlan(
        startDate: DateTime(2026, 12, 1, 8, 0),
        endDate: DateTime(2026, 12, 5, 20, 0),
      );
      expect(plan.isCourseActiveOn(DateTime(2026, 11, 30, 23, 59)), isFalse);
      expect(plan.isCourseActiveOn(DateTime(2026, 12, 1, 0, 0)), isTrue);
      expect(plan.isCourseActiveOn(DateTime(2026, 12, 3, 12, 0)), isTrue);
      expect(plan.isCourseActiveOn(DateTime(2026, 12, 5, 23, 59)), isTrue);
      expect(plan.isCourseActiveOn(DateTime(2026, 12, 6, 0, 0)), isFalse);
    });

    test('isCourseActiveOn returns true on or after start for open-ended plan', () {
      final plan = makePlan(startDate: DateTime(2026, 12, 1), endDate: null);
      expect(plan.isCourseActiveOn(DateTime(2026, 11, 30)), isFalse);
      expect(plan.isCourseActiveOn(DateTime(2026, 12, 1)), isTrue);
      expect(plan.isCourseActiveOn(DateTime(2028, 1, 1)), isTrue);
    });

    test('isCourseActiveOn returns false when plan is inactive', () {
      final plan = makePlan(
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 10),
        isActive: false,
      );
      expect(plan.isCourseActiveOn(DateTime(2026, 12, 3)), isFalse);
    });

    test('courseDays returns null for open-ended plans', () {
      expect(makePlan(endDate: null).courseDays, isNull);
    });

    test('courseDays counts inclusive calendar days', () {
      final singleDay = makePlan(
        startDate: DateTime(2026, 12, 1, 8, 0),
        endDate: DateTime(2026, 12, 1, 20, 0),
      );
      final week = makePlan(
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 7),
      );
      expect(singleDay.courseDays, 1);
      expect(week.courseDays, 7);
    });

    test('courseDays returns zero when endDate precedes startDate', () {
      final inverted = makePlan(
        startDate: DateTime(2026, 12, 10),
        endDate: DateTime(2026, 12, 5),
      );
      expect(inverted.courseDays, 0);
    });
  });

  group('MedicationDoseRecord', () {
    test('wasGiven reflects DoseStatus.given only', () {
      expect(makeDose(id: 1, status: DoseStatus.given).wasGiven, isTrue);
      expect(makeDose(id: 2, status: DoseStatus.missed).wasGiven, isFalse);
      expect(makeDose(id: 3, status: DoseStatus.skipped).wasGiven, isFalse);
    });

    test('defaults status to given', () {
      final dose = MedicationDoseRecord(
        id: 1,
        planId: 1,
        petId: 10,
        givenAt: baseStart,
        doseMg: 50.0,
      );
      expect(dose.status, DoseStatus.given);
      expect(dose.wasGiven, isTrue);
    });
  });

  group('DosageCalculator.doseMg', () {
    test('multiplies weight by mg/kg rate', () {
      expect(DosageCalculator.doseMg(weightKg: 12.5, mgPerKg: 4.0), 50.0);
      expect(
        DosageCalculator.doseMg(weightKg: 3.2, mgPerKg: 0.5),
        closeTo(1.6, 1e-9),
      );
    });

    test('throws on zero or negative weight', () {
      expect(
        () => DosageCalculator.doseMg(weightKg: 0, mgPerKg: 5),
        throwsArgumentError,
      );
      expect(
        () => DosageCalculator.doseMg(weightKg: -2, mgPerKg: 5),
        throwsArgumentError,
      );
    });

    test('throws on non-finite weight or rate', () {
      expect(
        () => DosageCalculator.doseMg(weightKg: double.nan, mgPerKg: 5),
        throwsArgumentError,
      );
      expect(
        () => DosageCalculator.doseMg(weightKg: double.infinity, mgPerKg: 5),
        throwsArgumentError,
      );
      expect(
        () => DosageCalculator.doseMg(weightKg: 5, mgPerKg: double.negativeInfinity),
        throwsArgumentError,
      );
      expect(
        () => DosageCalculator.doseMg(weightKg: 5, mgPerKg: 0),
        throwsArgumentError,
      );
    });
  });

  group('DosageCalculator.volumeMl', () {
    test('divides doseMg by concentration', () {
      expect(
        DosageCalculator.volumeMl(doseMg: 75, concentrationMgPerMl: 25),
        3.0,
      );
      expect(
        DosageCalculator.volumeMl(doseMg: 12.5, concentrationMgPerMl: 50),
        closeTo(0.25, 1e-9),
      );
    });

    test('throws on non-positive or non-finite inputs', () {
      expect(
        () => DosageCalculator.volumeMl(doseMg: 0, concentrationMgPerMl: 50),
        throwsArgumentError,
      );
      expect(
        () => DosageCalculator.volumeMl(doseMg: 50, concentrationMgPerMl: -10),
        throwsArgumentError,
      );
      expect(
        () => DosageCalculator.volumeMl(
          doseMg: 50,
          concentrationMgPerMl: double.infinity,
        ),
        throwsArgumentError,
      );
    });
  });

  group('DosageCalculator tablets', () {
    test('tabletsNeeded returns exact fraction', () {
      expect(
        DosageCalculator.tabletsNeeded(doseMg: 75, tabletStrengthMg: 100),
        closeTo(0.75, 1e-9),
      );
      expect(
        DosageCalculator.tabletsNeeded(doseMg: 30, tabletStrengthMg: 50),
        closeTo(0.6, 1e-9),
      );
    });

    test('tabletsNeeded throws on invalid inputs', () {
      expect(
        () => DosageCalculator.tabletsNeeded(doseMg: -5, tabletStrengthMg: 50),
        throwsArgumentError,
      );
      expect(
        () => DosageCalculator.tabletsNeeded(doseMg: 50, tabletStrengthMg: 0),
        throwsArgumentError,
      );
    });

    test('roundedTablets rounds to nearest quarter tablet', () {
      expect(
        DosageCalculator.roundedTablets(doseMg: 60, tabletStrengthMg: 100),
        0.5,
      );
      expect(
        DosageCalculator.roundedTablets(doseMg: 65, tabletStrengthMg: 100),
        0.75,
      );
      expect(
        DosageCalculator.roundedTablets(doseMg: 140, tabletStrengthMg: 100),
        1.5,
      );
    });

    test('roundedTablets enforces 0.25 minimum for positive dose and 0 for zero', () {
      expect(
        DosageCalculator.roundedTablets(doseMg: 1, tabletStrengthMg: 100),
        0.25,
      );
      expect(
        DosageCalculator.roundedTablets(doseMg: 0, tabletStrengthMg: 100),
        0.0,
      );
    });

    test('roundedTablets throws on negative dose or invalid tablet strength', () {
      expect(
        () => DosageCalculator.roundedTablets(doseMg: -1, tabletStrengthMg: 100),
        throwsArgumentError,
      );
      expect(
        () => DosageCalculator.roundedTablets(doseMg: 10, tabletStrengthMg: 0),
        throwsArgumentError,
      );
    });
  });

  group('DosageCalculator frequency and schedule', () {
    test('dosesPerDay computes 24 / frequencyHours', () {
      expect(DosageCalculator.dosesPerDay(24), 1.0);
      expect(DosageCalculator.dosesPerDay(12), 2.0);
      expect(DosageCalculator.dosesPerDay(8), 3.0);
      expect(DosageCalculator.dosesPerDay(16), closeTo(1.5, 1e-9));
      expect(() => DosageCalculator.dosesPerDay(0), throwsArgumentError);
      expect(() => DosageCalculator.dosesPerDay(-6), throwsArgumentError);
    });

    test('dailyDoseMg multiplies dose by doses per day', () {
      expect(
        DosageCalculator.dailyDoseMg(doseMg: 50, frequencyHours: 12),
        100.0,
      );
      expect(
        DosageCalculator.dailyDoseMg(doseMg: 25, frequencyHours: 8),
        75.0,
      );
      expect(
        () => DosageCalculator.dailyDoseMg(doseMg: 0, frequencyHours: 12),
        throwsArgumentError,
      );
    });

    test('nextDoseAt adds frequencyHours to lastGivenAt', () {
      final last = DateTime(2026, 12, 1, 8, 30);
      expect(
        DosageCalculator.nextDoseAt(lastGivenAt: last, frequencyHours: 12),
        DateTime(2026, 12, 1, 20, 30),
      );
      expect(
        DosageCalculator.nextDoseAt(lastGivenAt: last, frequencyHours: 24),
        DateTime(2026, 12, 2, 8, 30),
      );
      expect(
        () => DosageCalculator.nextDoseAt(lastGivenAt: last, frequencyHours: 0),
        throwsArgumentError,
      );
    });

    test('isDoseDue handles never-given doses relative to startDate', () {
      expect(
        DosageCalculator.isDoseDue(
          now: DateTime(2026, 12, 1, 7, 59),
          lastGivenAt: null,
          frequencyHours: 12,
          startDate: baseStart,
        ),
        isFalse,
      );
      expect(
        DosageCalculator.isDoseDue(
          now: baseStart,
          lastGivenAt: null,
          frequencyHours: 12,
          startDate: baseStart,
        ),
        isTrue,
      );
      expect(
        DosageCalculator.isDoseDue(
          now: DateTime(2026, 12, 1, 9, 0),
          lastGivenAt: null,
          frequencyHours: 12,
          startDate: baseStart,
        ),
        isTrue,
      );
    });

    test('isDoseDue handles previously given doses relative to nextDoseAt', () {
      expect(
        DosageCalculator.isDoseDue(
          now: DateTime(2026, 12, 1, 19, 59),
          lastGivenAt: baseStart,
          frequencyHours: 12,
          startDate: baseStart,
        ),
        isFalse,
      );
      expect(
        DosageCalculator.isDoseDue(
          now: DateTime(2026, 12, 1, 20, 0),
          lastGivenAt: baseStart,
          frequencyHours: 12,
          startDate: baseStart,
        ),
        isTrue,
      );
    });
  });

  group('DosageCalculator.adherenceRate', () {
    test('returns 1.0 for empty list', () {
      expect(DosageCalculator.adherenceRate(const []), 1.0);
    });

    test('excludes skipped doses from numerator and denominator', () {
      final doses = [
        makeDose(id: 1, status: DoseStatus.given),
        makeDose(id: 2, status: DoseStatus.given),
        makeDose(id: 3, status: DoseStatus.given),
        makeDose(id: 4, status: DoseStatus.missed),
        makeDose(id: 5, status: DoseStatus.skipped),
        makeDose(id: 6, status: DoseStatus.skipped),
      ];
      expect(DosageCalculator.adherenceRate(doses), closeTo(0.75, 1e-9));
    });

    test('returns 1.0 when all doses are skipped', () {
      final doses = [
        makeDose(id: 1, status: DoseStatus.skipped),
        makeDose(id: 2, status: DoseStatus.skipped),
      ];
      expect(DosageCalculator.adherenceRate(doses), 1.0);
    });

    test('returns 0.0 when all counted doses are missed', () {
      final doses = [
        makeDose(id: 1, status: DoseStatus.missed),
        makeDose(id: 2, status: DoseStatus.missed),
      ];
      expect(DosageCalculator.adherenceRate(doses), 0.0);
    });
  });

  group('DosageCalculator.remainingDoses', () {
    test('returns null for open-ended plans', () {
      final plan = makePlan(endDate: null);
      expect(DosageCalculator.remainingDoses(plan: plan, dosesGiven: 4), isNull);
    });

    test('computes ceil(durationHours / frequencyHours) minus given', () {
      final exact = makePlan(
        startDate: DateTime(2026, 12, 1, 8, 0),
        endDate: DateTime(2026, 12, 4, 8, 0),
        frequencyHours: 12,
      );
      expect(DosageCalculator.remainingDoses(plan: exact, dosesGiven: 0), 6);
      expect(DosageCalculator.remainingDoses(plan: exact, dosesGiven: 2), 4);

      final partial = makePlan(
        startDate: DateTime(2026, 12, 1, 8, 0),
        endDate: DateTime(2026, 12, 2, 10, 0),
        frequencyHours: 12,
      );
      // 26 hours / 12 = 2.166... -> ceil = 3
      expect(DosageCalculator.remainingDoses(plan: partial, dosesGiven: 1), 2);
    });

    test('floors remaining doses at zero and handles zero/inverted duration', () {
      final plan = makePlan(
        startDate: DateTime(2026, 12, 1, 8, 0),
        endDate: DateTime(2026, 12, 2, 8, 0),
        frequencyHours: 12,
      );
      expect(DosageCalculator.remainingDoses(plan: plan, dosesGiven: 5), 0);

      final inverted = makePlan(
        startDate: DateTime(2026, 12, 3, 8, 0),
        endDate: DateTime(2026, 12, 2, 8, 0),
        frequencyHours: 12,
      );
      expect(DosageCalculator.remainingDoses(plan: inverted, dosesGiven: 0), 0);
    });

    test('clamps negative dosesGiven to zero', () {
      final plan = makePlan(
        startDate: DateTime(2026, 12, 1, 8, 0),
        endDate: DateTime(2026, 12, 2, 8, 0),
        frequencyHours: 12,
      );
      expect(DosageCalculator.remainingDoses(plan: plan, dosesGiven: -3), 2);
    });
  });

  group('DosageCalculator.courseProgress', () {
    test('returns 0.0 for open-ended plans', () {
      final plan = makePlan(endDate: null);
      expect(
        DosageCalculator.courseProgress(
          plan: plan,
          now: DateTime(2026, 12, 10),
        ),
        0.0,
      );
    });

    test('clamps progress between 0.0 and 1.0', () {
      final plan = makePlan(
        startDate: DateTime(2026, 12, 1, 8, 0),
        endDate: DateTime(2026, 12, 5, 8, 0),
      );
      expect(
        DosageCalculator.courseProgress(
          plan: plan,
          now: DateTime(2026, 11, 30, 8, 0),
        ),
        0.0,
      );
      expect(
        DosageCalculator.courseProgress(
          plan: plan,
          now: DateTime(2026, 12, 3, 8, 0),
        ),
        closeTo(0.5, 1e-9),
      );
      expect(
        DosageCalculator.courseProgress(
          plan: plan,
          now: DateTime(2026, 12, 8, 8, 0),
        ),
        1.0,
      );
    });

    test('handles zero-duration courses safely', () {
      final plan = makePlan(
        startDate: DateTime(2026, 12, 1, 8, 0),
        endDate: DateTime(2026, 12, 1, 8, 0),
      );
      expect(
        DosageCalculator.courseProgress(
          plan: plan,
          now: DateTime(2026, 12, 1, 7, 59),
        ),
        0.0,
      );
      expect(
        DosageCalculator.courseProgress(
          plan: plan,
          now: DateTime(2026, 12, 1, 8, 0),
        ),
        1.0,
      );
    });
  });

  group('DosageCalculator.roundToMeasurableMl', () {
    test('rounds to nearest 0.05 mL increment', () {
      expect(DosageCalculator.roundToMeasurableMl(1.22), closeTo(1.20, 1e-9));
      expect(DosageCalculator.roundToMeasurableMl(1.23), closeTo(1.25, 1e-9));
      expect(DosageCalculator.roundToMeasurableMl(0.5), closeTo(0.5, 1e-9));
    });

    test('enforces 0.05 minimum for positive values and 0.0 for zero', () {
      expect(DosageCalculator.roundToMeasurableMl(0.001), closeTo(0.05, 1e-9));
      expect(DosageCalculator.roundToMeasurableMl(0.0), 0.0);
    });

    test('throws on negative or non-finite values', () {
      expect(
        () => DosageCalculator.roundToMeasurableMl(-0.1),
        throwsArgumentError,
      );
      expect(
        () => DosageCalculator.roundToMeasurableMl(double.nan),
        throwsArgumentError,
      );
      expect(
        () => DosageCalculator.roundToMeasurableMl(double.infinity),
        throwsArgumentError,
      );
    });
  });

  group('DosageCalculator.warnings', () {
    test('returns empty list for normal values', () {
      expect(
        DosageCalculator.warnings(weightKg: 10, mgPerKg: 5, maxMgPerKg: 10),
        isEmpty,
      );
      expect(
        DosageCalculator.warnings(weightKg: 0.5, mgPerKg: 2, maxMgPerKg: 2),
        isEmpty,
      );
    });

    test('warns when rate exceeds maxMgPerKg with vet wording', () {
      final result = DosageCalculator.warnings(
        weightKg: 10,
        mgPerKg: 15,
        maxMgPerKg: 10,
      );
      expect(result, hasLength(1));
      expect(result.first.toLowerCase(), contains('check with your vet'));
    });

    test('warns on very small and very large body weights', () {
      final small = DosageCalculator.warnings(weightKg: 0.25, mgPerKg: 5);
      expect(small, hasLength(1));
      expect(small.first.toLowerCase(), contains('check with your vet'));

      final large = DosageCalculator.warnings(weightKg: 120, mgPerKg: 5);
      expect(large, hasLength(1));
      expect(large.first.toLowerCase(), contains('check with your vet'));
    });

    test('warns on non-positive or non-finite inputs', () {
      final result = DosageCalculator.warnings(weightKg: 0, mgPerKg: double.nan);
      expect(result, hasLength(2));
      for (final msg in result) {
        expect(msg.toLowerCase(), contains('check with your vet'));
      }
    });
  });

  group('MedicationValidators', () {
    test('validateName accepts valid names and rejects empty or overlong', () {
      expect(MedicationValidators.validateName(null), isNotNull);
      expect(MedicationValidators.validateName('   '), isNotNull);
      expect(MedicationValidators.validateName('A' * 81), isNotNull);
      expect(MedicationValidators.validateName('A' * 80), isNull);
      expect(MedicationValidators.validateName('Carprofen'), isNull);
    });

    test('validateDoseMgPerKg validates positive finite bounds', () {
      expect(MedicationValidators.validateDoseMgPerKg(''), isNotNull);
      expect(MedicationValidators.validateDoseMgPerKg('abc'), isNotNull);
      expect(MedicationValidators.validateDoseMgPerKg('NaN'), isNotNull);
      expect(MedicationValidators.validateDoseMgPerKg('0'), isNotNull);
      expect(MedicationValidators.validateDoseMgPerKg('-1'), isNotNull);
      expect(MedicationValidators.validateDoseMgPerKg('10001'), isNotNull);
      expect(MedicationValidators.validateDoseMgPerKg('10000'), isNull);
      expect(MedicationValidators.validateDoseMgPerKg('2.5'), isNull);
    });

    test('validateConcentration validates positive finite bounds', () {
      expect(MedicationValidators.validateConcentration(null), isNotNull);
      expect(MedicationValidators.validateConcentration('0'), isNotNull);
      expect(MedicationValidators.validateConcentration('-5'), isNotNull);
      expect(MedicationValidators.validateConcentration('Infinity'), isNotNull);
      expect(MedicationValidators.validateConcentration('10001'), isNotNull);
      expect(MedicationValidators.validateConcentration('50'), isNull);
    });

    test('validateTabletStrength validates positive finite bounds', () {
      expect(MedicationValidators.validateTabletStrength(''), isNotNull);
      expect(MedicationValidators.validateTabletStrength('0'), isNotNull);
      expect(MedicationValidators.validateTabletStrength('-25'), isNotNull);
      expect(MedicationValidators.validateTabletStrength('10001'), isNotNull);
      expect(MedicationValidators.validateTabletStrength('25.5'), isNull);
    });

    test('validateFrequencyHours accepts integers in 1..168 only', () {
      expect(MedicationValidators.validateFrequencyHours(null), isNotNull);
      expect(MedicationValidators.validateFrequencyHours(''), isNotNull);
      expect(MedicationValidators.validateFrequencyHours('12.5'), isNotNull);
      expect(MedicationValidators.validateFrequencyHours('0'), isNotNull);
      expect(MedicationValidators.validateFrequencyHours('-8'), isNotNull);
      expect(MedicationValidators.validateFrequencyHours('169'), isNotNull);
      expect(MedicationValidators.validateFrequencyHours('1'), isNull);
      expect(MedicationValidators.validateFrequencyHours('12'), isNull);
      expect(MedicationValidators.validateFrequencyHours('168'), isNull);
    });

    test('validateCourseDates permits open-ended or same/later end date', () {
      expect(MedicationValidators.validateCourseDates(baseStart, null), isNull);
      expect(
        MedicationValidators.validateCourseDates(
          DateTime(2026, 12, 5, 18, 0),
          DateTime(2026, 12, 5, 8, 0),
        ),
        isNull,
      );
      expect(
        MedicationValidators.validateCourseDates(
          DateTime(2026, 12, 5),
          DateTime(2026, 12, 10),
        ),
        isNull,
      );
      expect(
        MedicationValidators.validateCourseDates(
          DateTime(2026, 12, 5),
          DateTime(2026, 12, 4),
        ),
        isNotNull,
      );
    });

    test('validateDoseMg validates positive finite bounds', () {
      expect(MedicationValidators.validateDoseMg(''), isNotNull);
      expect(MedicationValidators.validateDoseMg('0'), isNotNull);
      expect(MedicationValidators.validateDoseMg('-10'), isNotNull);
      expect(MedicationValidators.validateDoseMg('100001'), isNotNull);
      expect(MedicationValidators.validateDoseMg('100000'), isNull);
      expect(MedicationValidators.validateDoseMg('125.5'), isNull);
    });
  });
}
