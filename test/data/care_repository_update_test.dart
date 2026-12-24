import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/data/care_repository.dart';
import 'package:pawlog/data/pawlog_database.dart' hide VetRecord;
import 'package:pawlog/data/pawlog_repository.dart';
import 'package:pawlog/domain/models/grooming.dart';
import 'package:pawlog/domain/models/health_diary.dart';
import 'package:pawlog/domain/models/medication.dart';
import 'package:pawlog/domain/models/pet_document.dart';
import 'package:pawlog/domain/models/saved_filter.dart';
import 'package:pawlog/domain/models/species.dart';
import 'package:pawlog/domain/models/training.dart';
import 'package:pawlog/domain/models/vet_visit.dart';

void main() {
  late PawLogDatabase db;
  late CareRepository care;
  late int petId;
  final now = DateTime(2026, 12, 26, 10);

  setUp(() async {
    db = PawLogDatabase.inMemory();
    final repository = PawLogRepository(db, clock: () => now);
    care = CareRepository(db, clock: () => now);
    petId = await repository.createPet(
      const PetDraft(name: 'Milo', species: PetSpecies.cat, weightKg: 4),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('medication plan update changes dose and active flag', () async {
    final id = await care.createMedicationPlan(
      MedicationPlanRecord(
        id: 0,
        petId: petId,
        name: 'Med',
        doseMgPerKg: 1,
        frequencyHours: 12,
        startDate: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final plan = (await care.watchMedicationPlans().first).single;
    await care.updateMedicationPlan(
      MedicationPlanRecord(
        id: id,
        petId: petId,
        name: 'Med',
        doseMgPerKg: 2,
        frequencyHours: 24,
        startDate: plan.startDate,
        isActive: false,
        createdAt: plan.createdAt,
        updatedAt: now,
      ),
    );
    final updated = (await care.watchMedicationPlans().first).single;
    expect(updated.doseMgPerKg, 2);
    expect(updated.frequencyHours, 24);
    expect(updated.isActive, isFalse);
  });

  test('vet appointment update completes with actual cost', () async {
    final id = await care.createVetAppointment(
      VetAppointmentRecord(
        id: 0,
        petId: petId,
        title: 'Checkup',
        visitType: VetVisitType.checkup,
        scheduledAt: now,
        estimatedCost: 1000,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final appt = (await care.watchVetAppointments().first).single;
    await care.updateVetAppointment(
      VetAppointmentRecord(
        id: id,
        petId: petId,
        title: appt.title,
        visitType: appt.visitType,
        scheduledAt: appt.scheduledAt,
        estimatedCost: appt.estimatedCost,
        actualCost: 1200,
        status: AppointmentStatus.completed,
        createdAt: appt.createdAt,
        updatedAt: now,
      ),
    );
    final updated = (await care.watchVetAppointments().first).single;
    expect(updated.status, AppointmentStatus.completed);
    expect(updated.effectiveCost, 1200);
  });

  test('symptom, document, filter, training goal, grooming updates',
      () async {
    final symptomId = await care.addSymptomEntry(
      SymptomEntryRecord(
        id: 0,
        petId: petId,
        observedAt: now,
        symptom: SymptomType.sneezing,
        severity: Severity.mild,
      ),
    );
    await care.updateSymptomEntry(
      SymptomEntryRecord(
        id: symptomId,
        petId: petId,
        observedAt: now,
        symptom: SymptomType.sneezing,
        severity: Severity.severe,
        vetContacted: true,
      ),
    );
    expect(
      (await care.watchSymptomEntries().first).single.vetContacted,
      isTrue,
    );

    final docId = await care.createPetDocument(
      PetDocumentRecord(
        id: 0,
        petId: petId,
        title: 'Passport',
        category: DocumentCategory.travelPermit,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await care.updatePetDocument(
      PetDocumentRecord(
        id: docId,
        petId: petId,
        title: 'Pet passport',
        category: DocumentCategory.travelPermit,
        referenceNumber: 'PP-9',
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect(
      (await care.watchPetDocuments().first).single.referenceNumber,
      'PP-9',
    );

    final filterId = await care.createSavedFilter(
      SavedFilterRecord(
        id: 0,
        name: 'Cats',
        species: PetSpecies.cat,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await care.updateSavedFilter(
      SavedFilterRecord(
        id: filterId,
        name: 'Overdue cats',
        species: PetSpecies.cat,
        onlyOverdue: true,
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect((await care.watchSavedFilters().first).single.onlyOverdue, isTrue);

    final goalId = await care.createTrainingGoal(
      TrainingGoalRecord(
        id: 0,
        petId: petId,
        skill: 'Come',
        category: TrainingCategory.recall,
        targetLevel: SkillLevel.reliable,
        currentLevel: SkillLevel.beginner,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await care.updateTrainingGoal(
      TrainingGoalRecord(
        id: goalId,
        petId: petId,
        skill: 'Come',
        category: TrainingCategory.recall,
        targetLevel: SkillLevel.reliable,
        currentLevel: SkillLevel.learning,
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect(
      (await care.watchTrainingGoals().first).single.currentLevel,
      SkillLevel.learning,
    );

    final planId = await care.createGroomingPlan(
      GroomingPlanRecord(
        id: 0,
        petId: petId,
        service: GroomingService.brush,
        intervalDays: 7,
        coatType: CoatType.long,
        nextDueAt: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await care.updateGroomingPlan(
      GroomingPlanRecord(
        id: planId,
        petId: petId,
        service: GroomingService.brush,
        intervalDays: 5,
        coatType: CoatType.long,
        nextDueAt: now.add(const Duration(days: 5)),
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect((await care.watchGroomingPlans().first).single.intervalDays, 5);
  });
}
