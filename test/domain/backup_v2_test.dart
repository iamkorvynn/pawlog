import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/data/care_repository.dart';
import 'package:pawlog/data/pawlog_database.dart' hide VetRecord;
import 'package:pawlog/data/pawlog_repository.dart';
import 'package:pawlog/domain/logic/backup_care_codec.dart';
import 'package:pawlog/domain/logic/backup_serializer.dart';
import 'package:pawlog/domain/models/feeding.dart';
import 'package:pawlog/domain/models/medication.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/species.dart';
import 'package:pawlog/domain/models/walk.dart';

void main() {
  final now = DateTime(2026, 12, 26, 10);

  PawLogBackup sampleBackup() {
    return PawLogBackup(
      exportedAt: now,
      preferences: const UserPreferences(
        digestEnabled: true,
        digestHour: 7,
        quietHoursEnabled: true,
        currencyCode: 'INR',
        monthlyBudget: 5000,
        reduceMotion: true,
      ),
      pets: [
        PetRecord(
          id: 1,
          name: 'Milo',
          species: PetSpecies.dog,
          weightKg: 10,
          targetWeightKg: 9,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      schedules: const [],
      logs: const [],
      weights: [
        WeightEntryRecord(
          id: 1,
          petId: 1,
          recordedAt: now,
          weightKg: 10,
          bodyConditionScore: 6,
        ),
      ],
      vetRecords: [
        VetRecord(
          id: 1,
          petId: 1,
          title: 'Rabies',
          date: now,
          isVaccine: true,
          cost: 800,
          batchNumber: 'B123',
          manufacturer: 'Acme',
        ),
      ],
      care: CareBackupData(
        medicationPlans: [
          MedicationPlanRecord(
            id: 1,
            petId: 1,
            name: 'Apoquel',
            doseMgPerKg: 0.5,
            frequencyHours: 24,
            startDate: now,
            createdAt: now,
            updatedAt: now,
          ),
        ],
        medicationDoses: [
          MedicationDoseRecord(
            id: 1,
            planId: 1,
            petId: 1,
            givenAt: now,
            doseMg: 5,
          ),
        ],
        mealLogs: [
          MealLogRecord(
            id: 1,
            petId: 1,
            fedAt: now,
            foodName: 'Kibble',
            grams: 120,
            mealType: MealType.breakfast,
          ),
        ],
        walkLogs: [
          WalkLogRecord(
            id: 1,
            petId: 1,
            startedAt: now,
            durationMinutes: 30,
            distanceKm: 2,
            intensity: WalkIntensity.moderate,
          ),
        ],
      ),
    );
  }

  test('v2 backup round-trips care data and extended fields', () {
    final encoded = BackupSerializer.encode(sampleBackup());
    final decodedJson = jsonDecode(encoded) as Map<String, dynamic>;
    expect(decodedJson['schemaVersion'], 2);

    final restored = BackupSerializer.decodeAndValidate(encoded);
    expect(restored.schemaVersion, 2);
    expect(restored.pets.single.targetWeightKg, 9);
    expect(restored.weights.single.bodyConditionScore, 6);
    expect(restored.vetRecords.single.batchNumber, 'B123');
    expect(restored.vetRecords.single.cost, 800);
    expect(restored.preferences.digestEnabled, isTrue);
    expect(restored.preferences.digestHour, 7);
    expect(restored.preferences.monthlyBudget, 5000);
    expect(restored.preferences.reduceMotion, isTrue);
    expect(restored.care.medicationPlans.single.name, 'Apoquel');
    expect(restored.care.medicationDoses.single.doseMg, 5);
    expect(restored.care.mealLogs.single.grams, 120);
    expect(restored.care.walkLogs.single.distanceKm, 2);
  });

  test('v1 backup still imports with empty care data', () {
    final v1 = jsonEncode({
      'app': 'pawlog',
      'schemaVersion': 1,
      'exportedAt': now.toIso8601String(),
      'preferences': {
        'themeMode': 'system',
        'weightUnit': 'kg',
        'notificationsEnabled': false,
        'onboardingCompleted': true,
      },
      'pets': [
        {
          'id': 1,
          'name': 'Milo',
          'species': 'dog',
          'sex': 'unknown',
          'isArchived': false,
          'createdAt': now.toIso8601String(),
          'updatedAt': now.toIso8601String(),
        },
      ],
      'schedules': [],
      'logs': [],
      'weights': [],
      'vetRecords': [],
    });
    final restored = BackupSerializer.decodeAndValidate(v1);
    expect(restored.pets.single.name, 'Milo');
    expect(restored.care.totalRows, 0);
    expect(restored.preferences.currencyCode, 'INR');
  });

  test('future schema versions are rejected', () {
    final encoded = BackupSerializer.encode(sampleBackup())
        .replaceFirst('"schemaVersion": 2', '"schemaVersion": 99');
    expect(
      () => BackupSerializer.decodeAndValidate(encoded),
      throwsA(isA<BackupValidationException>()),
    );
  });

  test('care rows with unknown pet foreign keys are rejected', () {
    final map = jsonDecode(BackupSerializer.encode(sampleBackup()))
        as Map<String, dynamic>;
    (map['mealLogs'] as List).first['petId'] = 999;
    expect(
      () => BackupSerializer.decodeAndValidate(jsonEncode(map)),
      throwsA(isA<BackupValidationException>()),
    );
  });

  test('care rows with invalid enum keys are rejected', () {
    final map = jsonDecode(BackupSerializer.encode(sampleBackup()))
        as Map<String, dynamic>;
    (map['walkLogs'] as List).first['intensity'] = 'turbo';
    expect(
      () => BackupSerializer.decodeAndValidate(jsonEncode(map)),
      throwsA(isA<BackupValidationException>()),
    );
  });

  test('repository export/import restores care data end to end', () async {
    final db = PawLogDatabase.inMemory();
    addTearDown(db.close);
    final repository = PawLogRepository(db, clock: () => now);
    final care = CareRepository(db, clock: () => now);
    final petId = await repository.createPet(
      const PetDraft(name: 'Milo', species: PetSpecies.dog, weightKg: 10),
    );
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
    final exported = await repository.exportBackupJson();

    await repository.clearAllData();
    expect((await care.snapshot()).totalRows, 0);
    expect(await repository.getAllPets(), isEmpty);

    await repository.importBackupJson(exported);
    expect((await repository.getAllPets()).single.name, 'Milo');
    expect((await care.watchMealLogs().first).single.foodName, 'Kibble');
  });
}
