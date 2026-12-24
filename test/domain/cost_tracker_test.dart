import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/cost_tracker.dart';
import 'package:pawlog/domain/logic/date_utils.dart';
import 'package:pawlog/domain/logic/vet_validators.dart';
import 'package:pawlog/domain/models/vet_visit.dart';

void main() {
  final fixedNow = DateTime(2026, 12, 26, 12, 0);

  CostEntryRecord makeEntry({
    required int id,
    String category = 'Food',
    required double amount,
    required DateTime spentAt,
    String? notes,
  }) {
    return CostEntryRecord(
      id: id,
      petId: 1,
      category: category,
      amount: amount,
      spentAt: spentAt,
      notes: notes,
    );
  }

  VetAppointmentRecord makeAppointment({
    required int id,
    VetVisitType visitType = VetVisitType.checkup,
    required DateTime scheduledAt,
    double? estimatedCost,
    double? actualCost,
    AppointmentStatus status = AppointmentStatus.completed,
  }) {
    final stamp = DateTime(2026, 12, 1, 9, 0);
    return VetAppointmentRecord(
      id: id,
      petId: 1,
      title: 'Visit $id',
      visitType: visitType,
      scheduledAt: scheduledAt,
      estimatedCost: estimatedCost,
      actualCost: actualCost,
      status: status,
      createdAt: stamp,
      updatedAt: stamp,
    );
  }

  group('CostTracker.summarizeCosts', () {
    test('returns zeroed summary for empty list', () {
      final summary = CostTracker.summarizeCosts(const []);
      expect(summary.total, 0.0);
      expect(summary.count, 0);
      expect(summary.average, 0.0);
      expect(summary.byCategory, isEmpty);
      expect(summary.largestAmount, 0.0);
      expect(summary.largestCategory, isNull);
    });

    test('aggregates single entry accurately', () {
      final summary = CostTracker.summarizeCosts([
        makeEntry(
          id: 1,
          category: 'Food',
          amount: 45.5,
          spentAt: DateTime(2026, 12, 10),
        ),
      ]);
      expect(summary.total, closeTo(45.5, 1e-9));
      expect(summary.count, 1);
      expect(summary.average, closeTo(45.5, 1e-9));
      expect(summary.byCategory, {'Food': 45.5});
      expect(summary.largestAmount, 45.5);
      expect(summary.largestCategory, 'Food');
    });

    test('aggregates multiple entries across categories and tracks largest entry', () {
      final summary = CostTracker.summarizeCosts([
        makeEntry(id: 1, category: 'Food', amount: 30.0, spentAt: DateTime(2026, 12, 1)),
        makeEntry(id: 2, category: 'Toys', amount: 15.0, spentAt: DateTime(2026, 12, 2)),
        makeEntry(id: 3, category: 'Food', amount: 25.0, spentAt: DateTime(2026, 12, 3)),
        makeEntry(id: 4, category: 'Insurance', amount: 42.0, spentAt: DateTime(2026, 12, 4)),
      ]);
      expect(summary.total, closeTo(112.0, 1e-9));
      expect(summary.count, 4);
      expect(summary.average, closeTo(28.0, 1e-9));
      expect(summary.byCategory['Food'], closeTo(55.0, 1e-9));
      expect(summary.byCategory['Toys'], closeTo(15.0, 1e-9));
      expect(summary.byCategory['Insurance'], closeTo(42.0, 1e-9));
      expect(summary.largestAmount, 42.0);
      expect(summary.largestCategory, 'Insurance');
    });

    test('trims whitespace categories and labels blank category Uncategorized', () {
      final summary = CostTracker.summarizeCosts([
        makeEntry(id: 1, category: '  Food  ', amount: 20.0, spentAt: fixedNow),
        makeEntry(id: 2, category: '   ', amount: 10.0, spentAt: fixedNow),
      ]);
      expect(summary.byCategory, {'Food': 20.0, 'Uncategorized': 10.0});
    });

    test('ignores non-finite amounts and returns unmodifiable map', () {
      final summary = CostTracker.summarizeCosts([
        makeEntry(id: 1, category: 'Food', amount: double.nan, spentAt: fixedNow),
        makeEntry(id: 2, category: 'Food', amount: double.infinity, spentAt: fixedNow),
        makeEntry(id: 3, category: 'Food', amount: 18.0, spentAt: fixedNow),
      ]);
      expect(summary.count, 1);
      expect(summary.total, 18.0);
      expect(() => summary.byCategory['Other'] = 1.0, throwsUnsupportedError);
    });

    test('returns zeroed summary when every entry amount is non-finite', () {
      final summary = CostTracker.summarizeCosts([
        makeEntry(id: 1, amount: double.nan, spentAt: fixedNow),
        makeEntry(id: 2, amount: double.negativeInfinity, spentAt: fixedNow),
      ]);
      expect(summary.count, 0);
      expect(summary.total, 0.0);
      expect(summary.average, 0.0);
      expect(summary.largestCategory, isNull);
    });
  });

  group('CostTracker.summarizeVetCosts', () {
    test('returns zeroed summary for empty appointment list', () {
      final summary = CostTracker.summarizeVetCosts(const []);
      expect(summary.total, 0.0);
      expect(summary.count, 0);
      expect(summary.average, 0.0);
      expect(summary.byCategory, isEmpty);
      expect(summary.largestCategory, isNull);
    });

    test('includes only completed appointments with finite effectiveCost', () {
      final summary = CostTracker.summarizeVetCosts([
        makeAppointment(
          id: 1,
          visitType: VetVisitType.checkup,
          scheduledAt: DateTime(2026, 10, 1),
          estimatedCost: 100.0,
          actualCost: 90.0,
          status: AppointmentStatus.completed,
        ),
        makeAppointment(
          id: 2,
          visitType: VetVisitType.vaccination,
          scheduledAt: DateTime(2026, 11, 1),
          estimatedCost: 60.0,
          status: AppointmentStatus.completed,
        ),
        makeAppointment(
          id: 3,
          visitType: VetVisitType.dental,
          scheduledAt: DateTime(2026, 12, 1),
          status: AppointmentStatus.completed,
        ),
        makeAppointment(
          id: 4,
          visitType: VetVisitType.surgery,
          scheduledAt: DateTime(2027, 1, 10),
          estimatedCost: 900.0,
          status: AppointmentStatus.scheduled,
        ),
        makeAppointment(
          id: 5,
          visitType: VetVisitType.emergency,
          scheduledAt: DateTime(2026, 9, 10),
          actualCost: 400.0,
          status: AppointmentStatus.cancelled,
        ),
        makeAppointment(
          id: 6,
          visitType: VetVisitType.labWork,
          scheduledAt: DateTime(2026, 8, 10),
          estimatedCost: 75.0,
          status: AppointmentStatus.missed,
        ),
      ]);

      expect(summary.count, 2);
      expect(summary.total, closeTo(150.0, 1e-9));
      expect(summary.average, closeTo(75.0, 1e-9));
      expect(summary.byCategory, {'Checkup': 90.0, 'Vaccination': 60.0});
      expect(summary.largestAmount, 90.0);
      expect(summary.largestCategory, 'Checkup');
    });

    test('ignores completed appointments whose effectiveCost is non-finite', () {
      final summary = CostTracker.summarizeVetCosts([
        makeAppointment(
          id: 1,
          scheduledAt: DateTime(2026, 11, 5),
          actualCost: double.infinity,
        ),
      ]);
      expect(summary.count, 0);
      expect(summary.total, 0.0);
    });
  });

  group('CostTracker.monthlyTotals and yearlyTotal', () {
    test('monthlyTotals returns all 12 months zeroed for empty input', () {
      final totals = CostTracker.monthlyTotals(const [], 2026);
      expect(totals.length, 12);
      for (var month = 1; month <= 12; month++) {
        expect(totals[month], 0.0);
      }
      expect(() => totals[1] = 10.0, throwsUnsupportedError);
    });

    test('monthlyTotals sums entries for the requested year only', () {
      final entries = [
        makeEntry(id: 1, amount: 25.0, spentAt: DateTime(2026, 1, 15)),
        makeEntry(id: 2, amount: 15.5, spentAt: DateTime(2026, 1, 28)),
        makeEntry(id: 3, amount: 80.0, spentAt: DateTime(2026, 12, 5)),
        makeEntry(id: 4, amount: 200.0, spentAt: DateTime(2025, 12, 31)),
        makeEntry(id: 5, amount: 300.0, spentAt: DateTime(2027, 1, 1)),
        makeEntry(id: 6, amount: double.nan, spentAt: DateTime(2026, 6, 10)),
      ];
      final totals = CostTracker.monthlyTotals(entries, 2026);
      expect(totals[1], closeTo(40.5, 1e-9));
      expect(totals[6], 0.0);
      expect(totals[12], closeTo(80.0, 1e-9));
      expect(totals[2], 0.0);
    });

    test('yearlyTotal sums matching calendar year and ignores others', () {
      final entries = [
        makeEntry(id: 1, amount: 50.0, spentAt: DateTime(2026, 2, 14)),
        makeEntry(id: 2, amount: 75.25, spentAt: DateTime(2026, 11, 2)),
        makeEntry(id: 3, amount: 99.0, spentAt: DateTime(2025, 12, 31)),
        makeEntry(id: 4, amount: 44.0, spentAt: DateTime(2027, 1, 1)),
      ];
      expect(CostTracker.yearlyTotal(entries, 2026), closeTo(125.25, 1e-9));
      expect(CostTracker.yearlyTotal(entries, 2024), 0.0);
    });
  });

  group('CostTracker.averageMonthlyCost', () {
    test('returns 0.0 for empty entries', () {
      expect(CostTracker.averageMonthlyCost(const [], fixedNow), 0.0);
    });

    test('uses minimum of 1 month when earliest entry is in current month', () {
      final entries = [
        makeEntry(id: 1, amount: 60.0, spentAt: DateTime(2026, 12, 2)),
        makeEntry(id: 2, amount: 40.0, spentAt: DateTime(2026, 12, 20)),
      ];
      expect(CostTracker.averageMonthlyCost(entries, fixedNow), closeTo(100.0, 1e-9));
    });

    test('averages across inclusive months since earliest entry', () {
      final entries = [
        makeEntry(id: 1, amount: 120.0, spentAt: DateTime(2026, 10, 15)),
        makeEntry(id: 2, amount: 180.0, spentAt: DateTime(2026, 12, 10)),
      ];
      // Oct, Nov, Dec 2026 = 3 months -> 300 / 3 = 100
      expect(CostTracker.averageMonthlyCost(entries, fixedNow), closeTo(100.0, 1e-9));
    });

    test('handles year boundaries and future-only entries cleanly', () {
      final crossYear = [
        makeEntry(id: 1, amount: 300.0, spentAt: DateTime(2025, 10, 1)),
      ];
      // Oct 2025 through Dec 2026 inclusive = 15 months -> 300 / 15 = 20
      expect(CostTracker.averageMonthlyCost(crossYear, fixedNow), closeTo(20.0, 1e-9));

      final futureOnly = [
        makeEntry(id: 2, amount: 55.0, spentAt: DateTime(2027, 3, 1)),
      ];
      expect(CostTracker.averageMonthlyCost(futureOnly, fixedNow), closeTo(55.0, 1e-9));
    });
  });

  group('CostTracker.budgetStatus', () {
    test('exposes readable labels for every BudgetStatus', () {
      expect(BudgetStatus.under.label, 'Under budget');
      expect(BudgetStatus.nearLimit.label, 'Near limit');
      expect(BudgetStatus.over.label, 'Over budget');
    });

    test('classifies under, exact 80% nearLimit, exact 100% nearLimit, and over', () {
      expect(
        CostTracker.budgetStatus(spentThisMonth: 79.99, monthlyBudget: 100.0),
        BudgetStatus.under,
      );
      expect(
        CostTracker.budgetStatus(spentThisMonth: 80.0, monthlyBudget: 100.0),
        BudgetStatus.nearLimit,
      );
      expect(
        CostTracker.budgetStatus(spentThisMonth: 100.0, monthlyBudget: 100.0),
        BudgetStatus.nearLimit,
      );
      expect(
        CostTracker.budgetStatus(spentThisMonth: 100.01, monthlyBudget: 100.0),
        BudgetStatus.over,
      );
    });

    test('handles zero or negative monthlyBudget safely', () {
      expect(
        CostTracker.budgetStatus(spentThisMonth: 0.0, monthlyBudget: 0.0),
        BudgetStatus.under,
      );
      expect(
        CostTracker.budgetStatus(spentThisMonth: 1.0, monthlyBudget: 0.0),
        BudgetStatus.over,
      );
      expect(
        CostTracker.budgetStatus(spentThisMonth: 0.0, monthlyBudget: -50.0),
        BudgetStatus.under,
      );
    });
  });

  group('CostTracker.formatMoney', () {
    test('uses symbols for USD, EUR, GBP, and INR with 2 decimals', () {
      expect(CostTracker.formatMoney(12.5, 'USD'), '\$12.50');
      expect(CostTracker.formatMoney(12.5, 'EUR'), '€12.50');
      expect(CostTracker.formatMoney(12.5, 'GBP'), '£12.50');
      expect(CostTracker.formatMoney(12.5, 'INR'), '₹12.50');
    });

    test('normalizes lowercase and padded currency codes', () {
      expect(CostTracker.formatMoney(9.999, ' usd '), '\$10.00');
      expect(CostTracker.formatMoney(5.0, 'cad'), 'CAD 5.00');
    });

    test('uses uppercase code prefix for other currencies and handles empty code', () {
      expect(CostTracker.formatMoney(250, 'JPY'), 'JPY 250.00');
      expect(CostTracker.formatMoney(18.2, ''), '18.20');
    });

    test('formats negative amounts and avoids minus sign on negative zero', () {
      expect(CostTracker.formatMoney(-15.75, 'USD'), '-\$15.75');
      expect(CostTracker.formatMoney(-42.0, 'AUD'), '-AUD 42.00');
      expect(CostTracker.formatMoney(-0.0, 'USD'), '\$0.00');
      expect(CostTracker.formatMoney(-0.001, 'EUR'), '€0.00');
    });
  });

  group('VetValidators', () {
    test('validateTitle enforces required and max 80 character limit', () {
      expect(VetValidators.validateTitle('Annual checkup'), isNull);
      expect(VetValidators.validateTitle('a' * 80), isNull);
      expect(VetValidators.validateTitle(null), isNotNull);
      expect(VetValidators.validateTitle('   '), isNotNull);
      expect(VetValidators.validateTitle('a' * 81), isNotNull);
    });

    test('validateCost allows optional blank and validates 0..1000000 inclusive', () {
      expect(VetValidators.validateCost(null), isNull);
      expect(VetValidators.validateCost('   '), isNull);
      expect(VetValidators.validateCost('0'), isNull);
      expect(VetValidators.validateCost('49.95'), isNull);
      expect(VetValidators.validateCost('1000000'), isNull);
      expect(VetValidators.validateCost('-0.01'), isNotNull);
      expect(VetValidators.validateCost('1000000.01'), isNotNull);
      expect(VetValidators.validateCost('abc'), isNotNull);
      expect(VetValidators.validateCost('NaN'), isNotNull);
      expect(VetValidators.validateCost('Infinity'), isNotNull);
    });

    test('validateClinic allows optional blank and enforces max 80 characters', () {
      expect(VetValidators.validateClinic(null), isNull);
      expect(VetValidators.validateClinic(''), isNull);
      expect(VetValidators.validateClinic('Happy Paws Clinic'), isNull);
      expect(VetValidators.validateClinic('c' * 80), isNull);
      expect(VetValidators.validateClinic('c' * 81), isNotNull);
    });

    test('validateAppointmentDate allows past/today/5-year boundary and rejects beyond', () {
      expect(
        VetValidators.validateAppointmentDate(DateTime(2020, 1, 1), fixedNow),
        isNull,
      );
      expect(
        VetValidators.validateAppointmentDate(fixedNow, fixedNow),
        isNull,
      );
      expect(
        VetValidators.validateAppointmentDate(
          DateTime(2031, 12, 26, 23, 59),
          fixedNow,
        ),
        isNull,
      );
      expect(
        VetValidators.validateAppointmentDate(
          DateTime(2031, 12, 27, 0, 0),
          fixedNow,
        ),
        isNotNull,
      );
    });

    test('validateAppointmentDate handles leap day 2028-02-29 without rolling to March', () {
      final leapNow = DateTime(2028, 2, 29);
      expect(
        VetValidators.validateAppointmentDate(DateTime(2033, 2, 28), leapNow),
        isNull,
      );
      expect(
        VetValidators.validateAppointmentDate(DateTime(2033, 3, 1), leapNow),
        isNotNull,
      );
    });

    test('validateCategory enforces required and max 40 character limit', () {
      expect(VetValidators.validateCategory('Food'), isNull);
      expect(VetValidators.validateCategory('k' * 40), isNull);
      expect(VetValidators.validateCategory(null), isNotNull);
      expect(VetValidators.validateCategory('  '), isNotNull);
      expect(VetValidators.validateCategory('k' * 41), isNotNull);
    });
  });

  group('Fixed-date and enum strict parsing', () {
    test('PawDateUtils.tryParseIso parses fixed ISO dates and rejects invalid values', () {
      expect(PawDateUtils.tryParseIso('2026-12-26'), DateTime(2026, 12, 26));
      expect(
        PawDateUtils.tryParseIso(' 2026-12-26T17:44:08Z '),
        DateTime.utc(2026, 12, 26, 17, 44, 8),
      );
      expect(PawDateUtils.tryParseIso(''), isNull);
      expect(PawDateUtils.tryParseIso('not-a-date'), isNull);
      expect(PawDateUtils.tryParseIso(null), isNull);
      expect(PawDateUtils.tryParseIso(20261226), isNull);
    });

    test('VetVisitType and AppointmentStatus tryParseStrict handle fixed storage keys', () {
      expect(VetVisitType.tryParseStrict('follow_up'), VetVisitType.followUp);
      expect(VetVisitType.tryParseStrict('lab_work'), VetVisitType.labWork);
      expect(VetVisitType.tryParseStrict('invalid'), isNull);
      expect(AppointmentStatus.tryParseStrict('scheduled'), AppointmentStatus.scheduled);
      expect(AppointmentStatus.tryParseStrict('missed'), AppointmentStatus.missed);
      expect(AppointmentStatus.tryParseStrict('pending'), isNull);
    });
  });
}
