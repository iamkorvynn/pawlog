import 'package:drift/drift.dart';

import '../domain/logic/backup_care_codec.dart';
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
import 'pawlog_database.dart' hide BodyConditionEntry;
import 'pawlog_database.dart' as db_row show BodyConditionEntry;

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

  // -------------------------------------------------------------------------
  // Walk goals and logs
  // -------------------------------------------------------------------------

  Stream<List<WalkGoalRecord>> watchWalkGoals() =>
      (db.select(db.walkGoals)..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .watch()
          .map((rows) => rows.map(_mapWalkGoal).toList());

  Stream<List<WalkLogRecord>> watchWalkLogs() => (db.select(db.walkLogs)
        ..orderBy([
          (t) => OrderingTerm.desc(t.startedAt),
          (t) => OrderingTerm.desc(t.id),
        ]))
      .watch()
      .map((rows) => rows.map(_mapWalkLog).toList());

  Future<int> createWalkGoal(WalkGoalRecord goal) {
    final ts = now;
    return db.into(db.walkGoals).insert(
          WalkGoalsCompanion.insert(
            petId: goal.petId,
            weeklyDistanceKm: goal.weeklyDistanceKm,
            weeklyMinutes: goal.weeklyMinutes,
            dailyWalks: Value(goal.dailyWalks),
            isActive: Value(goal.isActive),
            createdAt: ts,
            updatedAt: ts,
          ),
        );
  }

  Future<void> updateWalkGoal(WalkGoalRecord goal) async {
    await (db.update(db.walkGoals)..where((t) => t.id.equals(goal.id))).write(
      WalkGoalsCompanion(
        weeklyDistanceKm: Value(goal.weeklyDistanceKm),
        weeklyMinutes: Value(goal.weeklyMinutes),
        dailyWalks: Value(goal.dailyWalks),
        isActive: Value(goal.isActive),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> deleteWalkGoal(int id) async {
    await (db.delete(db.walkGoals)..where((t) => t.id.equals(id))).go();
  }

  Future<int> logWalk(WalkLogRecord walk) {
    return db.into(db.walkLogs).insert(
          WalkLogsCompanion.insert(
            petId: walk.petId,
            startedAt: walk.startedAt,
            durationMinutes: walk.durationMinutes,
            distanceKm: walk.distanceKm,
            intensity: Value(walk.intensity.storageKey),
            routeNotes: Value(_blank(walk.routeNotes)),
            notes: Value(_blank(walk.notes)),
          ),
        );
  }

  Future<void> deleteWalkLog(int id) async {
    await (db.delete(db.walkLogs)..where((t) => t.id.equals(id))).go();
  }

  WalkGoalRecord _mapWalkGoal(WalkGoal row) => WalkGoalRecord(
        id: row.id,
        petId: row.petId,
        weeklyDistanceKm: row.weeklyDistanceKm,
        weeklyMinutes: row.weeklyMinutes,
        dailyWalks: row.dailyWalks,
        isActive: row.isActive,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  WalkLogRecord _mapWalkLog(WalkLog row) => WalkLogRecord(
        id: row.id,
        petId: row.petId,
        startedAt: row.startedAt,
        durationMinutes: row.durationMinutes,
        distanceKm: row.distanceKm,
        intensity: WalkIntensity.fromStorageKey(row.intensity),
        routeNotes: row.routeNotes,
        notes: row.notes,
      );

  // -------------------------------------------------------------------------
  // Grooming plans and logs
  // -------------------------------------------------------------------------

  Stream<List<GroomingPlanRecord>> watchGroomingPlans() =>
      (db.select(db.groomingPlans)
            ..orderBy([(t) => OrderingTerm.asc(t.nextDueAt)]))
          .watch()
          .map((rows) => rows.map(_mapGroomingPlan).toList());

  Stream<List<GroomingLogRecord>> watchGroomingLogs() =>
      (db.select(db.groomingLogs)
            ..orderBy([
              (t) => OrderingTerm.desc(t.groomedAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map(_mapGroomingLog).toList());

  Future<int> createGroomingPlan(GroomingPlanRecord plan) {
    final ts = now;
    return db.into(db.groomingPlans).insert(
          GroomingPlansCompanion.insert(
            petId: plan.petId,
            service: plan.service.storageKey,
            intervalDays: plan.intervalDays,
            coatType: Value(plan.coatType.storageKey),
            lastGroomedAt: Value(plan.lastGroomedAt),
            nextDueAt: plan.nextDueAt,
            isActive: Value(plan.isActive),
            createdAt: ts,
            updatedAt: ts,
          ),
        );
  }

  Future<void> updateGroomingPlan(GroomingPlanRecord plan) async {
    await (db.update(db.groomingPlans)..where((t) => t.id.equals(plan.id)))
        .write(
      GroomingPlansCompanion(
        service: Value(plan.service.storageKey),
        intervalDays: Value(plan.intervalDays),
        coatType: Value(plan.coatType.storageKey),
        lastGroomedAt: Value(plan.lastGroomedAt),
        nextDueAt: Value(plan.nextDueAt),
        isActive: Value(plan.isActive),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> deleteGroomingPlan(int id) async {
    await (db.delete(db.groomingPlans)..where((t) => t.id.equals(id))).go();
  }

  /// Logs a grooming session and, when it belongs to a plan, advances the
  /// plan's last/next dates in the same transaction.
  Future<int> logGrooming(GroomingLogRecord log, {int? planId}) {
    return db.transaction(() async {
      final id = await db.into(db.groomingLogs).insert(
            GroomingLogsCompanion.insert(
              petId: log.petId,
              groomedAt: log.groomedAt,
              service: log.service.storageKey,
              cost: Value(log.cost),
              groomerName: Value(_blank(log.groomerName)),
              nextDueAt: Value(log.nextDueAt),
              notes: Value(_blank(log.notes)),
            ),
          );
      if (planId != null && log.nextDueAt != null) {
        await (db.update(db.groomingPlans)
              ..where((t) => t.id.equals(planId)))
            .write(
          GroomingPlansCompanion(
            lastGroomedAt: Value(log.groomedAt),
            nextDueAt: Value(log.nextDueAt!),
            updatedAt: Value(now),
          ),
        );
      }
      return id;
    });
  }

  Future<void> deleteGroomingLog(int id) async {
    await (db.delete(db.groomingLogs)..where((t) => t.id.equals(id))).go();
  }

  GroomingPlanRecord _mapGroomingPlan(GroomingPlan row) => GroomingPlanRecord(
        id: row.id,
        petId: row.petId,
        service: GroomingService.fromStorageKey(row.service),
        intervalDays: row.intervalDays,
        coatType: CoatType.tryParseStrict(row.coatType) ?? CoatType.medium,
        lastGroomedAt: row.lastGroomedAt,
        nextDueAt: row.nextDueAt,
        isActive: row.isActive,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  GroomingLogRecord _mapGroomingLog(GroomingLog row) => GroomingLogRecord(
        id: row.id,
        petId: row.petId,
        groomedAt: row.groomedAt,
        service: GroomingService.fromStorageKey(row.service),
        cost: row.cost,
        groomerName: row.groomerName,
        nextDueAt: row.nextDueAt,
        notes: row.notes,
      );

  // -------------------------------------------------------------------------
  // Vet appointments and cost entries
  // -------------------------------------------------------------------------

  Stream<List<VetAppointmentRecord>> watchVetAppointments() =>
      (db.select(db.vetAppointments)
            ..orderBy([(t) => OrderingTerm.asc(t.scheduledAt)]))
          .watch()
          .map((rows) => rows.map(_mapVetAppointment).toList());

  Stream<List<CostEntryRecord>> watchCostEntries() =>
      (db.select(db.costEntries)
            ..orderBy([
              (t) => OrderingTerm.desc(t.spentAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map(_mapCostEntry).toList());

  Future<int> createVetAppointment(VetAppointmentRecord appt) {
    final ts = now;
    return db.into(db.vetAppointments).insert(
          VetAppointmentsCompanion.insert(
            petId: appt.petId,
            title: appt.title.trim(),
            visitType: Value(appt.visitType.storageKey),
            scheduledAt: appt.scheduledAt,
            clinic: Value(_blank(appt.clinic)),
            vetName: Value(_blank(appt.vetName)),
            estimatedCost: Value(appt.estimatedCost),
            actualCost: Value(appt.actualCost),
            status: Value(appt.status.storageKey),
            notes: Value(_blank(appt.notes)),
            createdAt: ts,
            updatedAt: ts,
          ),
        );
  }

  Future<void> updateVetAppointment(VetAppointmentRecord appt) async {
    await (db.update(db.vetAppointments)..where((t) => t.id.equals(appt.id)))
        .write(
      VetAppointmentsCompanion(
        title: Value(appt.title.trim()),
        visitType: Value(appt.visitType.storageKey),
        scheduledAt: Value(appt.scheduledAt),
        clinic: Value(_blank(appt.clinic)),
        vetName: Value(_blank(appt.vetName)),
        estimatedCost: Value(appt.estimatedCost),
        actualCost: Value(appt.actualCost),
        status: Value(appt.status.storageKey),
        notes: Value(_blank(appt.notes)),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> deleteVetAppointment(int id) async {
    await (db.delete(db.vetAppointments)..where((t) => t.id.equals(id))).go();
  }

  Future<int> addCostEntry(CostEntryRecord entry) {
    return db.into(db.costEntries).insert(
          CostEntriesCompanion.insert(
            petId: entry.petId,
            category: entry.category.trim(),
            amount: entry.amount,
            spentAt: entry.spentAt,
            notes: Value(_blank(entry.notes)),
          ),
        );
  }

  Future<void> deleteCostEntry(int id) async {
    await (db.delete(db.costEntries)..where((t) => t.id.equals(id))).go();
  }

  VetAppointmentRecord _mapVetAppointment(VetAppointment row) =>
      VetAppointmentRecord(
        id: row.id,
        petId: row.petId,
        title: row.title,
        visitType: VetVisitType.fromStorageKey(row.visitType),
        scheduledAt: row.scheduledAt,
        clinic: row.clinic,
        vetName: row.vetName,
        estimatedCost: row.estimatedCost,
        actualCost: row.actualCost,
        status:
            AppointmentStatus.tryParseStrict(row.status) ??
                AppointmentStatus.scheduled,
        notes: row.notes,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  CostEntryRecord _mapCostEntry(CostEntry row) => CostEntryRecord(
        id: row.id,
        petId: row.petId,
        category: row.category,
        amount: row.amount,
        spentAt: row.spentAt,
        notes: row.notes,
      );

  // -------------------------------------------------------------------------
  // Symptom / health diary
  // -------------------------------------------------------------------------

  Stream<List<SymptomEntryRecord>> watchSymptomEntries() =>
      (db.select(db.symptomEntries)
            ..orderBy([
              (t) => OrderingTerm.desc(t.observedAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map(_mapSymptomEntry).toList());

  Future<int> addSymptomEntry(SymptomEntryRecord entry) {
    return db.into(db.symptomEntries).insert(
          SymptomEntriesCompanion.insert(
            petId: entry.petId,
            observedAt: entry.observedAt,
            symptom: entry.symptom.storageKey,
            severity: Value(entry.severity.storageKey),
            appetite: Value(entry.appetite.storageKey),
            energy: Value(entry.energy.storageKey),
            temperatureC: Value(entry.temperatureC),
            vetContacted: Value(entry.vetContacted),
            notes: Value(_blank(entry.notes)),
          ),
        );
  }

  Future<void> updateSymptomEntry(SymptomEntryRecord entry) async {
    await (db.update(db.symptomEntries)..where((t) => t.id.equals(entry.id)))
        .write(
      SymptomEntriesCompanion(
        observedAt: Value(entry.observedAt),
        symptom: Value(entry.symptom.storageKey),
        severity: Value(entry.severity.storageKey),
        appetite: Value(entry.appetite.storageKey),
        energy: Value(entry.energy.storageKey),
        temperatureC: Value(entry.temperatureC),
        vetContacted: Value(entry.vetContacted),
        notes: Value(_blank(entry.notes)),
      ),
    );
  }

  Future<void> deleteSymptomEntry(int id) async {
    await (db.delete(db.symptomEntries)..where((t) => t.id.equals(id))).go();
  }

  SymptomEntryRecord _mapSymptomEntry(SymptomEntry row) => SymptomEntryRecord(
        id: row.id,
        petId: row.petId,
        observedAt: row.observedAt,
        symptom: SymptomType.fromStorageKey(row.symptom),
        severity: Severity.tryParseStrict(row.severity) ?? Severity.mild,
        appetite:
            AppetiteLevel.tryParseStrict(row.appetite) ?? AppetiteLevel.normal,
        energy: EnergyLevel.tryParseStrict(row.energy) ?? EnergyLevel.normal,
        temperatureC: row.temperatureC,
        vetContacted: row.vetContacted,
        notes: row.notes,
      );

  // -------------------------------------------------------------------------
  // Training goals and entries
  // -------------------------------------------------------------------------

  Stream<List<TrainingGoalRecord>> watchTrainingGoals() =>
      (db.select(db.trainingGoals)..orderBy([(t) => OrderingTerm.asc(t.skill)]))
          .watch()
          .map((rows) => rows.map(_mapTrainingGoal).toList());

  Stream<List<TrainingEntryRecord>> watchTrainingEntries() =>
      (db.select(db.trainingEntries)
            ..orderBy([
              (t) => OrderingTerm.desc(t.trainedAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map(_mapTrainingEntry).toList());

  Future<int> createTrainingGoal(TrainingGoalRecord goal) {
    final ts = now;
    return db.into(db.trainingGoals).insert(
          TrainingGoalsCompanion.insert(
            petId: goal.petId,
            skill: goal.skill.trim(),
            category: Value(goal.category.storageKey),
            targetLevel: Value(goal.targetLevel.storageKey),
            targetDate: Value(goal.targetDate),
            currentLevel: Value(goal.currentLevel.storageKey),
            isActive: Value(goal.isActive),
            createdAt: ts,
            updatedAt: ts,
          ),
        );
  }

  Future<void> updateTrainingGoal(TrainingGoalRecord goal) async {
    await (db.update(db.trainingGoals)..where((t) => t.id.equals(goal.id)))
        .write(
      TrainingGoalsCompanion(
        skill: Value(goal.skill.trim()),
        category: Value(goal.category.storageKey),
        targetLevel: Value(goal.targetLevel.storageKey),
        targetDate: Value(goal.targetDate),
        currentLevel: Value(goal.currentLevel.storageKey),
        isActive: Value(goal.isActive),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> deleteTrainingGoal(int id) async {
    await (db.delete(db.trainingGoals)..where((t) => t.id.equals(id))).go();
  }

  Future<int> logTraining(TrainingEntryRecord entry) {
    return db.into(db.trainingEntries).insert(
          TrainingEntriesCompanion.insert(
            petId: entry.petId,
            trainedAt: entry.trainedAt,
            skill: entry.skill.trim(),
            category: Value(entry.category.storageKey),
            durationMinutes: entry.durationMinutes,
            successRate: Value(entry.successRate.clamp(0, 1).toDouble()),
            isMilestone: Value(entry.isMilestone),
            notes: Value(_blank(entry.notes)),
          ),
        );
  }

  Future<void> deleteTrainingEntry(int id) async {
    await (db.delete(db.trainingEntries)..where((t) => t.id.equals(id))).go();
  }

  TrainingGoalRecord _mapTrainingGoal(TrainingGoal row) => TrainingGoalRecord(
        id: row.id,
        petId: row.petId,
        skill: row.skill,
        category:
            TrainingCategory.tryParseStrict(row.category) ??
                TrainingCategory.obedience,
        targetLevel:
            SkillLevel.tryParseStrict(row.targetLevel) ?? SkillLevel.reliable,
        targetDate: row.targetDate,
        currentLevel:
            SkillLevel.tryParseStrict(row.currentLevel) ?? SkillLevel.beginner,
        isActive: row.isActive,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  TrainingEntryRecord _mapTrainingEntry(TrainingEntry row) =>
      TrainingEntryRecord(
        id: row.id,
        petId: row.petId,
        trainedAt: row.trainedAt,
        skill: row.skill,
        category:
            TrainingCategory.tryParseStrict(row.category) ??
                TrainingCategory.obedience,
        durationMinutes: row.durationMinutes,
        successRate: row.successRate,
        isMilestone: row.isMilestone,
        notes: row.notes,
      );

  // -------------------------------------------------------------------------
  // Pet documents vault
  // -------------------------------------------------------------------------

  Stream<List<PetDocumentRecord>> watchPetDocuments() =>
      (db.select(db.petDocuments)..orderBy([(t) => OrderingTerm.asc(t.title)]))
          .watch()
          .map((rows) => rows.map(_mapPetDocument).toList());

  Future<int> createPetDocument(PetDocumentRecord doc) {
    final ts = now;
    return db.into(db.petDocuments).insert(
          PetDocumentsCompanion.insert(
            petId: doc.petId,
            title: doc.title.trim(),
            category: Value(doc.category.storageKey),
            issuedAt: Value(doc.issuedAt),
            expiresAt: Value(doc.expiresAt),
            referenceNumber: Value(_blank(doc.referenceNumber)),
            issuer: Value(_blank(doc.issuer)),
            filePath: Value(_blank(doc.filePath)),
            notes: Value(_blank(doc.notes)),
            createdAt: ts,
            updatedAt: ts,
          ),
        );
  }

  Future<void> updatePetDocument(PetDocumentRecord doc) async {
    await (db.update(db.petDocuments)..where((t) => t.id.equals(doc.id)))
        .write(
      PetDocumentsCompanion(
        title: Value(doc.title.trim()),
        category: Value(doc.category.storageKey),
        issuedAt: Value(doc.issuedAt),
        expiresAt: Value(doc.expiresAt),
        referenceNumber: Value(_blank(doc.referenceNumber)),
        issuer: Value(_blank(doc.issuer)),
        filePath: Value(_blank(doc.filePath)),
        notes: Value(_blank(doc.notes)),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> deletePetDocument(int id) async {
    await (db.delete(db.petDocuments)..where((t) => t.id.equals(id))).go();
  }

  PetDocumentRecord _mapPetDocument(PetDocument row) => PetDocumentRecord(
        id: row.id,
        petId: row.petId,
        title: row.title,
        category: DocumentCategory.fromStorageKey(row.category),
        issuedAt: row.issuedAt,
        expiresAt: row.expiresAt,
        referenceNumber: row.referenceNumber,
        issuer: row.issuer,
        filePath: row.filePath,
        notes: row.notes,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  // -------------------------------------------------------------------------
  // Saved filters and photo timeline
  // -------------------------------------------------------------------------

  Stream<List<SavedFilterRecord>> watchSavedFilters() =>
      (db.select(db.savedFilters)..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch()
          .map((rows) => rows.map(_mapSavedFilter).toList());

  Stream<List<PhotoEntryRecord>> watchPhotoEntries() =>
      (db.select(db.photoEntries)
            ..orderBy([
              (t) => OrderingTerm.desc(t.takenAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map(_mapPhotoEntry).toList());

  Future<int> createSavedFilter(SavedFilterRecord filter) {
    final ts = now;
    return db.into(db.savedFilters).insert(
          SavedFiltersCompanion.insert(
            name: filter.name.trim(),
            query: Value(filter.query.trim()),
            species: Value(filter.species?.storageKey),
            sortKey: Value(filter.sortKey),
            onlyOverdue: Value(filter.onlyOverdue),
            includeArchived: Value(filter.includeArchived),
            createdAt: ts,
            updatedAt: ts,
          ),
        );
  }

  Future<void> updateSavedFilter(SavedFilterRecord filter) async {
    await (db.update(db.savedFilters)..where((t) => t.id.equals(filter.id)))
        .write(
      SavedFiltersCompanion(
        name: Value(filter.name.trim()),
        query: Value(filter.query.trim()),
        species: Value(filter.species?.storageKey),
        sortKey: Value(filter.sortKey),
        onlyOverdue: Value(filter.onlyOverdue),
        includeArchived: Value(filter.includeArchived),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> deleteSavedFilter(int id) async {
    await (db.delete(db.savedFilters)..where((t) => t.id.equals(id))).go();
  }

  Future<int> addPhotoEntry(PhotoEntryRecord photo) {
    return db.into(db.photoEntries).insert(
          PhotoEntriesCompanion.insert(
            petId: photo.petId,
            photoPath: photo.photoPath,
            takenAt: photo.takenAt,
            caption: Value(_blank(photo.caption)),
            milestone: Value(_blank(photo.milestone)),
          ),
        );
  }

  Future<void> deletePhotoEntry(int id) async {
    await (db.delete(db.photoEntries)..where((t) => t.id.equals(id))).go();
  }

  SavedFilterRecord _mapSavedFilter(SavedFilter row) => SavedFilterRecord(
        id: row.id,
        name: row.name,
        query: row.query,
        species: PetSpecies.tryParseStrict(row.species),
        sortKey: row.sortKey,
        onlyOverdue: row.onlyOverdue,
        includeArchived: row.includeArchived,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  PhotoEntryRecord _mapPhotoEntry(PhotoEntry row) => PhotoEntryRecord(
        id: row.id,
        petId: row.petId,
        photoPath: row.photoPath,
        takenAt: row.takenAt,
        caption: row.caption,
        milestone: row.milestone,
      );

  // -------------------------------------------------------------------------
  // Weight goals and body-condition entries
  // -------------------------------------------------------------------------

  Stream<List<WeightGoalRecord>> watchWeightGoals() =>
      (db.select(db.weightGoals)..orderBy([(t) => OrderingTerm.desc(t.id)]))
          .watch()
          .map((rows) => rows.map(_mapWeightGoal).toList());

  Stream<List<BodyConditionEntry>> watchBodyConditionEntries() =>
      (db.select(db.bodyConditionEntries)
            ..orderBy([
              (t) => OrderingTerm.desc(t.recordedAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map(_mapBodyConditionEntry).toList());

  /// Creates a weight goal, deactivating any previous active goal for the
  /// pet in the same transaction.
  Future<int> createWeightGoal(WeightGoalRecord goal) {
    return db.transaction(() async {
      await (db.update(db.weightGoals)
            ..where((t) => t.petId.equals(goal.petId) & t.isActive.equals(true)))
          .write(const WeightGoalsCompanion(isActive: Value(false)));
      return db.into(db.weightGoals).insert(
            WeightGoalsCompanion.insert(
              petId: goal.petId,
              targetWeightKg: goal.targetWeightKg,
              targetDate: Value(goal.targetDate),
              startWeightKg: goal.startWeightKg,
              createdAt: now,
              isActive: Value(goal.isActive),
            ),
          );
    });
  }

  Future<void> deleteWeightGoal(int id) async {
    await (db.delete(db.weightGoals)..where((t) => t.id.equals(id))).go();
  }

  Future<int> addBodyConditionEntry(BodyConditionEntry entry) {
    return db.into(db.bodyConditionEntries).insert(
          BodyConditionEntriesCompanion.insert(
            petId: entry.petId,
            recordedAt: entry.recordedAt,
            score: entry.score.score,
            notes: Value(_blank(entry.notes)),
          ),
        );
  }

  Future<void> deleteBodyConditionEntry(int id) async {
    await (db.delete(db.bodyConditionEntries)..where((t) => t.id.equals(id)))
        .go();
  }

  WeightGoalRecord _mapWeightGoal(WeightGoal row) => WeightGoalRecord(
        id: row.id,
        petId: row.petId,
        targetWeightKg: row.targetWeightKg,
        targetDate: row.targetDate,
        startWeightKg: row.startWeightKg,
        createdAt: row.createdAt,
        isActive: row.isActive,
      );

  BodyConditionEntry _mapBodyConditionEntry(db_row.BodyConditionEntry row) =>
      BodyConditionEntry(
        id: row.id,
        petId: row.petId,
        recordedAt: row.recordedAt,
        score: BodyCondition.fromScore(row.score) ?? BodyCondition.ideal,
        notes: row.notes,
      );

  // -------------------------------------------------------------------------
  // Bulk helpers
  // -------------------------------------------------------------------------

  /// Deletes every care-expansion row (used by clear-all and backup import).
  /// Must be called inside a transaction by the caller when atomicity with
  /// other tables matters.
  Future<void> clearAllCareData() async {
    await db.delete(db.medicationDoses).go();
    await db.delete(db.medicationPlans).go();
    await db.delete(db.mealLogs).go();
    await db.delete(db.feedingPlans).go();
    await db.delete(db.walkLogs).go();
    await db.delete(db.walkGoals).go();
    await db.delete(db.groomingLogs).go();
    await db.delete(db.groomingPlans).go();
    await db.delete(db.vetAppointments).go();
    await db.delete(db.costEntries).go();
    await db.delete(db.symptomEntries).go();
    await db.delete(db.trainingEntries).go();
    await db.delete(db.trainingGoals).go();
    await db.delete(db.petDocuments).go();
    await db.delete(db.savedFilters).go();
    await db.delete(db.photoEntries).go();
    await db.delete(db.weightGoals).go();
    await db.delete(db.bodyConditionEntries).go();
  }

  // -------------------------------------------------------------------------
  // Backup snapshot / restore (schema v2)
  // -------------------------------------------------------------------------

  /// Reads every care-expansion table into a backup snapshot.
  Future<CareBackupData> snapshot() async {
    return CareBackupData(

      medicationPlans: await watchMedicationPlans().first,
      medicationDoses: await watchMedicationDoses().first,
      feedingPlans: await watchFeedingPlans().first,
      mealLogs: await watchMealLogs().first,
      walkGoals: await watchWalkGoals().first,
      walkLogs: await watchWalkLogs().first,
      groomingPlans: await watchGroomingPlans().first,
      groomingLogs: await watchGroomingLogs().first,
      vetAppointments: await watchVetAppointments().first,
      costEntries: await watchCostEntries().first,
      symptomEntries: await watchSymptomEntries().first,
      trainingGoals: await watchTrainingGoals().first,
      trainingEntries: await watchTrainingEntries().first,
      petDocuments: await watchPetDocuments().first,
      savedFilters: await watchSavedFilters().first,
      photoEntries: await watchPhotoEntries().first,
      weightGoals: await watchWeightGoals().first,
      bodyConditionEntries: await watchBodyConditionEntries().first,
    );
  }

  /// Inserts a backup snapshot preserving row ids. Caller clears existing
  /// care data first and wraps this in a transaction.
  Future<void> restore(CareBackupData data) async {

    for (final r in data.medicationPlans) {
      await db.into(db.medicationPlans).insert(
        MedicationPlansCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          name: r.name,
          doseMgPerKg: r.doseMgPerKg,
          concentrationMgPerMl: Value(r.concentrationMgPerMl),
          tabletStrengthMg: Value(r.tabletStrengthMg),
          frequencyHours: r.frequencyHours,
          startDate: r.startDate,
          endDate: Value(r.endDate),
          instructions: Value(r.instructions),
          isActive: Value(r.isActive),
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
        ),
      );
    }
    for (final r in data.medicationDoses) {
      await db.into(db.medicationDoses).insert(
        MedicationDosesCompanion.insert(
          id: Value(r.id),
          planId: r.planId,
          petId: r.petId,
          givenAt: r.givenAt,
          doseMg: r.doseMg,
          volumeMl: Value(r.volumeMl),
          status: Value(r.status.storageKey),
          notes: Value(r.notes),
        ),
      );
    }
    for (final r in data.feedingPlans) {
      await db.into(db.feedingPlans).insert(
        FeedingPlansCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          mealsPerDay: Value(r.mealsPerDay),
          foodName: Value(r.foodName),
          kcalPer100g: Value(r.kcalPer100g),
          activityLevel: Value(r.activityLevel.storageKey),
          lifeStage: Value(r.lifeStage.storageKey),
          isActive: Value(r.isActive),
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
        ),
      );
    }
    for (final r in data.mealLogs) {
      await db.into(db.mealLogs).insert(
        MealLogsCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          fedAt: r.fedAt,
          foodName: r.foodName,
          grams: r.grams,
          kcalPer100g: Value(r.kcalPer100g),
          mealType: Value(r.mealType.storageKey),
          notes: Value(r.notes),
        ),
      );
    }
    for (final r in data.walkGoals) {
      await db.into(db.walkGoals).insert(
        WalkGoalsCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          weeklyDistanceKm: r.weeklyDistanceKm,
          weeklyMinutes: r.weeklyMinutes,
          dailyWalks: Value(r.dailyWalks),
          isActive: Value(r.isActive),
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
        ),
      );
    }
    for (final r in data.walkLogs) {
      await db.into(db.walkLogs).insert(
        WalkLogsCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          startedAt: r.startedAt,
          durationMinutes: r.durationMinutes,
          distanceKm: r.distanceKm,
          intensity: Value(r.intensity.storageKey),
          routeNotes: Value(r.routeNotes),
          notes: Value(r.notes),
        ),
      );
    }
    for (final r in data.groomingPlans) {
      await db.into(db.groomingPlans).insert(
        GroomingPlansCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          service: r.service.storageKey,
          intervalDays: r.intervalDays,
          coatType: Value(r.coatType.storageKey),
          lastGroomedAt: Value(r.lastGroomedAt),
          nextDueAt: r.nextDueAt,
          isActive: Value(r.isActive),
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
        ),
      );
    }
    for (final r in data.groomingLogs) {
      await db.into(db.groomingLogs).insert(
        GroomingLogsCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          groomedAt: r.groomedAt,
          service: r.service.storageKey,
          cost: Value(r.cost),
          groomerName: Value(r.groomerName),
          nextDueAt: Value(r.nextDueAt),
          notes: Value(r.notes),
        ),
      );
    }
    for (final r in data.vetAppointments) {
      await db.into(db.vetAppointments).insert(
        VetAppointmentsCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          title: r.title,
          visitType: Value(r.visitType.storageKey),
          scheduledAt: r.scheduledAt,
          clinic: Value(r.clinic),
          vetName: Value(r.vetName),
          estimatedCost: Value(r.estimatedCost),
          actualCost: Value(r.actualCost),
          status: Value(r.status.storageKey),
          notes: Value(r.notes),
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
        ),
      );
    }
    for (final r in data.costEntries) {
      await db.into(db.costEntries).insert(
        CostEntriesCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          category: r.category,
          amount: r.amount,
          spentAt: r.spentAt,
          notes: Value(r.notes),
        ),
      );
    }
    for (final r in data.symptomEntries) {
      await db.into(db.symptomEntries).insert(
        SymptomEntriesCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          observedAt: r.observedAt,
          symptom: r.symptom.storageKey,
          severity: Value(r.severity.storageKey),
          appetite: Value(r.appetite.storageKey),
          energy: Value(r.energy.storageKey),
          temperatureC: Value(r.temperatureC),
          vetContacted: Value(r.vetContacted),
          notes: Value(r.notes),
        ),
      );
    }
    for (final r in data.trainingGoals) {
      await db.into(db.trainingGoals).insert(
        TrainingGoalsCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          skill: r.skill,
          category: Value(r.category.storageKey),
          targetLevel: Value(r.targetLevel.storageKey),
          targetDate: Value(r.targetDate),
          currentLevel: Value(r.currentLevel.storageKey),
          isActive: Value(r.isActive),
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
        ),
      );
    }
    for (final r in data.trainingEntries) {
      await db.into(db.trainingEntries).insert(
        TrainingEntriesCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          trainedAt: r.trainedAt,
          skill: r.skill,
          category: Value(r.category.storageKey),
          durationMinutes: r.durationMinutes,
          successRate: Value(r.successRate),
          isMilestone: Value(r.isMilestone),
          notes: Value(r.notes),
        ),
      );
    }
    for (final r in data.petDocuments) {
      await db.into(db.petDocuments).insert(
        PetDocumentsCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          title: r.title,
          category: Value(r.category.storageKey),
          issuedAt: Value(r.issuedAt),
          expiresAt: Value(r.expiresAt),
          referenceNumber: Value(r.referenceNumber),
          issuer: Value(r.issuer),
          filePath: Value(r.filePath),
          notes: Value(r.notes),
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
        ),
      );
    }
    for (final r in data.savedFilters) {
      await db.into(db.savedFilters).insert(
        SavedFiltersCompanion.insert(
          id: Value(r.id),
          name: r.name,
          query: Value(r.query),
          species: Value(r.species?.storageKey),
          sortKey: Value(r.sortKey),
          onlyOverdue: Value(r.onlyOverdue),
          includeArchived: Value(r.includeArchived),
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
        ),
      );
    }
    for (final r in data.photoEntries) {
      await db.into(db.photoEntries).insert(
        PhotoEntriesCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          photoPath: r.photoPath,
          takenAt: r.takenAt,
          caption: Value(r.caption),
          milestone: Value(r.milestone),
        ),
      );
    }
    for (final r in data.weightGoals) {
      await db.into(db.weightGoals).insert(
        WeightGoalsCompanion.insert(
          id: Value(r.id),
          petId: r.petId,
          targetWeightKg: r.targetWeightKg,
          targetDate: Value(r.targetDate),
          startWeightKg: r.startWeightKg,
          createdAt: r.createdAt,
          isActive: Value(r.isActive),
        ),
      );
    }
    for (final r in data.bodyConditionEntries) {
      await db.into(db.bodyConditionEntries).insert(
            BodyConditionEntriesCompanion.insert(
              id: Value(r.id),
              petId: r.petId,
              recordedAt: r.recordedAt,
              score: r.score.score,
              notes: Value(r.notes),
            ),
          );
    }
  }
}
