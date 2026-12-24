import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/data/care_repository.dart';
import 'package:pawlog/data/pawlog_database.dart' hide BodyConditionEntry;
import 'package:pawlog/data/pawlog_repository.dart';
import 'package:pawlog/domain/models/body_condition.dart';
import 'package:pawlog/domain/models/feeding.dart';
import 'package:pawlog/domain/models/grooming.dart';
import 'package:pawlog/domain/models/health_diary.dart';
import 'package:pawlog/domain/models/medication.dart';
import 'package:pawlog/domain/models/pet_document.dart';
import 'package:pawlog/domain/models/saved_filter.dart';
import 'package:pawlog/domain/models/species.dart';
import 'package:pawlog/domain/models/training.dart';
import 'package:pawlog/domain/models/vet_visit.dart';
import 'package:pawlog/domain/models/walk.dart';

void main() {
  late PawLogDatabase db;
  late PawLogRepository repository;
  late CareRepository care;
  late int petId;
  final now = DateTime(2026, 12, 26, 10);

  setUp(() async {
    db = PawLogDatabase.inMemory();
    repository = PawLogRepository(db, clock: () => now);
    care = CareRepository(db, clock: () => now);
    petId = await repository.createPet(
      const PetDraft(name: 'Milo', species: PetSpecies.dog, weightKg: 10),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('care tables start empty', () async {
    final snapshot = await care.snapshot();
    expect(snapshot.totalRows, 0);
  });

  test('medication plan and dose round-trip', () async {
    final planId = await care.createMedicationPlan(
      MedicationPlanRecord(
        id: 0,
        petId: petId,
        name: 'Apoquel',
        doseMgPerKg: 0.5,
        tabletStrengthMg: 5,
        frequencyHours: 24,
        startDate: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await care.logMedicationDose(
      MedicationDoseRecord(
        id: 0,
        planId: planId,
        petId: petId,
        givenAt: now,
        doseMg: 5,
      ),
    );
    final plans = await care.watchMedicationPlans().first;
    final doses = await care.watchMedicationDoses().first;
    expect(plans.single.name, 'Apoquel');
    expect(doses.single.status, DoseStatus.given);
    await care.deleteMedicationPlan(planId);
    expect(await care.watchMedicationDoses().first, isEmpty);
  });

  test('feeding plan and meal log round-trip', () async {
    await care.createFeedingPlan(
      FeedingPlanRecord(
        id: 0,
        petId: petId,
        mealsPerDay: 2,
        foodName: 'Kibble',
        kcalPer100g: 350,
        activityLevel: ActivityLevel.moderate,
        lifeStage: LifeStage.adult,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await care.logMeal(
      MealLogRecord(
        id: 0,
        petId: petId,
        fedAt: now,
        foodName: 'Kibble',
        grams: 120,
        kcalPer100g: 350,
        mealType: MealType.breakfast,
      ),
    );
    final meals = await care.watchMealLogs().first;
    expect(meals.single.kcal, closeTo(420, 0.001));
    expect((await care.watchFeedingPlans().first).single.mealsPerDay, 2);
  });

  test('walk goal and log round-trip', () async {
    await care.createWalkGoal(
      WalkGoalRecord(
        id: 0,
        petId: petId,
        weeklyDistanceKm: 20,
        weeklyMinutes: 300,
        dailyWalks: 2,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await care.logWalk(
      WalkLogRecord(
        id: 0,
        petId: petId,
        startedAt: now,
        durationMinutes: 30,
        distanceKm: 2.5,
        intensity: WalkIntensity.brisk,
      ),
    );
    final walks = await care.watchWalkLogs().first;
    expect(walks.single.paceMinPerKm, closeTo(12, 0.001));
    expect((await care.watchWalkGoals().first).single.dailyWalks, 2);
  });

  test('grooming log advances its plan', () async {
    final planId = await care.createGroomingPlan(
      GroomingPlanRecord(
        id: 0,
        petId: petId,
        service: GroomingService.bath,
        intervalDays: 30,
        coatType: CoatType.medium,
        nextDueAt: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final nextDue = now.add(const Duration(days: 30));
    await care.logGrooming(
      GroomingLogRecord(
        id: 0,
        petId: petId,
        groomedAt: now,
        service: GroomingService.bath,
        cost: 500,
        nextDueAt: nextDue,
      ),
      planId: planId,
    );
    final plan = (await care.watchGroomingPlans().first).single;
    expect(plan.nextDueAt, nextDue);
    expect(plan.lastGroomedAt, now);
  });

  test('vet appointment, cost, symptom, training, document round-trip',
      () async {
    await care.createVetAppointment(
      VetAppointmentRecord(
        id: 0,
        petId: petId,
        title: 'Annual checkup',
        visitType: VetVisitType.checkup,
        scheduledAt: now.add(const Duration(days: 7)),
        estimatedCost: 1500,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await care.addCostEntry(
      CostEntryRecord(
        id: 0,
        petId: petId,
        category: 'Food',
        amount: 999,
        spentAt: now,
      ),
    );
    await care.addSymptomEntry(
      SymptomEntryRecord(
        id: 0,
        petId: petId,
        observedAt: now,
        symptom: SymptomType.coughing,
        severity: Severity.moderate,
      ),
    );
    await care.logTraining(
      TrainingEntryRecord(
        id: 0,
        petId: petId,
        trainedAt: now,
        skill: 'Sit',
        category: TrainingCategory.obedience,
        durationMinutes: 10,
        successRate: 0.9,
        isMilestone: true,
      ),
    );
    await care.createPetDocument(
      PetDocumentRecord(
        id: 0,
        petId: petId,
        title: 'Rabies certificate',
        category: DocumentCategory.vaccinationCertificate,
        expiresAt: now.add(const Duration(days: 365)),
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect((await care.watchVetAppointments().first).single.title,
        'Annual checkup');
    expect((await care.watchCostEntries().first).single.amount, 999);
    expect((await care.watchSymptomEntries().first).single.severity,
        Severity.moderate);
    expect((await care.watchTrainingEntries().first).single.isMilestone,
        isTrue);
    expect((await care.watchPetDocuments().first).single.category,
        DocumentCategory.vaccinationCertificate);
  });

  test('saved filter, photo, weight goal, and BCS round-trip', () async {
    await care.createSavedFilter(
      SavedFilterRecord(
        id: 0,
        name: 'Overdue dogs',
        species: PetSpecies.dog,
        onlyOverdue: true,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await care.addPhotoEntry(
      PhotoEntryRecord(
        id: 0,
        petId: petId,
        photoPath: '/tmp/milo.jpg',
        takenAt: now,
        caption: 'First snow',
      ),
    );
    await care.createWeightGoal(
      WeightGoalRecord(
        id: 0,
        petId: petId,
        targetWeightKg: 9,
        startWeightKg: 10,
        createdAt: now,
      ),
    );
    await care.createWeightGoal(
      WeightGoalRecord(
        id: 0,
        petId: petId,
        targetWeightKg: 8.5,
        startWeightKg: 10,
        createdAt: now,
      ),
    );
    await care.addBodyConditionEntry(
      BodyConditionEntry(
        id: 0,
        petId: petId,
        recordedAt: now,
        score: BodyCondition.overweight,
      ),
    );
    expect((await care.watchSavedFilters().first).single.onlyOverdue, isTrue);
    expect((await care.watchPhotoEntries().first).single.caption, 'First snow');
    final goals = await care.watchWeightGoals().first;
    expect(goals.where((goal) => goal.isActive).length, 1);
    expect(goals.firstWhere((goal) => goal.isActive).targetWeightKg, 8.5);
    expect((await care.watchBodyConditionEntries().first).single.score,
        BodyCondition.overweight);
  });

  test('snapshot, clear, and restore preserve care data', () async {
    await care.logMeal(
      MealLogRecord(
        id: 0,
        petId: petId,
        fedAt: now,
        foodName: 'Kibble',
        grams: 100,
        mealType: MealType.dinner,
      ),
    );
    await care.addCostEntry(
      CostEntryRecord(
        id: 0,
        petId: petId,
        category: 'Toys',
        amount: 250,
        spentAt: now,
      ),
    );
    final snapshot = await care.snapshot();
    expect(snapshot.totalRows, 2);
    await care.clearAllCareData();
    expect((await care.snapshot()).totalRows, 0);
    await care.restore(snapshot);
    final restored = await care.snapshot();
    expect(restored.totalRows, 2);
    expect(restored.mealLogs.single.foodName, 'Kibble');
    expect(restored.costEntries.single.amount, 250);
  });

  test('deleting a pet cascades to care tables', () async {
    await care.logWalk(
      WalkLogRecord(
        id: 0,
        petId: petId,
        startedAt: now,
        durationMinutes: 20,
        distanceKm: 1,
        intensity: WalkIntensity.gentle,
      ),
    );
    await repository.deletePet(petId);
    expect(await care.watchWalkLogs().first, isEmpty);
  });
}
