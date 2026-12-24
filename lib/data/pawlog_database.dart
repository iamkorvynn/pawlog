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
  ],
)
class PawLogDatabase extends _$PawLogDatabase {
  PawLogDatabase(super.e);

  /// Opens an in-memory database suitable for unit and widget tests.
  factory PawLogDatabase.inMemory() => PawLogDatabase(NativeDatabase.memory());

  /// Opens the persistent on-device SQLite database file.
  factory PawLogDatabase.persistent() => PawLogDatabase(_openConnection());

  @override
  int get schemaVersion => 1;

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
          // Sequential schema migrations go here.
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
