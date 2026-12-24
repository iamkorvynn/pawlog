import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'pawlog_database.g.dart';

/// User pets table. Starts completely empty — never pre-populated.
@TableIndex(name: 'idx_pets_archived', columns: {#isArchived})
@TableIndex(name: 'idx_pets_species', columns: {#species})
@TableIndex(name: 'idx_pets_name', columns: {#name})
class Pets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get species => text()();
  TextColumn get breed => text().nullable()();
  TextColumn get sex => text().withDefault(const Constant('unknown'))();
  DateTimeColumn get dateOfBirth => dateTime().nullable()();
  RealColumn get weightKg => real().nullable()();
  RealColumn get targetWeightKg => real().nullable()();
  TextColumn get microchip => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Recurring care schedules per pet (allows multiple schedules per type).
@TableIndex(name: 'idx_schedules_pet_id', columns: {#petId})
@TableIndex(name: 'idx_schedules_next_due', columns: {#nextDueAt})
@TableIndex(name: 'idx_schedules_care_type', columns: {#careType})
class CareSchedules extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  TextColumn get careType => text()();
  TextColumn get label => text().nullable()();
  IntColumn get intervalDays => integer()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get lastCompletedAt => dateTime().nullable()();
  DateTimeColumn get nextDueAt => dateTime()();
  DateTimeColumn get snoozedUntil => dateTime().nullable()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
}

/// Historical record of completed and skipped care events.
@TableIndex(name: 'idx_logs_pet_id', columns: {#petId})
@TableIndex(name: 'idx_logs_schedule_id', columns: {#scheduleId})
@TableIndex(name: 'idx_logs_performed_at', columns: {#performedAt})
@TableIndex(name: 'idx_logs_care_type', columns: {#careType})
class CareLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  IntColumn get scheduleId => integer()
      .nullable()
      .references(CareSchedules, #id, onDelete: KeyAction.setNull)();
  TextColumn get careType => text()();
  TextColumn get label => text().nullable()();
  DateTimeColumn get performedAt => dateTime()();
  TextColumn get notes => text().nullable()();
  BoolColumn get wasSkipped => boolean().withDefault(const Constant(false))();
  DateTimeColumn get previousDueAt => dateTime().nullable()();
  DateTimeColumn get previousLastCompletedAt => dateTime().nullable()();
  DateTimeColumn get previousSnoozedUntil => dateTime().nullable()();
}

/// Weight measurements per pet (canonical storage in kilograms).
@TableIndex(name: 'idx_weights_pet_id', columns: {#petId})
@TableIndex(name: 'idx_weights_recorded_at', columns: {#recordedAt})
class WeightEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get recordedAt => dateTime()();
  RealColumn get weightKg => real()();
  IntColumn get bodyConditionScore => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

/// Vet visits and vaccine records per pet.
@TableIndex(name: 'idx_vet_records_pet_id', columns: {#petId})
@TableIndex(name: 'idx_vet_records_date', columns: {#date})
@TableIndex(name: 'idx_vet_records_next_due', columns: {#nextDueDate})
class VetRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 100)();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get nextDueDate => dateTime().nullable()();
  TextColumn get clinic => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isVaccine => boolean().withDefault(const Constant(false))();
  RealColumn get cost => real().nullable()();
  TextColumn get batchNumber => text().nullable()();
  TextColumn get manufacturer => text().nullable()();
}

/// Medication plans with weight-based dosing parameters.
@TableIndex(name: 'idx_med_plans_pet_id', columns: {#petId})
class MedicationPlans extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  RealColumn get doseMgPerKg => real()();
  RealColumn get concentrationMgPerMl => real().nullable()();
  RealColumn get tabletStrengthMg => real().nullable()();
  IntColumn get frequencyHours => integer()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  TextColumn get instructions => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Individual medication administrations (given, missed, or skipped).
@TableIndex(name: 'idx_med_doses_pet_id', columns: {#petId})
@TableIndex(name: 'idx_med_doses_plan_id', columns: {#planId})
@TableIndex(name: 'idx_med_doses_given_at', columns: {#givenAt})
class MedicationDoses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get planId => integer()
      .references(MedicationPlans, #id, onDelete: KeyAction.cascade)();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get givenAt => dateTime()();
  RealColumn get doseMg => real()();
  RealColumn get volumeMl => real().nullable()();
  TextColumn get status => text().withDefault(const Constant('given'))();
  TextColumn get notes => text().nullable()();
}

/// Feeding plans driving portion calculations.
@TableIndex(name: 'idx_feeding_plans_pet_id', columns: {#petId})
class FeedingPlans extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  IntColumn get mealsPerDay => integer().withDefault(const Constant(2))();
  TextColumn get foodName => text().nullable()();
  RealColumn get kcalPer100g => real().nullable()();
  TextColumn get activityLevel =>
      text().withDefault(const Constant('moderate'))();
  TextColumn get lifeStage => text().withDefault(const Constant('adult'))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Logged meals with portion and energy density.
@TableIndex(name: 'idx_meal_logs_pet_id', columns: {#petId})
@TableIndex(name: 'idx_meal_logs_fed_at', columns: {#fedAt})
class MealLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get fedAt => dateTime()();
  TextColumn get foodName => text().withLength(min: 1, max: 100)();
  RealColumn get grams => real()();
  RealColumn get kcalPer100g => real().nullable()();
  TextColumn get mealType => text().withDefault(const Constant('other'))();
  TextColumn get notes => text().nullable()();
}

/// Weekly walk distance/duration goals per pet.
@TableIndex(name: 'idx_walk_goals_pet_id', columns: {#petId})
class WalkGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  RealColumn get weeklyDistanceKm => real()();
  IntColumn get weeklyMinutes => integer()();
  IntColumn get dailyWalks => integer().withDefault(const Constant(1))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Logged walks and exercise sessions.
@TableIndex(name: 'idx_walk_logs_pet_id', columns: {#petId})
@TableIndex(name: 'idx_walk_logs_started_at', columns: {#startedAt})
class WalkLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get startedAt => dateTime()();
  IntColumn get durationMinutes => integer()();
  RealColumn get distanceKm => real()();
  TextColumn get intensity =>
      text().withDefault(const Constant('moderate'))();
  TextColumn get routeNotes => text().nullable()();
  TextColumn get notes => text().nullable()();
}

/// Recurring grooming plans per service and coat type.
@TableIndex(name: 'idx_grooming_plans_pet_id', columns: {#petId})
class GroomingPlans extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  TextColumn get service => text()();
  IntColumn get intervalDays => integer()();
  TextColumn get coatType => text().withDefault(const Constant('medium'))();
  DateTimeColumn get lastGroomedAt => dateTime().nullable()();
  DateTimeColumn get nextDueAt => dateTime()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Completed grooming sessions with optional cost.
@TableIndex(name: 'idx_grooming_logs_pet_id', columns: {#petId})
@TableIndex(name: 'idx_grooming_logs_groomed_at', columns: {#groomedAt})
class GroomingLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get groomedAt => dateTime()();
  TextColumn get service => text()();
  RealColumn get cost => real().nullable()();
  TextColumn get groomerName => text().nullable()();
  DateTimeColumn get nextDueAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
}

/// Planned and completed vet appointments with cost tracking.
@TableIndex(name: 'idx_vet_appointments_pet_id', columns: {#petId})
@TableIndex(name: 'idx_vet_appointments_scheduled_at', columns: {#scheduledAt})
class VetAppointments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 100)();
  TextColumn get visitType => text().withDefault(const Constant('checkup'))();
  DateTimeColumn get scheduledAt => dateTime()();
  TextColumn get clinic => text().nullable()();
  TextColumn get vetName => text().nullable()();
  RealColumn get estimatedCost => real().nullable()();
  RealColumn get actualCost => real().nullable()();
  TextColumn get status => text().withDefault(const Constant('scheduled'))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// General pet cost entries (food, supplies, insurance, and more).
@TableIndex(name: 'idx_cost_entries_pet_id', columns: {#petId})
@TableIndex(name: 'idx_cost_entries_spent_at', columns: {#spentAt})
class CostEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  TextColumn get category => text().withLength(min: 1, max: 40)();
  RealColumn get amount => real()();
  DateTimeColumn get spentAt => dateTime()();
  TextColumn get notes => text().nullable()();
}

/// Symptom and health diary entries.
@TableIndex(name: 'idx_symptom_entries_pet_id', columns: {#petId})
@TableIndex(name: 'idx_symptom_entries_observed_at', columns: {#observedAt})
class SymptomEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get observedAt => dateTime()();
  TextColumn get symptom => text()();
  TextColumn get severity => text().withDefault(const Constant('mild'))();
  TextColumn get appetite => text().withDefault(const Constant('normal'))();
  TextColumn get energy => text().withDefault(const Constant('normal'))();
  RealColumn get temperatureC => real().nullable()();
  BoolColumn get vetContacted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
}

/// Training goals per skill.
@TableIndex(name: 'idx_training_goals_pet_id', columns: {#petId})
class TrainingGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  TextColumn get skill => text().withLength(min: 1, max: 80)();
  TextColumn get category =>
      text().withDefault(const Constant('obedience'))();
  TextColumn get targetLevel =>
      text().withDefault(const Constant('reliable'))();
  DateTimeColumn get targetDate => dateTime().nullable()();
  TextColumn get currentLevel =>
      text().withDefault(const Constant('beginner'))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Training and behaviour log entries with milestones.
@TableIndex(name: 'idx_training_entries_pet_id', columns: {#petId})
@TableIndex(name: 'idx_training_entries_trained_at', columns: {#trainedAt})
class TrainingEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get trainedAt => dateTime()();
  TextColumn get skill => text().withLength(min: 1, max: 80)();
  TextColumn get category =>
      text().withDefault(const Constant('obedience'))();
  IntColumn get durationMinutes => integer()();
  RealColumn get successRate => real().withDefault(const Constant(0))();
  BoolColumn get isMilestone =>
      boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
}

/// Pet documents vault metadata (certificates, insurance, permits).
@TableIndex(name: 'idx_pet_documents_pet_id', columns: {#petId})
@TableIndex(name: 'idx_pet_documents_expires_at', columns: {#expiresAt})
class PetDocuments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 100)();
  TextColumn get category => text().withDefault(const Constant('other'))();
  DateTimeColumn get issuedAt => dateTime().nullable()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  TextColumn get referenceNumber => text().nullable()();
  TextColumn get issuer => text().nullable()();
  TextColumn get filePath => text().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Saved pet-list search filters.
class SavedFilters extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get query => text().withDefault(const Constant(''))();
  TextColumn get species => text().nullable()();
  TextColumn get sortKey => text().withDefault(const Constant('name'))();
  BoolColumn get onlyOverdue =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get includeArchived =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Photo timeline entries per pet.
@TableIndex(name: 'idx_photo_entries_pet_id', columns: {#petId})
@TableIndex(name: 'idx_photo_entries_taken_at', columns: {#takenAt})
class PhotoEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  TextColumn get photoPath => text()();
  DateTimeColumn get takenAt => dateTime()();
  TextColumn get caption => text().nullable()();
  TextColumn get milestone => text().nullable()();
}

/// Weight goals per pet.
@TableIndex(name: 'idx_weight_goals_pet_id', columns: {#petId})
class WeightGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  RealColumn get targetWeightKg => real()();
  DateTimeColumn get targetDate => dateTime().nullable()();
  RealColumn get startWeightKg => real()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

/// Body-condition score entries (9-point scale).
@TableIndex(name: 'idx_bcs_entries_pet_id', columns: {#petId})
@TableIndex(name: 'idx_bcs_entries_recorded_at', columns: {#recordedAt})
class BodyConditionEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId =>
      integer().references(Pets, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get recordedAt => dateTime()();
  IntColumn get score => integer()();
  TextColumn get notes => text().nullable()();
}

/// Singleton user preferences row (id = 1).
class AppSettings extends Table {
  IntColumn get id => integer()();
  TextColumn get themeMode => text().withDefault(const Constant('system'))();
  TextColumn get weightUnit => text().withDefault(const Constant('kg'))();
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get digestEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get digestHour => integer().withDefault(const Constant(8))();
  IntColumn get digestMinute => integer().withDefault(const Constant(0))();
  BoolColumn get quietHoursEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get quietStartHour => integer().withDefault(const Constant(22))();
  IntColumn get quietEndHour => integer().withDefault(const Constant(7))();
  BoolColumn get overdueAlertsEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get vaccineAlertsEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get documentAlertsEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get currencyCode => text().withDefault(const Constant('INR'))();
  RealColumn get monthlyBudget => real().nullable()();
  BoolColumn get reduceMotion =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get largeText => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Local SQLite database powered by Drift.
@DriftDatabase(
  tables: [
    Pets,
    CareSchedules,
    CareLogs,
    WeightEntries,
    VetRecords,
    AppSettings,
    MedicationPlans,
    MedicationDoses,
    FeedingPlans,
    MealLogs,
    WalkGoals,
    WalkLogs,
    GroomingPlans,
    GroomingLogs,
    VetAppointments,
    CostEntries,
    SymptomEntries,
    TrainingGoals,
    TrainingEntries,
    PetDocuments,
    SavedFilters,
    PhotoEntries,
    WeightGoals,
    BodyConditionEntries,
  ],
)
class PawLogDatabase extends _$PawLogDatabase {
  PawLogDatabase(super.e);

  /// Opens an in-memory database suitable for unit and widget tests.
  factory PawLogDatabase.inMemory() => PawLogDatabase(NativeDatabase.memory());

  /// Opens the persistent on-device SQLite database file.
  factory PawLogDatabase.persistent() => PawLogDatabase(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await into(appSettings).insert(
            AppSettingsCompanion.insert(id: const Value(1)),
            mode: InsertMode.insertOrIgnore,
          );
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // Care-expansion tables (schema v2).
            await m.createTable(medicationPlans);
            await m.createTable(medicationDoses);
            await m.createTable(feedingPlans);
            await m.createTable(mealLogs);
            await m.createTable(walkGoals);
            await m.createTable(walkLogs);
            await m.createTable(groomingPlans);
            await m.createTable(groomingLogs);
            await m.createTable(vetAppointments);
            await m.createTable(costEntries);
            await m.createTable(symptomEntries);
            await m.createTable(trainingGoals);
            await m.createTable(trainingEntries);
            await m.createTable(petDocuments);
            await m.createTable(savedFilters);
            await m.createTable(photoEntries);
            await m.createTable(weightGoals);
            await m.createTable(bodyConditionEntries);
            await m.addColumn(pets, pets.targetWeightKg);
            await m.addColumn(weightEntries, weightEntries.bodyConditionScore);
            await m.addColumn(vetRecords, vetRecords.cost);
            await m.addColumn(vetRecords, vetRecords.batchNumber);
            await m.addColumn(vetRecords, vetRecords.manufacturer);
            await m.addColumn(appSettings, appSettings.digestEnabled);
            await m.addColumn(appSettings, appSettings.digestHour);
            await m.addColumn(appSettings, appSettings.digestMinute);
            await m.addColumn(appSettings, appSettings.quietHoursEnabled);
            await m.addColumn(appSettings, appSettings.quietStartHour);
            await m.addColumn(appSettings, appSettings.quietEndHour);
            await m.addColumn(appSettings, appSettings.overdueAlertsEnabled);
            await m.addColumn(appSettings, appSettings.vaccineAlertsEnabled);
            await m.addColumn(appSettings, appSettings.documentAlertsEnabled);
            await m.addColumn(appSettings, appSettings.currencyCode);
            await m.addColumn(appSettings, appSettings.monthlyBudget);
            await m.addColumn(appSettings, appSettings.reduceMotion);
            await m.addColumn(appSettings, appSettings.largeText);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
          if (details.wasCreated) {
            await into(appSettings).insert(
              AppSettingsCompanion.insert(id: const Value(1)),
              mode: InsertMode.insertOrIgnore,
            );
          }
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'pawlog.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
