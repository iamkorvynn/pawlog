import '../models/body_condition.dart';
import '../models/feeding.dart';
import '../models/grooming.dart';
import '../models/health_diary.dart';
import '../models/medication.dart';
import '../models/pet_document.dart';
import '../models/saved_filter.dart';
import '../models/species.dart';
import '../models/training.dart';
import '../models/vet_visit.dart';
import '../models/walk.dart';
import 'date_utils.dart';

/// Care-expansion portion of a PawLog backup (schema v2). Every list starts
/// empty; v1 backups decode with all lists empty.
class CareBackupData {
  const CareBackupData({

    this.medicationPlans = const [],
    this.medicationDoses = const [],
    this.feedingPlans = const [],
    this.mealLogs = const [],
    this.walkGoals = const [],
    this.walkLogs = const [],
    this.groomingPlans = const [],
    this.groomingLogs = const [],
    this.vetAppointments = const [],
    this.costEntries = const [],
    this.symptomEntries = const [],
    this.trainingGoals = const [],
    this.trainingEntries = const [],
    this.petDocuments = const [],
    this.savedFilters = const [],
    this.photoEntries = const [],
    this.weightGoals = const [],
    this.bodyConditionEntries = const [],
  });

  final List<MedicationPlanRecord> medicationPlans;
  final List<MedicationDoseRecord> medicationDoses;
  final List<FeedingPlanRecord> feedingPlans;
  final List<MealLogRecord> mealLogs;
  final List<WalkGoalRecord> walkGoals;
  final List<WalkLogRecord> walkLogs;
  final List<GroomingPlanRecord> groomingPlans;
  final List<GroomingLogRecord> groomingLogs;
  final List<VetAppointmentRecord> vetAppointments;
  final List<CostEntryRecord> costEntries;
  final List<SymptomEntryRecord> symptomEntries;
  final List<TrainingGoalRecord> trainingGoals;
  final List<TrainingEntryRecord> trainingEntries;
  final List<PetDocumentRecord> petDocuments;
  final List<SavedFilterRecord> savedFilters;
  final List<PhotoEntryRecord> photoEntries;
  final List<WeightGoalRecord> weightGoals;
  final List<BodyConditionEntry> bodyConditionEntries;

  int get totalRows =>

      medicationPlans.length +
      medicationDoses.length +
      feedingPlans.length +
      mealLogs.length +
      walkGoals.length +
      walkLogs.length +
      groomingPlans.length +
      groomingLogs.length +
      vetAppointments.length +
      costEntries.length +
      symptomEntries.length +
      trainingGoals.length +
      trainingEntries.length +
      petDocuments.length +
      savedFilters.length +
      photoEntries.length +
      weightGoals.length +
      bodyConditionEntries.length;
}

/// Encoder/validator for the care-expansion backup tables. Decoding is
/// strict about types, enum keys, dates, duplicate ids, and pet foreign
/// keys; errors are appended to the caller's list.
abstract final class CareBackupCodec {
  static Map<String, Object?> encode(CareBackupData data) {
    return {

      'medicationPlans': data.medicationPlans.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'name': r.name,
        'doseMgPerKg': r.doseMgPerKg,
        'concentrationMgPerMl': r.concentrationMgPerMl,
        'tabletStrengthMg': r.tabletStrengthMg,
        'frequencyHours': r.frequencyHours,
        'startDate': r.startDate.toIso8601String(),
        'endDate': r.endDate?.toIso8601String(),
        'instructions': r.instructions,
        'isActive': r.isActive,
        'createdAt': r.createdAt.toIso8601String(),
        'updatedAt': r.updatedAt.toIso8601String(),
      }).toList(),
      'medicationDoses': data.medicationDoses.map((r) => {
        'id': r.id,
        'planId': r.planId,
        'petId': r.petId,
        'givenAt': r.givenAt.toIso8601String(),
        'doseMg': r.doseMg,
        'volumeMl': r.volumeMl,
        'status': r.status.storageKey,
        'notes': r.notes,
      }).toList(),
      'feedingPlans': data.feedingPlans.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'mealsPerDay': r.mealsPerDay,
        'foodName': r.foodName,
        'kcalPer100g': r.kcalPer100g,
        'activityLevel': r.activityLevel.storageKey,
        'lifeStage': r.lifeStage.storageKey,
        'isActive': r.isActive,
        'createdAt': r.createdAt.toIso8601String(),
        'updatedAt': r.updatedAt.toIso8601String(),
      }).toList(),
      'mealLogs': data.mealLogs.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'fedAt': r.fedAt.toIso8601String(),
        'foodName': r.foodName,
        'grams': r.grams,
        'kcalPer100g': r.kcalPer100g,
        'mealType': r.mealType.storageKey,
        'notes': r.notes,
      }).toList(),
      'walkGoals': data.walkGoals.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'weeklyDistanceKm': r.weeklyDistanceKm,
        'weeklyMinutes': r.weeklyMinutes,
        'dailyWalks': r.dailyWalks,
        'isActive': r.isActive,
        'createdAt': r.createdAt.toIso8601String(),
        'updatedAt': r.updatedAt.toIso8601String(),
      }).toList(),
      'walkLogs': data.walkLogs.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'startedAt': r.startedAt.toIso8601String(),
        'durationMinutes': r.durationMinutes,
        'distanceKm': r.distanceKm,
        'intensity': r.intensity.storageKey,
        'routeNotes': r.routeNotes,
        'notes': r.notes,
      }).toList(),
      'groomingPlans': data.groomingPlans.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'service': r.service.storageKey,
        'intervalDays': r.intervalDays,
        'coatType': r.coatType.storageKey,
        'lastGroomedAt': r.lastGroomedAt?.toIso8601String(),
        'nextDueAt': r.nextDueAt.toIso8601String(),
        'isActive': r.isActive,
        'createdAt': r.createdAt.toIso8601String(),
        'updatedAt': r.updatedAt.toIso8601String(),
      }).toList(),
      'groomingLogs': data.groomingLogs.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'groomedAt': r.groomedAt.toIso8601String(),
        'service': r.service.storageKey,
        'cost': r.cost,
        'groomerName': r.groomerName,
        'nextDueAt': r.nextDueAt?.toIso8601String(),
        'notes': r.notes,
      }).toList(),
      'vetAppointments': data.vetAppointments.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'title': r.title,
        'visitType': r.visitType.storageKey,
        'scheduledAt': r.scheduledAt.toIso8601String(),
        'clinic': r.clinic,
        'vetName': r.vetName,
        'estimatedCost': r.estimatedCost,
        'actualCost': r.actualCost,
        'status': r.status.storageKey,
        'notes': r.notes,
        'createdAt': r.createdAt.toIso8601String(),
        'updatedAt': r.updatedAt.toIso8601String(),
      }).toList(),
      'costEntries': data.costEntries.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'category': r.category,
        'amount': r.amount,
        'spentAt': r.spentAt.toIso8601String(),
        'notes': r.notes,
      }).toList(),
      'symptomEntries': data.symptomEntries.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'observedAt': r.observedAt.toIso8601String(),
        'symptom': r.symptom.storageKey,
        'severity': r.severity.storageKey,
        'appetite': r.appetite.storageKey,
        'energy': r.energy.storageKey,
        'temperatureC': r.temperatureC,
        'vetContacted': r.vetContacted,
        'notes': r.notes,
      }).toList(),
      'trainingGoals': data.trainingGoals.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'skill': r.skill,
        'category': r.category.storageKey,
        'targetLevel': r.targetLevel.storageKey,
        'targetDate': r.targetDate?.toIso8601String(),
        'currentLevel': r.currentLevel.storageKey,
        'isActive': r.isActive,
        'createdAt': r.createdAt.toIso8601String(),
        'updatedAt': r.updatedAt.toIso8601String(),
      }).toList(),
      'trainingEntries': data.trainingEntries.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'trainedAt': r.trainedAt.toIso8601String(),
        'skill': r.skill,
        'category': r.category.storageKey,
        'durationMinutes': r.durationMinutes,
        'successRate': r.successRate,
        'isMilestone': r.isMilestone,
        'notes': r.notes,
      }).toList(),
      'petDocuments': data.petDocuments.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'title': r.title,
        'category': r.category.storageKey,
        'issuedAt': r.issuedAt?.toIso8601String(),
        'expiresAt': r.expiresAt?.toIso8601String(),
        'referenceNumber': r.referenceNumber,
        'issuer': r.issuer,
        'filePath': r.filePath,
        'notes': r.notes,
        'createdAt': r.createdAt.toIso8601String(),
        'updatedAt': r.updatedAt.toIso8601String(),
      }).toList(),
      'savedFilters': data.savedFilters.map((r) => {
        'id': r.id,
        'name': r.name,
        'query': r.query,
        'species': r.species?.storageKey,
        'sortKey': r.sortKey,
        'onlyOverdue': r.onlyOverdue,
        'includeArchived': r.includeArchived,
        'createdAt': r.createdAt.toIso8601String(),
        'updatedAt': r.updatedAt.toIso8601String(),
      }).toList(),
      'photoEntries': data.photoEntries.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'photoPath': r.photoPath,
        'takenAt': r.takenAt.toIso8601String(),
        'caption': r.caption,
        'milestone': r.milestone,
      }).toList(),
      'weightGoals': data.weightGoals.map((r) => {
        'id': r.id,
        'petId': r.petId,
        'targetWeightKg': r.targetWeightKg,
        'targetDate': r.targetDate?.toIso8601String(),
        'startWeightKg': r.startWeightKg,
        'createdAt': r.createdAt.toIso8601String(),
        'isActive': r.isActive,
      }).toList(),
      'bodyConditionEntries': data.bodyConditionEntries
          .map((r) => {
                'id': r.id,
                'petId': r.petId,
                'recordedAt': r.recordedAt.toIso8601String(),
                'score': r.score.score,
                'notes': r.notes,
              })
          .toList(),
    };
  }


  static CareBackupData decode(
    Map<String, dynamic> root, {
    required Set<int> petIds,
    required List<String> errors,
  }) {
    final data = CareBackupData(

      medicationPlans: _rows(root, 'medicationPlans', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final name = _s(item, 'name', ctx, errors);
        final doseMgPerKg = _d(item, 'doseMgPerKg', ctx, errors);
        final frequencyHours = _i(item, 'frequencyHours', ctx, errors);
        final startDate = _t(item, 'startDate', ctx, errors);
        final isActive = _b(item, 'isActive', ctx, errors);
        final createdAt = _t(item, 'createdAt', ctx, errors);
        final updatedAt = _t(item, 'updatedAt', ctx, errors);
        if (id == null || petId == null || name == null || doseMgPerKg == null || frequencyHours == null || startDate == null || isActive == null || createdAt == null || updatedAt == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return MedicationPlanRecord(id: id, petId: petId, name: name, doseMgPerKg: doseMgPerKg, concentrationMgPerMl: _od(item, 'concentrationMgPerMl', ctx, errors), tabletStrengthMg: _od(item, 'tabletStrengthMg', ctx, errors), frequencyHours: frequencyHours, startDate: startDate, endDate: _ot(item, 'endDate', ctx, errors), instructions: _os(item, 'instructions', ctx, errors), isActive: isActive, createdAt: createdAt, updatedAt: updatedAt);
      }),
      medicationDoses: _rows(root, 'medicationDoses', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final planId = _i(item, 'planId', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final givenAt = _t(item, 'givenAt', ctx, errors);
        final doseMg = _d(item, 'doseMg', ctx, errors);
        final status = DoseStatus.tryParseStrict(item['status']);
        if (id == null || planId == null || petId == null || givenAt == null || doseMg == null || status == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return MedicationDoseRecord(id: id, planId: planId, petId: petId, givenAt: givenAt, doseMg: doseMg, volumeMl: _od(item, 'volumeMl', ctx, errors), status: status, notes: _os(item, 'notes', ctx, errors));
      }),
      feedingPlans: _rows(root, 'feedingPlans', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final mealsPerDay = _i(item, 'mealsPerDay', ctx, errors);
        final activityLevel = ActivityLevel.tryParseStrict(item['activityLevel']);
        final lifeStage = LifeStage.tryParseStrict(item['lifeStage']);
        final isActive = _b(item, 'isActive', ctx, errors);
        final createdAt = _t(item, 'createdAt', ctx, errors);
        final updatedAt = _t(item, 'updatedAt', ctx, errors);
        if (id == null || petId == null || mealsPerDay == null || activityLevel == null || lifeStage == null || isActive == null || createdAt == null || updatedAt == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return FeedingPlanRecord(id: id, petId: petId, mealsPerDay: mealsPerDay, foodName: _os(item, 'foodName', ctx, errors), kcalPer100g: _od(item, 'kcalPer100g', ctx, errors), activityLevel: activityLevel, lifeStage: lifeStage, isActive: isActive, createdAt: createdAt, updatedAt: updatedAt);
      }),
      mealLogs: _rows(root, 'mealLogs', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final fedAt = _t(item, 'fedAt', ctx, errors);
        final foodName = _s(item, 'foodName', ctx, errors);
        final grams = _d(item, 'grams', ctx, errors);
        final mealType = MealType.tryParseStrict(item['mealType']);
        if (id == null || petId == null || fedAt == null || foodName == null || grams == null || mealType == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return MealLogRecord(id: id, petId: petId, fedAt: fedAt, foodName: foodName, grams: grams, kcalPer100g: _od(item, 'kcalPer100g', ctx, errors), mealType: mealType, notes: _os(item, 'notes', ctx, errors));
      }),
      walkGoals: _rows(root, 'walkGoals', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final weeklyDistanceKm = _d(item, 'weeklyDistanceKm', ctx, errors);
        final weeklyMinutes = _i(item, 'weeklyMinutes', ctx, errors);
        final dailyWalks = _i(item, 'dailyWalks', ctx, errors);
        final isActive = _b(item, 'isActive', ctx, errors);
        final createdAt = _t(item, 'createdAt', ctx, errors);
        final updatedAt = _t(item, 'updatedAt', ctx, errors);
        if (id == null || petId == null || weeklyDistanceKm == null || weeklyMinutes == null || dailyWalks == null || isActive == null || createdAt == null || updatedAt == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return WalkGoalRecord(id: id, petId: petId, weeklyDistanceKm: weeklyDistanceKm, weeklyMinutes: weeklyMinutes, dailyWalks: dailyWalks, isActive: isActive, createdAt: createdAt, updatedAt: updatedAt);
      }),
      walkLogs: _rows(root, 'walkLogs', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final startedAt = _t(item, 'startedAt', ctx, errors);
        final durationMinutes = _i(item, 'durationMinutes', ctx, errors);
        final distanceKm = _d(item, 'distanceKm', ctx, errors);
        final intensity = WalkIntensity.tryParseStrict(item['intensity']);
        if (id == null || petId == null || startedAt == null || durationMinutes == null || distanceKm == null || intensity == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return WalkLogRecord(id: id, petId: petId, startedAt: startedAt, durationMinutes: durationMinutes, distanceKm: distanceKm, intensity: intensity, routeNotes: _os(item, 'routeNotes', ctx, errors), notes: _os(item, 'notes', ctx, errors));
      }),
      groomingPlans: _rows(root, 'groomingPlans', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final service = GroomingService.tryParseStrict(item['service']);
        final intervalDays = _i(item, 'intervalDays', ctx, errors);
        final coatType = CoatType.tryParseStrict(item['coatType']);
        final nextDueAt = _t(item, 'nextDueAt', ctx, errors);
        final isActive = _b(item, 'isActive', ctx, errors);
        final createdAt = _t(item, 'createdAt', ctx, errors);
        final updatedAt = _t(item, 'updatedAt', ctx, errors);
        if (id == null || petId == null || service == null || intervalDays == null || coatType == null || nextDueAt == null || isActive == null || createdAt == null || updatedAt == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return GroomingPlanRecord(id: id, petId: petId, service: service, intervalDays: intervalDays, coatType: coatType, lastGroomedAt: _ot(item, 'lastGroomedAt', ctx, errors), nextDueAt: nextDueAt, isActive: isActive, createdAt: createdAt, updatedAt: updatedAt);
      }),
      groomingLogs: _rows(root, 'groomingLogs', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final groomedAt = _t(item, 'groomedAt', ctx, errors);
        final service = GroomingService.tryParseStrict(item['service']);
        if (id == null || petId == null || groomedAt == null || service == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return GroomingLogRecord(id: id, petId: petId, groomedAt: groomedAt, service: service, cost: _od(item, 'cost', ctx, errors), groomerName: _os(item, 'groomerName', ctx, errors), nextDueAt: _ot(item, 'nextDueAt', ctx, errors), notes: _os(item, 'notes', ctx, errors));
      }),
      vetAppointments: _rows(root, 'vetAppointments', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final title = _s(item, 'title', ctx, errors);
        final visitType = VetVisitType.tryParseStrict(item['visitType']);
        final scheduledAt = _t(item, 'scheduledAt', ctx, errors);
        final status = AppointmentStatus.tryParseStrict(item['status']);
        final createdAt = _t(item, 'createdAt', ctx, errors);
        final updatedAt = _t(item, 'updatedAt', ctx, errors);
        if (id == null || petId == null || title == null || visitType == null || scheduledAt == null || status == null || createdAt == null || updatedAt == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return VetAppointmentRecord(id: id, petId: petId, title: title, visitType: visitType, scheduledAt: scheduledAt, clinic: _os(item, 'clinic', ctx, errors), vetName: _os(item, 'vetName', ctx, errors), estimatedCost: _od(item, 'estimatedCost', ctx, errors), actualCost: _od(item, 'actualCost', ctx, errors), status: status, notes: _os(item, 'notes', ctx, errors), createdAt: createdAt, updatedAt: updatedAt);
      }),
      costEntries: _rows(root, 'costEntries', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final category = _s(item, 'category', ctx, errors);
        final amount = _d(item, 'amount', ctx, errors);
        final spentAt = _t(item, 'spentAt', ctx, errors);
        if (id == null || petId == null || category == null || amount == null || spentAt == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return CostEntryRecord(id: id, petId: petId, category: category, amount: amount, spentAt: spentAt, notes: _os(item, 'notes', ctx, errors));
      }),
      symptomEntries: _rows(root, 'symptomEntries', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final observedAt = _t(item, 'observedAt', ctx, errors);
        final symptom = SymptomType.tryParseStrict(item['symptom']);
        final severity = Severity.tryParseStrict(item['severity']);
        final appetite = AppetiteLevel.tryParseStrict(item['appetite']);
        final energy = EnergyLevel.tryParseStrict(item['energy']);
        final vetContacted = _b(item, 'vetContacted', ctx, errors);
        if (id == null || petId == null || observedAt == null || symptom == null || severity == null || appetite == null || energy == null || vetContacted == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return SymptomEntryRecord(id: id, petId: petId, observedAt: observedAt, symptom: symptom, severity: severity, appetite: appetite, energy: energy, temperatureC: _od(item, 'temperatureC', ctx, errors), vetContacted: vetContacted, notes: _os(item, 'notes', ctx, errors));
      }),
      trainingGoals: _rows(root, 'trainingGoals', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final skill = _s(item, 'skill', ctx, errors);
        final category = TrainingCategory.tryParseStrict(item['category']);
        final targetLevel = SkillLevel.tryParseStrict(item['targetLevel']);
        final currentLevel = SkillLevel.tryParseStrict(item['currentLevel']);
        final isActive = _b(item, 'isActive', ctx, errors);
        final createdAt = _t(item, 'createdAt', ctx, errors);
        final updatedAt = _t(item, 'updatedAt', ctx, errors);
        if (id == null || petId == null || skill == null || category == null || targetLevel == null || currentLevel == null || isActive == null || createdAt == null || updatedAt == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return TrainingGoalRecord(id: id, petId: petId, skill: skill, category: category, targetLevel: targetLevel, targetDate: _ot(item, 'targetDate', ctx, errors), currentLevel: currentLevel, isActive: isActive, createdAt: createdAt, updatedAt: updatedAt);
      }),
      trainingEntries: _rows(root, 'trainingEntries', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final trainedAt = _t(item, 'trainedAt', ctx, errors);
        final skill = _s(item, 'skill', ctx, errors);
        final category = TrainingCategory.tryParseStrict(item['category']);
        final durationMinutes = _i(item, 'durationMinutes', ctx, errors);
        final successRate = _d(item, 'successRate', ctx, errors);
        final isMilestone = _b(item, 'isMilestone', ctx, errors);
        if (id == null || petId == null || trainedAt == null || skill == null || category == null || durationMinutes == null || successRate == null || isMilestone == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return TrainingEntryRecord(id: id, petId: petId, trainedAt: trainedAt, skill: skill, category: category, durationMinutes: durationMinutes, successRate: successRate, isMilestone: isMilestone, notes: _os(item, 'notes', ctx, errors));
      }),
      petDocuments: _rows(root, 'petDocuments', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final title = _s(item, 'title', ctx, errors);
        final category = DocumentCategory.tryParseStrict(item['category']);
        final createdAt = _t(item, 'createdAt', ctx, errors);
        final updatedAt = _t(item, 'updatedAt', ctx, errors);
        if (id == null || petId == null || title == null || category == null || createdAt == null || updatedAt == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return PetDocumentRecord(id: id, petId: petId, title: title, category: category, issuedAt: _ot(item, 'issuedAt', ctx, errors), expiresAt: _ot(item, 'expiresAt', ctx, errors), referenceNumber: _os(item, 'referenceNumber', ctx, errors), issuer: _os(item, 'issuer', ctx, errors), filePath: _os(item, 'filePath', ctx, errors), notes: _os(item, 'notes', ctx, errors), createdAt: createdAt, updatedAt: updatedAt);
      }),
      savedFilters: _rows(root, 'savedFilters', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final name = _s(item, 'name', ctx, errors);
        final query = _s(item, 'query', ctx, errors);
        final sortKey = _s(item, 'sortKey', ctx, errors);
        final onlyOverdue = _b(item, 'onlyOverdue', ctx, errors);
        final includeArchived = _b(item, 'includeArchived', ctx, errors);
        final createdAt = _t(item, 'createdAt', ctx, errors);
        final updatedAt = _t(item, 'updatedAt', ctx, errors);
        if (id == null || name == null || query == null || sortKey == null || onlyOverdue == null || includeArchived == null || createdAt == null || updatedAt == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return SavedFilterRecord(id: id, name: name, query: query, species: (item['species'] == null ? null : PetSpecies.tryParseStrict(item['species'])), sortKey: sortKey, onlyOverdue: onlyOverdue, includeArchived: includeArchived, createdAt: createdAt, updatedAt: updatedAt);
      }),
      photoEntries: _rows(root, 'photoEntries', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final photoPath = _s(item, 'photoPath', ctx, errors);
        final takenAt = _t(item, 'takenAt', ctx, errors);
        if (id == null || petId == null || photoPath == null || takenAt == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return PhotoEntryRecord(id: id, petId: petId, photoPath: photoPath, takenAt: takenAt, caption: _os(item, 'caption', ctx, errors), milestone: _os(item, 'milestone', ctx, errors));
      }),
      weightGoals: _rows(root, 'weightGoals', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final targetWeightKg = _d(item, 'targetWeightKg', ctx, errors);
        final startWeightKg = _d(item, 'startWeightKg', ctx, errors);
        final createdAt = _t(item, 'createdAt', ctx, errors);
        final isActive = _b(item, 'isActive', ctx, errors);
        if (id == null || petId == null || targetWeightKg == null || startWeightKg == null || createdAt == null || isActive == null) {
          errors.add('$ctx has missing or invalid required fields.');
          return null;
        }
        return WeightGoalRecord(id: id, petId: petId, targetWeightKg: targetWeightKg, targetDate: _ot(item, 'targetDate', ctx, errors), startWeightKg: startWeightKg, createdAt: createdAt, isActive: isActive);
      }),
      bodyConditionEntries:
          _rows(root, 'bodyConditionEntries', petIds, errors, (item, ctx) {
        final id = _i(item, 'id', ctx, errors);
        final petId = _i(item, 'petId', ctx, errors);
        final recordedAt = _t(item, 'recordedAt', ctx, errors);
        final score = BodyCondition.fromScore(_i(item, 'score', ctx, errors));
        if (score == null) {
          errors.add('$ctx.score is invalid.');
        }
        if (id == null || petId == null || recordedAt == null || score == null) {
          return null;
        }
        return BodyConditionEntry(
          id: id,
          petId: petId,
          recordedAt: recordedAt,
          score: score,
          notes: _os(item, 'notes', ctx, errors),
        );
      }),
    );
    final planIds = data.medicationPlans.map((plan) => plan.id).toSet();
    for (var i = 0; i < data.medicationDoses.length; i++) {
      final dose = data.medicationDoses[i];
      if (!planIds.contains(dose.planId)) {
        errors.add(
          'medicationDoses[$i].planId (${dose.planId}) does not match any '
          'medication plan.',
        );
      }
    }
    return data;
  }

  static List<T> _rows<T>(
    Map<String, dynamic> root,
    String key,
    Set<int> petIds,
    List<String> errors,
    T? Function(Map<String, dynamic> item, String ctx) build,
  ) {
    final raw = root[key];
    if (raw == null) return const [];
    if (raw is! List) {
      errors.add('"$key" must be an array.');
      return const [];
    }
    final result = <T>[];
    final ids = <int>{};
    for (var i = 0; i < raw.length; i++) {
      final item = raw[i];
      final ctx = '$key[$i]';
      if (item is! Map<String, dynamic>) {
        errors.add('$ctx must be an object.');
        continue;
      }
      final id = item['id'];
      if (id is int && !ids.add(id)) {
        errors.add('$ctx.id ($id) is duplicated.');
      }
      final petId = item['petId'];
      if (petId is int && !petIds.contains(petId)) {
        errors.add('$ctx.petId ($petId) does not match any pet.');
      }
      final built = build(item, ctx);
      if (built != null) result.add(built);
    }
    return result;
  }

  static int? _i(
      Map<String, dynamic> item, String field, String ctx, List<String> e) {
    final v = item[field];
    if (v is int) return v;
    e.add('$ctx.$field must be an integer.');
    return null;
  }

  static double? _d(
      Map<String, dynamic> item, String field, String ctx, List<String> e) {
    final v = item[field];
    if (v is num && v.isFinite) return v.toDouble();
    e.add('$ctx.$field must be a number.');
    return null;
  }

  static String? _s(
      Map<String, dynamic> item, String field, String ctx, List<String> e) {
    final v = item[field];
    if (v is String && v.trim().isNotEmpty) return v;
    e.add('$ctx.$field must be a non-empty string.');
    return null;
  }

  static bool? _b(
      Map<String, dynamic> item, String field, String ctx, List<String> e) {
    final v = item[field];
    if (v is bool) return v;
    e.add('$ctx.$field must be a boolean.');
    return null;
  }

  static DateTime? _t(
      Map<String, dynamic> item, String field, String ctx, List<String> e) {
    final v = PawDateUtils.tryParseIso(item[field]);
    if (v != null) return v;
    e.add('$ctx.$field must be an ISO-8601 date.');
    return null;
  }

  static double? _od(
      Map<String, dynamic> item, String field, String ctx, List<String> e) {

    if (item[field] == null) return null;


    return _d(item, field, ctx, e);
  }

  static String? _os(
      Map<String, dynamic> item, String field, String ctx, List<String> e) {
    final v = item[field];

    if (item[field] == null) return null;


    if (v is String) return v;
    e.add('$ctx.$field must be a string.');
    return null;
  }

  static DateTime? _ot(
      Map<String, dynamic> item, String field, String ctx, List<String> e) {

    if (item[field] == null) return null;


    return _t(item, field, ctx, e);
  }
}

