import 'package:drift/drift.dart';

import '../domain/models/body_condition.dart';
import '../domain/models/feeding.dart';
import '../domain/models/grooming.dart';
import '../domain/models/health_diary.dart';
import '../domain/models/medication.dart';
import '../domain/models/pet_document.dart';
import '../domain/models/saved_filter.dart';
import '../domain/models/species.dart';
import '../domain/models/training.dart';
import '../domain/models/vet_visit.dart';
import '../domain/models/walk.dart';
import 'pawlog_database.dart';

/// Repository for the care-expansion tables (schema v2): medication,
/// feeding, walks, grooming, vet appointments, costs, health diary,
/// training, documents, saved filters, photos, and weight goals.
///
/// All tables start empty and only ever hold user-entered data. Insert
/// methods take a domain record (its `id` is ignored) and return the new
/// row id; update methods take a record carrying the row id.
class CareRepository {
  CareRepository(this.db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final PawLogDatabase db;
  final DateTime Function() _clock;

  DateTime get now => _clock();

  static String? _blank(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  // -------------------------------------------------------------------------
  // Medication plans and doses
  // -------------------------------------------------------------------------

  Stream<List<MedicationPlanRecord>> watchMedicationPlans() =>
      (db.select(db.medicationPlans)
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch()
          .map((rows) => rows.map(_mapMedicationPlan).toList());

  Stream<List<MedicationDoseRecord>> watchMedicationDoses() =>
      (db.select(db.medicationDoses)
            ..orderBy([
              (t) => OrderingTerm.desc(t.givenAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map(_mapMedicationDose).toList());

  Future<int> createMedicationPlan(MedicationPlanRecord plan) {
    final ts = now;
    return db.into(db.medicationPlans).insert(
          MedicationPlansCompanion.insert(
            petId: plan.petId,
            name: plan.name.trim(),
            doseMgPerKg: plan.doseMgPerKg,
            concentrationMgPerMl: Value(plan.concentrationMgPerMl),
            tabletStrengthMg: Value(plan.tabletStrengthMg),
            frequencyHours: plan.frequencyHours,
            startDate: plan.startDate,
            endDate: Value(plan.endDate),
            instructions: Value(_blank(plan.instructions)),
            isActive: Value(plan.isActive),
            createdAt: ts,
            updatedAt: ts,
          ),
        );
  }

  Future<void> updateMedicationPlan(MedicationPlanRecord plan) async {
    await (db.update(db.medicationPlans)..where((t) => t.id.equals(plan.id)))
        .write(
      MedicationPlansCompanion(
        name: Value(plan.name.trim()),
        doseMgPerKg: Value(plan.doseMgPerKg),
        concentrationMgPerMl: Value(plan.concentrationMgPerMl),
        tabletStrengthMg: Value(plan.tabletStrengthMg),
        frequencyHours: Value(plan.frequencyHours),
        startDate: Value(plan.startDate),
        endDate: Value(plan.endDate),
        instructions: Value(_blank(plan.instructions)),
        isActive: Value(plan.isActive),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> deleteMedicationPlan(int id) async {
    await (db.delete(db.medicationPlans)..where((t) => t.id.equals(id))).go();
  }

  Future<int> logMedicationDose(MedicationDoseRecord dose) {
    return db.into(db.medicationDoses).insert(
          MedicationDosesCompanion.insert(
            planId: dose.planId,
            petId: dose.petId,
            givenAt: dose.givenAt,
            doseMg: dose.doseMg,
            volumeMl: Value(dose.volumeMl),
            status: Value(dose.status.storageKey),
            notes: Value(_blank(dose.notes)),
          ),
        );
  }

  Future<void> deleteMedicationDose(int id) async {
    await (db.delete(db.medicationDoses)..where((t) => t.id.equals(id))).go();
  }

  MedicationPlanRecord _mapMedicationPlan(MedicationPlan row) =>
      MedicationPlanRecord(
        id: row.id,
        petId: row.petId,
        name: row.name,
        doseMgPerKg: row.doseMgPerKg,
        concentrationMgPerMl: row.concentrationMgPerMl,
        tabletStrengthMg: row.tabletStrengthMg,
        frequencyHours: row.frequencyHours,
        startDate: row.startDate,
        endDate: row.endDate,
        instructions: row.instructions,
        isActive: row.isActive,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  MedicationDoseRecord _mapMedicationDose(MedicationDose row) =>
      MedicationDoseRecord(
        id: row.id,
        planId: row.planId,
        petId: row.petId,
        givenAt: row.givenAt,
        doseMg: row.doseMg,
        volumeMl: row.volumeMl,
        status: DoseStatus.fromStorageKey(row.status),
        notes: row.notes,
      );

  // -------------------------------------------------------------------------
  // Feeding plans and meal logs
  // -------------------------------------------------------------------------

  Stream<List<FeedingPlanRecord>> watchFeedingPlans() =>
      (db.select(db.feedingPlans)..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .watch()
          .map((rows) => rows.map(_mapFeedingPlan).toList());

  Stream<List<MealLogRecord>> watchMealLogs() => (db.select(db.mealLogs)
        ..orderBy([
          (t) => OrderingTerm.desc(t.fedAt),
          (t) => OrderingTerm.desc(t.id),
        ]))
      .watch()
      .map((rows) => rows.map(_mapMealLog).toList());

  Future<int> createFeedingPlan(FeedingPlanRecord plan) {
    final ts = now;
    return db.into(db.feedingPlans).insert(
          FeedingPlansCompanion.insert(
            petId: plan.petId,
            mealsPerDay: Value(plan.mealsPerDay),
            foodName: Value(_blank(plan.foodName)),
            kcalPer100g: Value(plan.kcalPer100g),
            activityLevel: Value(plan.activityLevel.storageKey),
            lifeStage: Value(plan.lifeStage.storageKey),
            isActive: Value(plan.isActive),
            createdAt: ts,
            updatedAt: ts,
          ),
        );
  }

  Future<void> updateFeedingPlan(FeedingPlanRecord plan) async {
    await (db.update(db.feedingPlans)..where((t) => t.id.equals(plan.id)))
        .write(
      FeedingPlansCompanion(
        mealsPerDay: Value(plan.mealsPerDay),
        foodName: Value(_blank(plan.foodName)),
        kcalPer100g: Value(plan.kcalPer100g),
        activityLevel: Value(plan.activityLevel.storageKey),
        lifeStage: Value(plan.lifeStage.storageKey),
        isActive: Value(plan.isActive),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> deleteFeedingPlan(int id) async {
    await (db.delete(db.feedingPlans)..where((t) => t.id.equals(id))).go();
  }

  Future<int> logMeal(MealLogRecord meal) {
    return db.into(db.mealLogs).insert(
          MealLogsCompanion.insert(
            petId: meal.petId,
            fedAt: meal.fedAt,
            foodName: meal.foodName.trim(),
            grams: meal.grams,
            kcalPer100g: Value(meal.kcalPer100g),
            mealType: Value(meal.mealType.storageKey),
            notes: Value(_blank(meal.notes)),
          ),
        );
  }

  Future<void> deleteMealLog(int id) async {
    await (db.delete(db.mealLogs)..where((t) => t.id.equals(id))).go();
  }

  FeedingPlanRecord _mapFeedingPlan(FeedingPlan row) => FeedingPlanRecord(
        id: row.id,
        petId: row.petId,
        mealsPerDay: row.mealsPerDay,
        foodName: row.foodName,
        kcalPer100g: row.kcalPer100g,
        activityLevel:
            ActivityLevel.tryParseStrict(row.activityLevel) ??
                ActivityLevel.moderate,
        lifeStage: LifeStage.tryParseStrict(row.lifeStage) ?? LifeStage.adult,
        isActive: row.isActive,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  MealLogRecord _mapMealLog(MealLog row) => MealLogRecord(
        id: row.id,
        petId: row.petId,
        fedAt: row.fedAt,
        foodName: row.foodName,
        grams: row.grams,
        kcalPer100g: row.kcalPer100g,
        mealType: MealType.fromStorageKey(row.mealType),
        notes: row.notes,
      );
}
