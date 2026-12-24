import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/data/pawlog_database.dart';
import 'package:pawlog/data/pawlog_repository.dart';
import 'package:pawlog/domain/logic/backup_serializer.dart';
import 'package:pawlog/domain/models/app_preferences.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/pet_sex.dart';
import 'package:pawlog/domain/models/species.dart';

void main() {
  late PawLogDatabase db;
  late PawLogRepository repo;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 12, 25, 10, 0);
    db = PawLogDatabase.inMemory();
    repo = PawLogRepository(db, clock: () => now);
  });

  tearDown(() async {
    await db.close();
  });

  test('database starts completely empty with default settings', () async {
    expect(await repo.getAllPlantsOrEmptyCheck(db), 0);
    expect(await repo.watchSchedules().first, isEmpty);
    expect(await repo.watchLogs().first, isEmpty);
    expect(await repo.watchWeights().first, isEmpty);
    expect(await repo.watchVetRecords().first, isEmpty);

    final settings = await repo.getSettings();
    expect(settings.themeMode, AppThemeChoice.system);
    expect(settings.weightUnit, WeightUnit.kg);
    expect(settings.notificationsEnabled, isFalse);
    expect(settings.onboardingCompleted, isFalse);
  });

  test('pet CRUD, archive, unarchive, and initial weight entry creation', () async {
    final id = await repo.createPet(
      PetDraft(
        name: 'Scout',
        species: PetSpecies.dog,
        breed: 'Labrador',
        sex: PetSex.male,
        dateOfBirth: DateTime(2023, 5, 10),
        weightKg: 26.5,
        microchip: 'CHIP-123',
        notes: 'Good swimmer',
      ),
    );

    final created = await repo.getPetById(id);
    expect(created, isNotNull);
    expect(created!.name, 'Scout');
    expect(created.species, PetSpecies.dog);
    expect(created.weightKg, 26.5);
    expect(created.isArchived, isFalse);

    final weights = await repo.watchWeights().first;
    expect(weights.length, 1);
    expect(weights.single.weightKg, 26.5);

    await repo.updatePet(
      id,
      const PetDraft(
        name: 'Scout Updated',
        species: PetSpecies.dog,
        breed: 'Golden Mix',
        sex: PetSex.male,
        weightKg: 27.0,
      ),
    );
    final updated = await repo.getPetById(id);
    expect(updated!.name, 'Scout Updated');
    expect(updated.breed, 'Golden Mix');

    await repo.setPetArchived(id, archived: true);
    expect((await repo.getPetById(id))!.isArchived, isTrue);

    await repo.setPetArchived(id, archived: false);
    expect((await repo.getPetById(id))!.isArchived, isFalse);
  });

  test('deleting a pet cascades to schedules, logs, weights, and vet records', () async {
    final petId = await repo.createPet(
      const PetDraft(name: 'Pepper', species: PetSpecies.cat, weightKg: 4.1),
    );
    final schedId = await repo.createSchedule(
      CareScheduleDraft(
        petId: petId,
        careType: CareType.feeding,
        intervalDays: 1,
        startDate: now,
      ),
    );
    await repo.completeSchedule(scheduleId: schedId);
    await repo.createVetRecord(
      VetRecordDraft(
        petId: petId,
        title: 'Checkup',
        date: now,
      ),
    );

    final snapshot = await repo.snapshotSinglePet(petId);
    expect(snapshot, isNotNull);
    expect(snapshot!.pets.length, 1);
    expect(snapshot.schedules.length, 1);
    expect(snapshot.logs.length, 1);
    expect(snapshot.weights.length, 1);
    expect(snapshot.vetRecords.length, 1);

    await repo.deletePet(petId);
    expect(await repo.getAllPets(), isEmpty);
    expect(await repo.watchSchedules().first, isEmpty);
    expect(await repo.watchLogs().first, isEmpty);
    expect(await repo.watchWeights().first, isEmpty);
    expect(await repo.watchVetRecords().first, isEmpty);

    // Restore snapshot brings everything back atomically
    await repo.restorePetSnapshot(snapshot);
    expect((await repo.getAllPets()).single.name, 'Pepper');
    expect((await repo.watchSchedules().first).length, 1);
    expect((await repo.watchLogs().first).length, 1);
    expect((await repo.watchWeights().first).length, 1);
    expect((await repo.watchVetRecords().first).length, 1);
  });

  test('deleting a schedule preserves historical logs via SET NULL', () async {
    final petId = await repo.createPet(
      const PetDraft(name: 'Sunny', species: PetSpecies.bird),
    );
    final schedId = await repo.createSchedule(
      CareScheduleDraft(
        petId: petId,
        careType: CareType.feeding,
        intervalDays: 1,
        startDate: now,
      ),
    );
    await repo.completeSchedule(scheduleId: schedId);
    await repo.deleteSchedule(schedId);

    final logs = await repo.watchLogs().first;
    expect(logs.length, 1);
    expect(logs.single.scheduleId, isNull);
  });

  test('completeSchedule, undoCareLog, snoozeSchedule, and skipSchedule work transactionally', () async {
    final petId = await repo.createPet(
      const PetDraft(name: 'Biscuit', species: PetSpecies.dog),
    );
    final initialDue = DateTime(2026, 12, 23);
    final schedId = await repo.createSchedule(
      CareScheduleDraft(
        petId: petId,
        careType: CareType.walk,
        label: 'Park walk',
        intervalDays: 2,
        startDate: initialDue,
        nextDueAt: initialDue,
      ),
    );

    // Snooze first
    await repo.snoozeSchedule(scheduleId: schedId, days: 3);
    var sched = (await repo.watchSchedules().first).single;
    expect(sched.snoozedUntil, DateTime(2026, 12, 28));

    // Complete clears snooze, advances nextDue, records undo state
    final logId = await repo.completeSchedule(scheduleId: schedId, notes: 'Good energy');
    sched = (await repo.watchSchedules().first).single;
    expect(sched.snoozedUntil, isNull);
    expect(sched.nextDueAt, DateTime(2026, 12, 27));
    expect(sched.lastCompletedAt, now);

    // Undo restores exact prior nextDue, lastCompletedAt, AND snoozedUntil
    final undone = await repo.undoCareLog(logId);
    expect(undone, isTrue);
    sched = (await repo.watchSchedules().first).single;
    expect(sched.nextDueAt, initialDue);
    expect(sched.lastCompletedAt, isNull);
    expect(sched.snoozedUntil, DateTime(2026, 12, 28));
    expect(await repo.watchLogs().first, isEmpty);

    // Skip advances schedule from today (later than initialDue) and writes skipped log
    final skipLogId = await repo.skipSchedule(scheduleId: schedId);
    sched = (await repo.watchSchedules().first).single;
    expect(sched.snoozedUntil, isNull);
    expect(sched.nextDueAt, DateTime(2026, 12, 27));
    final skipLog = (await repo.watchLogs().first).single;
    expect(skipLog.wasSkipped, isTrue);

    // Undo skip restores previous state
    await repo.undoCareLog(skipLogId);
    sched = (await repo.watchSchedules().first).single;
    expect(sched.nextDueAt, initialDue);
    expect(sched.snoozedUntil, DateTime(2026, 12, 28));
  });

  test('adding and deleting weight entries automatically syncs latest weight to pet profile', () async {
    final petId = await repo.createPet(
      const PetDraft(name: 'Mochi', species: PetSpecies.smallPet),
    );
    expect((await repo.getPetById(petId))!.weightKg, isNull);

    await repo.addWeightEntry(
      petId: petId,
      weightKg: 1.2,
      recordedAt: DateTime(2026, 12, 1),
    );
    expect((await repo.getPetById(petId))!.weightKg, 1.2);

    final newerId = await repo.addWeightEntry(
      petId: petId,
      weightKg: 1.45,
      recordedAt: DateTime(2026, 12, 20),
    );
    expect((await repo.getPetById(petId))!.weightKg, 1.45);

    // Inserting an older backdated measurement does NOT overwrite newer profile weight
    await repo.addWeightEntry(
      petId: petId,
      weightKg: 1.0,
      recordedAt: DateTime(2026, 11, 1),
    );
    expect((await repo.getPetById(petId))!.weightKg, 1.45);

    // Deleting the newest rolls profile weight back to 1.2
    await repo.deleteWeightEntry(newerId);
    expect((await repo.getPetById(petId))!.weightKg, 1.2);
  });

  test('vet records CRUD and update work cleanly', () async {
    final petId = await repo.createPet(
      const PetDraft(name: 'Nova', species: PetSpecies.cat),
    );
    final id = await repo.createVetRecord(
      VetRecordDraft(
        petId: petId,
        title: 'Rabies vaccine',
        date: DateTime(2026, 6, 1),
        nextDueDate: DateTime(2027, 6, 1),
        clinic: 'Elm Vet',
        isVaccine: true,
      ),
    );

    var list = await repo.watchVetRecords().first;
    expect(list.single.title, 'Rabies vaccine');
    expect(list.single.isVaccine, isTrue);

    await repo.updateVetRecord(
      id,
      VetRecordDraft(
        petId: petId,
        title: 'Rabies 3-year booster',
        date: DateTime(2026, 6, 1),
        nextDueDate: DateTime(2029, 6, 1),
        clinic: 'Elm Vet Clinic',
        notes: 'Left hind leg',
        isVaccine: true,
      ),
    );
    list = await repo.watchVetRecords().first;
    expect(list.single.title, 'Rabies 3-year booster');
    expect(list.single.clinic, 'Elm Vet Clinic');

    await repo.deleteVetRecord(id);
    expect(await repo.watchVetRecords().first, isEmpty);
  });

  test('export/import backup round-trips and invalid import does not wipe existing data', () async {
    final petId = await repo.createPet(
      const PetDraft(name: 'Clover', species: PetSpecies.fish, notes: 'Betta'),
    );
    await repo.createSchedule(
      CareScheduleDraft(
        petId: petId,
        careType: CareType.feeding,
        intervalDays: 1,
        startDate: now,
      ),
    );
    await repo.updateSettings(
      const UserPreferences(
        themeMode: AppThemeChoice.dark,
        weightUnit: WeightUnit.lb,
        notificationsEnabled: true,
        onboardingCompleted: true,
      ),
    );

    final json = await repo.exportBackupJson();

    // Invalid JSON throws without mutating existing rows
    await expectLater(
      repo.importBackupJson('{"app":"wrong","schemaVersion":1}'),
      throwsA(isA<BackupValidationException>()),
    );
    expect((await repo.getAllPets()).single.name, 'Clover');

    // Clear and re-import
    await repo.clearAllData(resetOnboarding: true);
    expect(await repo.getAllPets(), isEmpty);
    expect((await repo.getSettings()).onboardingCompleted, isFalse);

    await repo.importBackupJson(json);
    expect((await repo.getAllPets()).single.name, 'Clover');
    expect((await repo.watchSchedules().first).length, 1);
    final restoredPrefs = await repo.getSettings();
    expect(restoredPrefs.themeMode, AppThemeChoice.dark);
    expect(restoredPrefs.weightUnit, WeightUnit.lb);
    expect(restoredPrefs.notificationsEnabled, isTrue);
    expect(restoredPrefs.onboardingCompleted, isTrue);
  });

  test('clearAllData preserves onboardingCompleted by default', () async {
    await repo.createPet(const PetDraft(name: 'Echo', species: PetSpecies.other));
    await repo.updateSettings(const UserPreferences(onboardingCompleted: true));

    await repo.clearAllData();
    expect(await repo.getAllPets(), isEmpty);
    expect((await repo.getSettings()).onboardingCompleted, isTrue);
  });
}

extension on PawLogRepository {
  Future<int> getAllPlantsOrEmptyCheck(PawLogDatabase db) async {
    final rows = await db.select(db.pets).get();
    return rows.length;
  }
}
