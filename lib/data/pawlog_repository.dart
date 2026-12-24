import 'package:drift/drift.dart';

import '../domain/logic/backup_serializer.dart';
import 'care_repository.dart';
import '../domain/logic/date_utils.dart';
import '../domain/logic/schedule_calculator.dart';
import '../domain/models/app_preferences.dart';
import '../domain/models/care_type.dart';
import '../domain/models/pet_records.dart';
import '../domain/models/pet_sex.dart';
import '../domain/models/species.dart';
import 'pawlog_database.dart' hide VetRecord;
import 'pawlog_database.dart' as db_row show VetRecord;

/// Input payload for creating or updating a pet profile.
class PetDraft {
  const PetDraft({
    required this.name,
    required this.species,
    this.breed,
    this.sex = PetSex.unknown,
    this.dateOfBirth,
    this.weightKg,
    this.targetWeightKg,
    this.microchip,
    this.photoPath,
    this.notes,
    this.isArchived = false,
  });

  final String name;
  final PetSpecies species;
  final String? breed;
  final PetSex sex;
  final DateTime? dateOfBirth;
  final double? weightKg;
  final double? targetWeightKg;
  final String? microchip;
  final String? photoPath;
  final String? notes;
  final bool isArchived;
}

/// Input payload for creating or updating a recurring care schedule.
class CareScheduleDraft {
  const CareScheduleDraft({
    required this.petId,
    required this.careType,
    this.label,
    required this.intervalDays,
    required this.startDate,
    this.nextDueAt,
    this.isEnabled = true,
  });

  final int petId;
  final CareType careType;
  final String? label;
  final int intervalDays;
  final DateTime startDate;
  final DateTime? nextDueAt;
  final bool isEnabled;
}

/// Input payload for creating or updating a vet/vaccine record.
class VetRecordDraft {
  const VetRecordDraft({
    required this.petId,
    required this.title,
    required this.date,
    this.nextDueDate,
    this.clinic,
    this.notes,
    this.isVaccine = false,
    this.cost,
    this.batchNumber,
    this.manufacturer,
  });

  final int petId;
  final String title;
  final DateTime date;
  final DateTime? nextDueDate;
  final String? clinic;
  final String? notes;
  final bool isVaccine;
  final double? cost;
  final String? batchNumber;
  final String? manufacturer;
}

/// High-level repository wrapping [PawLogDatabase] with transactional care
/// operations, undo restoration, weight profile syncing, backup export/import,
/// and reactive streams.
class PawLogRepository {
  PawLogRepository(this.db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final PawLogDatabase db;
  final DateTime Function() _clock;

  DateTime get _now => _clock();

  // ---------------------------------------------------------------------------
  // Reactive streams
  // ---------------------------------------------------------------------------

  Stream<List<PetRecord>> watchPets() =>
      (db.select(db.pets)..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch()
          .map((rows) => rows.map(_mapPet).toList());

  Stream<List<CareScheduleRecord>> watchSchedules() =>
      (db.select(db.careSchedules)
            ..orderBy([(t) => OrderingTerm.asc(t.nextDueAt)]))
          .watch()
          .map((rows) => rows.map(_mapSchedule).toList());

  Stream<List<CareLogRecord>> watchLogs() => (db.select(db.careLogs)
        ..orderBy([
          (t) => OrderingTerm.desc(t.performedAt),
          (t) => OrderingTerm.desc(t.id),
        ]))
      .watch()
      .map((rows) => rows.map(_mapLog).toList());

  Stream<List<WeightEntryRecord>> watchWeights() =>
      (db.select(db.weightEntries)
            ..orderBy([
              (t) => OrderingTerm.desc(t.recordedAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map(_mapWeight).toList());

  Stream<List<VetRecord>> watchVetRecords() => (db.select(db.vetRecords)
        ..orderBy([
          (t) => OrderingTerm.desc(t.date),
          (t) => OrderingTerm.desc(t.id),
        ]))
      .watch()
      .map((rows) => rows.map(_mapVetRecord).toList());

  Stream<UserPreferences> watchSettings() =>
      (db.select(db.appSettings)..where((t) => t.id.equals(1)))
          .watchSingleOrNull()
          .map(
            (row) => row == null ? const UserPreferences() : _mapSettings(row),
          );

  // ---------------------------------------------------------------------------
  // Pets CRUD
  // ---------------------------------------------------------------------------

  Future<List<PetRecord>> getAllPets() async {
    final rows = await db.select(db.pets).get();
    return rows.map(_mapPet).toList();
  }

  Future<PetRecord?> getPetById(int id) async {
    final row = await (db.select(db.pets)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _mapPet(row);
  }

  Future<int> createPet(PetDraft draft) async {
    final now = _now;
    return db.transaction(() async {
      final petId = await db.into(db.pets).insert(
            PetsCompanion.insert(
              name: draft.name.trim(),
              species: draft.species.storageKey,
              breed: Value(_nullIfBlank(draft.breed)),
              sex: Value(draft.sex.storageKey),
              dateOfBirth: Value(
                draft.dateOfBirth == null
                    ? null
                    : PawDateUtils.dateOnly(draft.dateOfBirth!),
              ),
              weightKg: Value(draft.weightKg),
              targetWeightKg: Value(draft.targetWeightKg),
              microchip: Value(_nullIfBlank(draft.microchip)),
              photoPath: Value(_nullIfBlank(draft.photoPath)),
              notes: Value(_nullIfBlank(draft.notes)),
              isArchived: Value(draft.isArchived),
              createdAt: now,
              updatedAt: now,
            ),
          );

      // Record initial weight measurement when provided on pet creation so
      // weight history and profile stay aligned from day one.
      if (draft.weightKg != null && draft.weightKg! > 0) {
        await db.into(db.weightEntries).insert(
              WeightEntriesCompanion.insert(
                petId: petId,
                recordedAt: PawDateUtils.dateOnly(now),
                weightKg: draft.weightKg!,
                notes: const Value('Initial weight'),
              ),
            );
      }

      return petId;
    });
  }

  Future<void> updatePet(int petId, PetDraft draft) async {
    final now = _now;
    await (db.update(db.pets)..where((t) => t.id.equals(petId))).write(
      PetsCompanion(
        name: Value(draft.name.trim()),
        species: Value(draft.species.storageKey),
        breed: Value(_nullIfBlank(draft.breed)),
        sex: Value(draft.sex.storageKey),
        dateOfBirth: Value(
          draft.dateOfBirth == null
              ? null
              : PawDateUtils.dateOnly(draft.dateOfBirth!),
        ),
        weightKg: Value(draft.weightKg),
        targetWeightKg: Value(draft.targetWeightKg),
        microchip: Value(_nullIfBlank(draft.microchip)),
        photoPath: Value(_nullIfBlank(draft.photoPath)),
        notes: Value(_nullIfBlank(draft.notes)),
        isArchived: Value(draft.isArchived),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> setPetArchived(int petId, {required bool archived}) async {
    await (db.update(db.pets)..where((t) => t.id.equals(petId))).write(
      PetsCompanion(
        isArchived: Value(archived),
        updatedAt: Value(_now),
      ),
    );
  }

  Future<void> deletePet(int petId) async {
    await (db.delete(db.pets)..where((t) => t.id.equals(petId))).go();
  }

  Future<PawLogBackup?> snapshotSinglePet(int petId) async {
    final petRow = await (db.select(db.pets)..where((t) => t.id.equals(petId)))
        .getSingleOrNull();
    if (petRow == null) return null;
    final schedRows = await (db.select(db.careSchedules)
          ..where((t) => t.petId.equals(petId)))
        .get();
    final logRows = await (db.select(db.careLogs)
          ..where((t) => t.petId.equals(petId)))
        .get();
    final weightRows = await (db.select(db.weightEntries)
          ..where((t) => t.petId.equals(petId)))
        .get();
    final vetRows = await (db.select(db.vetRecords)
          ..where((t) => t.petId.equals(petId)))
        .get();
    return PawLogBackup(
      exportedAt: _now,
      preferences: await getSettings(),
      pets: [_mapPet(petRow)],
      schedules: schedRows.map(_mapSchedule).toList(),
      logs: logRows.map(_mapLog).toList(),
      weights: weightRows.map(_mapWeight).toList(),
      vetRecords: vetRows.map(_mapVetRecord).toList(),
    );
  }

  Future<void> restorePetSnapshot(PawLogBackup snapshot) async {
    await db.transaction(() async {
      for (final p in snapshot.pets) {
        await db.into(db.pets).insert(
              PetsCompanion.insert(
                id: Value(p.id),
                name: p.name,
                species: p.species.storageKey,
                breed: Value(p.breed),
                sex: Value(p.sex.storageKey),
                dateOfBirth: Value(p.dateOfBirth),
                weightKg: Value(p.weightKg),
                targetWeightKg: Value(p.targetWeightKg),
                microchip: Value(p.microchip),
                photoPath: Value(p.photoPath),
                notes: Value(p.notes),
                isArchived: Value(p.isArchived),
                createdAt: p.createdAt,
                updatedAt: p.updatedAt,
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
      for (final s in snapshot.schedules) {
        await db.into(db.careSchedules).insert(
              CareSchedulesCompanion.insert(
                id: Value(s.id),
                petId: s.petId,
                careType: s.careType.storageKey,
                label: Value(s.label),
                intervalDays: s.intervalDays,
                startDate: s.startDate,
                lastCompletedAt: Value(s.lastCompletedAt),
                nextDueAt: s.nextDueAt,
                snoozedUntil: Value(s.snoozedUntil),
                isEnabled: Value(s.isEnabled),
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
      for (final l in snapshot.logs) {
        await db.into(db.careLogs).insert(
              CareLogsCompanion.insert(
                id: Value(l.id),
                petId: l.petId,
                scheduleId: Value(l.scheduleId),
                careType: l.careType.storageKey,
                label: Value(l.label),
                performedAt: l.performedAt,
                notes: Value(l.notes),
                wasSkipped: Value(l.wasSkipped),
                previousDueAt: Value(l.previousDueAt),
                previousLastCompletedAt: Value(l.previousLastCompletedAt),
                previousSnoozedUntil: Value(l.previousSnoozedUntil),
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
      for (final w in snapshot.weights) {
        await db.into(db.weightEntries).insert(
              WeightEntriesCompanion.insert(
                id: Value(w.id),
                petId: w.petId,
                recordedAt: w.recordedAt,
                weightKg: w.weightKg,
                bodyConditionScore: Value(w.bodyConditionScore),
                notes: Value(w.notes),
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
      for (final v in snapshot.vetRecords) {
        await db.into(db.vetRecords).insert(
              VetRecordsCompanion.insert(
                id: Value(v.id),
                petId: v.petId,
                title: v.title,
                date: v.date,
                nextDueDate: Value(v.nextDueDate),
                clinic: Value(v.clinic),
                notes: Value(v.notes),
                isVaccine: Value(v.isVaccine),
                cost: Value(v.cost),
                batchNumber: Value(v.batchNumber),
                manufacturer: Value(v.manufacturer),
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Care schedules CRUD & transactional actions
  // ---------------------------------------------------------------------------

  Future<int> createSchedule(CareScheduleDraft draft) async {
    final start = PawDateUtils.dateOnly(draft.startDate);
    final nextDue = PawDateUtils.dateOnly(draft.nextDueAt ?? start);
    return db.into(db.careSchedules).insert(
          CareSchedulesCompanion.insert(
            petId: draft.petId,
            careType: draft.careType.storageKey,
            label: Value(_nullIfBlank(draft.label)),
            intervalDays: draft.intervalDays < 1 ? 1 : draft.intervalDays,
            startDate: start,
            nextDueAt: nextDue,
            isEnabled: Value(draft.isEnabled),
          ),
        );
  }

  Future<void> updateSchedule(int scheduleId, CareScheduleDraft draft) async {
    final start = PawDateUtils.dateOnly(draft.startDate);
    final nextDue = PawDateUtils.dateOnly(draft.nextDueAt ?? start);
    await (db.update(db.careSchedules)..where((t) => t.id.equals(scheduleId)))
        .write(
      CareSchedulesCompanion(
        careType: Value(draft.careType.storageKey),
        label: Value(_nullIfBlank(draft.label)),
        intervalDays: Value(draft.intervalDays < 1 ? 1 : draft.intervalDays),
        startDate: Value(start),
        nextDueAt: Value(nextDue),
        snoozedUntil: const Value(null),
        isEnabled: Value(draft.isEnabled),
      ),
    );
  }

  Future<void> deleteSchedule(int scheduleId) async {
    await (db.delete(db.careSchedules)..where((t) => t.id.equals(scheduleId)))
        .go();
  }

  /// Marks a schedule completed: advances `nextDueAt`, clears snooze, updates
  /// `lastCompletedAt`, and inserts an undoable [CareLogRecord] atomically.
  /// Returns the newly inserted log ID.
  Future<int> completeSchedule({
    required int scheduleId,
    DateTime? performedAt,
    String? notes,
  }) async {
    final when = performedAt ?? _now;
    return db.transaction(() async {
      final schedule = await (db.select(db.careSchedules)
            ..where((t) => t.id.equals(scheduleId)))
          .getSingleOrNull();
      if (schedule == null) {
        throw StateError('Care schedule $scheduleId not found.');
      }

      final nextDue = ScheduleCalculator.nextDueAfterComplete(
        completedAt: when,
        intervalDays: schedule.intervalDays,
      );

      final logId = await db.into(db.careLogs).insert(
            CareLogsCompanion.insert(
              petId: schedule.petId,
              scheduleId: Value(schedule.id),
              careType: schedule.careType,
              label: Value(schedule.label),
              performedAt: when,
              notes: Value(_nullIfBlank(notes)),
              wasSkipped: const Value(false),
              previousDueAt: Value(schedule.nextDueAt),
              previousLastCompletedAt: Value(schedule.lastCompletedAt),
              previousSnoozedUntil: Value(schedule.snoozedUntil),
            ),
          );

      await (db.update(db.careSchedules)..where((t) => t.id.equals(scheduleId)))
          .write(
        CareSchedulesCompanion(
          lastCompletedAt: Value(when),
          nextDueAt: Value(nextDue),
          snoozedUntil: const Value(null),
        ),
      );

      return logId;
    });
  }

  /// Skips a scheduled care occurrence: advances `nextDueAt`, clears snooze,
  /// and records a `CareLog` with `wasSkipped = true` so the skip is auditable
  /// and undoable.
  Future<int> skipSchedule({
    required int scheduleId,
    DateTime? performedAt,
    String? notes,
  }) async {
    final when = performedAt ?? _now;
    return db.transaction(() async {
      final schedule = await (db.select(db.careSchedules)
            ..where((t) => t.id.equals(scheduleId)))
          .getSingleOrNull();
      if (schedule == null) {
        throw StateError('Care schedule $scheduleId not found.');
      }

      final nextDue = ScheduleCalculator.nextDueAfterSkip(
        currentDueAt: schedule.nextDueAt,
        intervalDays: schedule.intervalDays,
        now: when,
      );

      final logId = await db.into(db.careLogs).insert(
            CareLogsCompanion.insert(
              petId: schedule.petId,
              scheduleId: Value(schedule.id),
              careType: schedule.careType,
              label: Value(schedule.label),
              performedAt: when,
              notes: Value(_nullIfBlank(notes)),
              wasSkipped: const Value(true),
              previousDueAt: Value(schedule.nextDueAt),
              previousLastCompletedAt: Value(schedule.lastCompletedAt),
              previousSnoozedUntil: Value(schedule.snoozedUntil),
            ),
          );

      await (db.update(db.careSchedules)..where((t) => t.id.equals(scheduleId)))
          .write(
        CareSchedulesCompanion(
          nextDueAt: Value(nextDue),
          snoozedUntil: const Value(null),
        ),
      );

      return logId;
    });
  }

  /// Snoozes a schedule forward by [days] without logging completion.
  Future<void> snoozeSchedule({
    required int scheduleId,
    required int days,
  }) async {
    await db.transaction(() async {
      final schedule = await (db.select(db.careSchedules)
            ..where((t) => t.id.equals(scheduleId)))
          .getSingleOrNull();
      if (schedule == null) {
        throw StateError('Care schedule $scheduleId not found.');
      }

      final until = ScheduleCalculator.snoozeUntil(
        currentDueAt: schedule.nextDueAt,
        days: days,
        now: _now,
      );

      await (db.update(db.careSchedules)..where((t) => t.id.equals(scheduleId)))
          .write(
        CareSchedulesCompanion(snoozedUntil: Value(until)),
      );
    });
  }

  /// Logs an ad-hoc care event not tied to a recurring schedule.
  Future<int> addAdHocCareLog({
    required int petId,
    required CareType careType,
    String? label,
    DateTime? performedAt,
    String? notes,
  }) async {
    return db.into(db.careLogs).insert(
          CareLogsCompanion.insert(
            petId: petId,
            careType: careType.storageKey,
            label: Value(_nullIfBlank(label)),
            performedAt: performedAt ?? _now,
            notes: Value(_nullIfBlank(notes)),
            wasSkipped: const Value(false),
          ),
        );
  }

  /// Deletes a care log and restores its linked schedule's previous state
  /// (`nextDueAt`, `lastCompletedAt`, `snoozedUntil`) inside a transaction.
  Future<bool> undoCareLog(int logId) async {
    return db.transaction(() async {
      final log = await (db.select(db.careLogs)..where((t) => t.id.equals(logId)))
          .getSingleOrNull();
      if (log == null) return false;

      if (log.scheduleId != null && log.previousDueAt != null) {
        await (db.update(db.careSchedules)
              ..where((t) => t.id.equals(log.scheduleId!)))
            .write(
          CareSchedulesCompanion(
            nextDueAt: Value(log.previousDueAt!),
            lastCompletedAt: Value(log.previousLastCompletedAt),
            snoozedUntil: Value(log.previousSnoozedUntil),
          ),
        );
      }

      await (db.delete(db.careLogs)..where((t) => t.id.equals(logId))).go();
      return true;
    });
  }

  // ---------------------------------------------------------------------------
  // Weight measurements (latest automatically syncs to pet profile)
  // ---------------------------------------------------------------------------

  Future<int> addWeightEntry({
    required int petId,
    required double weightKg,
    DateTime? recordedAt,
    String? notes,
    int? bodyConditionScore,
  }) async {
    return db.transaction(() async {
      final id = await db.into(db.weightEntries).insert(
            WeightEntriesCompanion.insert(
              petId: petId,
              recordedAt: PawDateUtils.dateOnly(recordedAt ?? _now),
              weightKg: weightKg,
              bodyConditionScore: Value(bodyConditionScore),
              notes: Value(_nullIfBlank(notes)),
            ),
          );
      await _syncPetLatestWeight(petId);
      return id;
    });
  }

  Future<void> deleteWeightEntry(int entryId) async {
    await db.transaction(() async {
      final entry = await (db.select(db.weightEntries)
            ..where((t) => t.id.equals(entryId)))
          .getSingleOrNull();
      if (entry == null) return;
      await (db.delete(db.weightEntries)..where((t) => t.id.equals(entryId)))
          .go();
      await _syncPetLatestWeight(entry.petId);
    });
  }

  Future<void> _syncPetLatestWeight(int petId) async {
    final latest = await (db.select(db.weightEntries)
          ..where((t) => t.petId.equals(petId))
          ..orderBy([
            (t) => OrderingTerm.desc(t.recordedAt),
            (t) => OrderingTerm.desc(t.id),
          ])
          ..limit(1))
        .getSingleOrNull();
    await (db.update(db.pets)..where((t) => t.id.equals(petId))).write(
      PetsCompanion(
        weightKg: Value(latest?.weightKg),
        updatedAt: Value(_now),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Vet & vaccine records
  // ---------------------------------------------------------------------------

  Future<int> createVetRecord(VetRecordDraft draft) async {
    return db.into(db.vetRecords).insert(
          VetRecordsCompanion.insert(
            petId: draft.petId,
            title: draft.title.trim(),
            date: PawDateUtils.dateOnly(draft.date),
            nextDueDate: Value(
              draft.nextDueDate == null
                  ? null
                  : PawDateUtils.dateOnly(draft.nextDueDate!),
            ),
            clinic: Value(_nullIfBlank(draft.clinic)),
            notes: Value(_nullIfBlank(draft.notes)),
            isVaccine: Value(draft.isVaccine),
            cost: Value(draft.cost),
            batchNumber: Value(_nullIfBlank(draft.batchNumber)),
            manufacturer: Value(_nullIfBlank(draft.manufacturer)),
          ),
        );
  }

  Future<void> updateVetRecord(int id, VetRecordDraft draft) async {
    await (db.update(db.vetRecords)..where((t) => t.id.equals(id))).write(
      VetRecordsCompanion(
        title: Value(draft.title.trim()),
        date: Value(PawDateUtils.dateOnly(draft.date)),
        nextDueDate: Value(
          draft.nextDueDate == null
              ? null
              : PawDateUtils.dateOnly(draft.nextDueDate!),
        ),
        clinic: Value(_nullIfBlank(draft.clinic)),
        notes: Value(_nullIfBlank(draft.notes)),
        isVaccine: Value(draft.isVaccine),
        cost: Value(draft.cost),
        batchNumber: Value(_nullIfBlank(draft.batchNumber)),
        manufacturer: Value(_nullIfBlank(draft.manufacturer)),
      ),
    );
  }

  Future<void> deleteVetRecord(int id) async {
    await (db.delete(db.vetRecords)..where((t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------

  Future<UserPreferences> getSettings() async {
    final row = await (db.select(db.appSettings)..where((t) => t.id.equals(1)))
        .getSingleOrNull();
    return row == null ? const UserPreferences() : _mapSettings(row);
  }

  Future<void> updateSettings(UserPreferences prefs) async {
    await db.into(db.appSettings).insert(
          settingsCompanion(prefs),
          mode: InsertMode.insertOrReplace,
        );
  }

  /// Full settings row companion for [prefs] (shared with backup import).
  static AppSettingsCompanion settingsCompanion(UserPreferences prefs) {
    return AppSettingsCompanion.insert(
      id: const Value(1),
      themeMode: Value(prefs.themeMode.storageKey),
      weightUnit: Value(prefs.weightUnit.storageKey),
      notificationsEnabled: Value(prefs.notificationsEnabled),
      onboardingCompleted: Value(prefs.onboardingCompleted),
      digestEnabled: Value(prefs.digestEnabled),
      digestHour: Value(prefs.digestHour),
      digestMinute: Value(prefs.digestMinute),
      quietHoursEnabled: Value(prefs.quietHoursEnabled),
      quietStartHour: Value(prefs.quietStartHour),
      quietEndHour: Value(prefs.quietEndHour),
      overdueAlertsEnabled: Value(prefs.overdueAlertsEnabled),
      vaccineAlertsEnabled: Value(prefs.vaccineAlertsEnabled),
      documentAlertsEnabled: Value(prefs.documentAlertsEnabled),
      currencyCode: Value(prefs.currencyCode),
      monthlyBudget: Value(prefs.monthlyBudget),
      reduceMotion: Value(prefs.reduceMotion),
      largeText: Value(prefs.largeText),
    );
  }

  // ---------------------------------------------------------------------------
  // Backup export / import / clear-all
  // ---------------------------------------------------------------------------

  Future<String> exportBackupJson() async {
    final petRows = await db.select(db.pets).get();
    final schedRows = await db.select(db.careSchedules).get();
    final logRows = await db.select(db.careLogs).get();
    final weightRows = await db.select(db.weightEntries).get();
    final vetRows = await db.select(db.vetRecords).get();
    final prefs = await getSettings();

    final backup = PawLogBackup(
      exportedAt: _now,
      preferences: prefs,
      pets: petRows.map(_mapPet).toList(),
      schedules: schedRows.map(_mapSchedule).toList(),
      logs: logRows.map(_mapLog).toList(),
      weights: weightRows.map(_mapWeight).toList(),
      vetRecords: vetRows.map(_mapVetRecord).toList(),
      care: await CareRepository(db, clock: _clock).snapshot(),
    );
    return BackupSerializer.encode(backup);
  }

  /// Validates and atomically replaces all database records from [jsonText].
  /// Throws [BackupValidationException] without mutating data if invalid.
  Future<PawLogBackup> importBackupJson(String jsonText) async {
    final backup = BackupSerializer.decodeAndValidate(jsonText);

    await db.transaction(() async {
      await _clearAllRecordsInsideTransaction();

      await db.into(db.appSettings).insert(
            settingsCompanion(backup.preferences),
            mode: InsertMode.insertOrReplace,
          );

      for (final p in backup.pets) {
        await db.into(db.pets).insert(
              PetsCompanion.insert(
                id: Value(p.id),
                name: p.name,
                species: p.species.storageKey,
                breed: Value(p.breed),
                sex: Value(p.sex.storageKey),
                dateOfBirth: Value(p.dateOfBirth),
                weightKg: Value(p.weightKg),
                targetWeightKg: Value(p.targetWeightKg),
                microchip: Value(p.microchip),
                photoPath: Value(p.photoPath),
                notes: Value(p.notes),
                isArchived: Value(p.isArchived),
                createdAt: p.createdAt,
                updatedAt: p.updatedAt,
              ),
            );
      }
      for (final s in backup.schedules) {
        await db.into(db.careSchedules).insert(
              CareSchedulesCompanion.insert(
                id: Value(s.id),
                petId: s.petId,
                careType: s.careType.storageKey,
                label: Value(s.label),
                intervalDays: s.intervalDays,
                startDate: s.startDate,
                lastCompletedAt: Value(s.lastCompletedAt),
                nextDueAt: s.nextDueAt,
                snoozedUntil: Value(s.snoozedUntil),
                isEnabled: Value(s.isEnabled),
              ),
            );
      }
      for (final l in backup.logs) {
        await db.into(db.careLogs).insert(
              CareLogsCompanion.insert(
                id: Value(l.id),
                petId: l.petId,
                scheduleId: Value(l.scheduleId),
                careType: l.careType.storageKey,
                label: Value(l.label),
                performedAt: l.performedAt,
                notes: Value(l.notes),
                wasSkipped: Value(l.wasSkipped),
                previousDueAt: Value(l.previousDueAt),
                previousLastCompletedAt: Value(l.previousLastCompletedAt),
                previousSnoozedUntil: Value(l.previousSnoozedUntil),
              ),
            );
      }
      for (final w in backup.weights) {
        await db.into(db.weightEntries).insert(
              WeightEntriesCompanion.insert(
                id: Value(w.id),
                petId: w.petId,
                recordedAt: w.recordedAt,
                weightKg: w.weightKg,
                bodyConditionScore: Value(w.bodyConditionScore),
                notes: Value(w.notes),
              ),
            );
      }
      for (final v in backup.vetRecords) {
        await db.into(db.vetRecords).insert(
              VetRecordsCompanion.insert(
                id: Value(v.id),
                petId: v.petId,
                title: v.title,
                date: v.date,
                nextDueDate: Value(v.nextDueDate),
                clinic: Value(v.clinic),
                notes: Value(v.notes),
                isVaccine: Value(v.isVaccine),
                cost: Value(v.cost),
                batchNumber: Value(v.batchNumber),
                manufacturer: Value(v.manufacturer),
              ),
            );
      }
      await CareRepository(db, clock: _clock).restore(backup.care);
    });

    return backup;
  }

  /// Clears all user data while preserving onboarding completion preference
  /// unless [resetOnboarding] is true.
  Future<void> clearAllData({bool resetOnboarding = false}) async {
    await db.transaction(() async {
      await _clearAllRecordsInsideTransaction();
      if (resetOnboarding) {
        await db.into(db.appSettings).insert(
              AppSettingsCompanion.insert(id: const Value(1)),
              mode: InsertMode.insertOrReplace,
            );
      }
    });
  }

  Future<void> _clearAllRecordsInsideTransaction() async {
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
    await db.delete(db.careLogs).go();
    await db.delete(db.careSchedules).go();
    await db.delete(db.weightEntries).go();
    await db.delete(db.vetRecords).go();
    await db.delete(db.pets).go();
  }

  // ---------------------------------------------------------------------------
  // Row mappers
  // ---------------------------------------------------------------------------

  static String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  PetRecord _mapPet(Pet row) => PetRecord(
        id: row.id,
        name: row.name,
        species: PetSpecies.fromStorageKey(row.species),
        breed: row.breed,
        sex: PetSex.fromStorageKey(row.sex),
        dateOfBirth: row.dateOfBirth,
        weightKg: row.weightKg,
        targetWeightKg: row.targetWeightKg,
        microchip: row.microchip,
        photoPath: row.photoPath,
        notes: row.notes,
        isArchived: row.isArchived,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  CareScheduleRecord _mapSchedule(CareSchedule row) => CareScheduleRecord(
        id: row.id,
        petId: row.petId,
        careType: CareType.fromStorageKey(row.careType),
        label: row.label,
        intervalDays: row.intervalDays,
        startDate: row.startDate,
        lastCompletedAt: row.lastCompletedAt,
        nextDueAt: row.nextDueAt,
        snoozedUntil: row.snoozedUntil,
        isEnabled: row.isEnabled,
      );

  CareLogRecord _mapLog(CareLog row) => CareLogRecord(
        id: row.id,
        petId: row.petId,
        scheduleId: row.scheduleId,
        careType: CareType.fromStorageKey(row.careType),
        label: row.label,
        performedAt: row.performedAt,
        notes: row.notes,
        wasSkipped: row.wasSkipped,
        previousDueAt: row.previousDueAt,
        previousLastCompletedAt: row.previousLastCompletedAt,
        previousSnoozedUntil: row.previousSnoozedUntil,
      );

  WeightEntryRecord _mapWeight(WeightEntry row) => WeightEntryRecord(
        id: row.id,
        petId: row.petId,
        recordedAt: row.recordedAt,
        weightKg: row.weightKg,
        bodyConditionScore: row.bodyConditionScore,
        notes: row.notes,
      );

  VetRecord _mapVetRecord(db_row.VetRecord row) => VetRecord(
        id: row.id,
        petId: row.petId,
        title: row.title,
        date: row.date,
        nextDueDate: row.nextDueDate,
        clinic: row.clinic,
        notes: row.notes,
        isVaccine: row.isVaccine,
        cost: row.cost,
        batchNumber: row.batchNumber,
        manufacturer: row.manufacturer,
      );

  UserPreferences _mapSettings(AppSetting row) => UserPreferences(
        themeMode: AppThemeChoice.fromStorageKey(row.themeMode),
        weightUnit: WeightUnit.fromStorageKey(row.weightUnit),
        notificationsEnabled: row.notificationsEnabled,
        onboardingCompleted: row.onboardingCompleted,
        digestEnabled: row.digestEnabled,
        digestHour: row.digestHour,
        digestMinute: row.digestMinute,
        quietHoursEnabled: row.quietHoursEnabled,
        quietStartHour: row.quietStartHour,
        quietEndHour: row.quietEndHour,
        overdueAlertsEnabled: row.overdueAlertsEnabled,
        vaccineAlertsEnabled: row.vaccineAlertsEnabled,
        documentAlertsEnabled: row.documentAlertsEnabled,
        currencyCode: row.currencyCode,
        monthlyBudget: row.monthlyBudget,
        reduceMotion: row.reduceMotion,
        largeText: row.largeText,
      );
}
