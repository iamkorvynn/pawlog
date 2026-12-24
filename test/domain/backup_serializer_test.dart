import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/backup_serializer.dart';
import 'package:pawlog/domain/models/app_preferences.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/pet_sex.dart';
import 'package:pawlog/domain/models/species.dart';

PawLogBackup _validBackup() {
  final now = DateTime(2026, 12, 25, 10, 0);
  return PawLogBackup(
    exportedAt: now,
    preferences: const UserPreferences(
      themeMode: AppThemeChoice.dark,
      weightUnit: WeightUnit.lb,
      notificationsEnabled: true,
      onboardingCompleted: true,
    ),
    pets: [
      PetRecord(
        id: 1,
        name: 'Scout',
        species: PetSpecies.dog,
        breed: 'Labrador',
        sex: PetSex.male,
        dateOfBirth: DateTime(2022, 4, 10),
        weightKg: 28.4,
        microchip: '985-112-001',
        notes: 'Loves swimming',
        createdAt: now,
        updatedAt: now,
      ),
    ],
    schedules: [
      CareScheduleRecord(
        id: 10,
        petId: 1,
        careType: CareType.feeding,
        label: 'Morning meal',
        intervalDays: 1,
        startDate: DateTime(2026, 12, 1),
        nextDueAt: DateTime(2026, 12, 26),
      ),
    ],
    logs: [
      CareLogRecord(
        id: 100,
        petId: 1,
        scheduleId: 10,
        careType: CareType.feeding,
        label: 'Morning meal',
        performedAt: now,
        previousDueAt: DateTime(2026, 12, 25),
      ),
    ],
    weights: [
      WeightEntryRecord(
        id: 200,
        petId: 1,
        recordedAt: now,
        weightKg: 28.4,
        notes: 'Clinic scale',
      ),
    ],
    vetRecords: [
      VetRecord(
        id: 300,
        petId: 1,
        title: 'Annual checkup',
        date: DateTime(2026, 12, 1),
        nextDueDate: DateTime(2027, 12, 1),
        clinic: 'Bay Vet',
        isVaccine: false,
      ),
    ],
  );
}

Map<String, dynamic> _asMap() =>
    jsonDecode(BackupSerializer.encode(_validBackup())) as Map<String, dynamic>;

void main() {
  test('round-trips a full backup cleanly', () {
    final jsonText = BackupSerializer.encode(_validBackup());
    final decoded = BackupSerializer.decodeAndValidate(jsonText);

    expect(decoded.schemaVersion, 1);
    expect(decoded.preferences.themeMode, AppThemeChoice.dark);
    expect(decoded.preferences.weightUnit, WeightUnit.lb);
    expect(decoded.preferences.notificationsEnabled, isTrue);
    expect(decoded.pets.single.name, 'Scout');
    expect(decoded.schedules.single.label, 'Morning meal');
    expect(decoded.logs.single.scheduleId, 10);
    expect(decoded.weights.single.weightKg, 28.4);
    expect(decoded.vetRecords.single.clinic, 'Bay Vet');
  });

  test('rejects empty, invalid JSON, and non-object root', () {
    expect(() => BackupSerializer.decodeAndValidate('  '), throwsA(isA<BackupValidationException>()));
    expect(() => BackupSerializer.decodeAndValidate('{oops'), throwsA(isA<BackupValidationException>()));
    expect(() => BackupSerializer.decodeAndValidate('[1,2,3]'), throwsA(isA<BackupValidationException>()));
  });

  test('rejects wrong app identifier and unsupported schemaVersion', () {
    final m = _asMap()..['app'] = 'leaflog';
    expect(
      () => BackupSerializer.decodeAndValidate(jsonEncode(m)),
      throwsA(isA<BackupValidationException>()),
    );

    final m2 = _asMap()..['schemaVersion'] = 99;
    expect(
      () => BackupSerializer.decodeAndValidate(jsonEncode(m2)),
      throwsA(isA<BackupValidationException>()),
    );
  });

  test('rejects dangling foreign keys in schedules, logs, weights, and vetRecords', () {
    final badSched = _asMap();
    (badSched['schedules'] as List)[0]['petId'] = 999;
    expect(
      () => BackupSerializer.decodeAndValidate(jsonEncode(badSched)),
      throwsA(isA<BackupValidationException>()),
    );

    final badLogSched = _asMap();
    (badLogSched['logs'] as List)[0]['scheduleId'] = 999;
    expect(
      () => BackupSerializer.decodeAndValidate(jsonEncode(badLogSched)),
      throwsA(isA<BackupValidationException>()),
    );

    final badWeight = _asMap();
    (badWeight['weights'] as List)[0]['petId'] = 999;
    expect(
      () => BackupSerializer.decodeAndValidate(jsonEncode(badWeight)),
      throwsA(isA<BackupValidationException>()),
    );

    final badVet = _asMap();
    (badVet['vetRecords'] as List)[0]['petId'] = 999;
    expect(
      () => BackupSerializer.decodeAndValidate(jsonEncode(badVet)),
      throwsA(isA<BackupValidationException>()),
    );
  });

  test('rejects duplicate IDs, invalid enums, invalid weights, and bad vet dates', () {
    final dupPet = _asMap();
    final pets = dupPet['pets'] as List;
    pets.add(Map<String, dynamic>.from(pets.first as Map));
    expect(
      () => BackupSerializer.decodeAndValidate(jsonEncode(dupPet)),
      throwsA(isA<BackupValidationException>()),
    );

    final badSpecies = _asMap();
    (badSpecies['pets'] as List)[0]['species'] = 'unicorn';
    expect(
      () => BackupSerializer.decodeAndValidate(jsonEncode(badSpecies)),
      throwsA(isA<BackupValidationException>()),
    );

    final badWeight = _asMap();
    (badWeight['weights'] as List)[0]['weightKg'] = -3;
    expect(
      () => BackupSerializer.decodeAndValidate(jsonEncode(badWeight)),
      throwsA(isA<BackupValidationException>()),
    );

    final badVetDates = _asMap();
    (badVetDates['vetRecords'] as List)[0]['nextDueDate'] = '2020-01-01T00:00:00.000';
    expect(
      () => BackupSerializer.decodeAndValidate(jsonEncode(badVetDates)),
      throwsA(isA<BackupValidationException>()),
    );

    final badPref = _asMap();
    (badPref['preferences'] as Map)['weightUnit'] = 'stone';
    expect(
      () => BackupSerializer.decodeAndValidate(jsonEncode(badPref)),
      throwsA(isA<BackupValidationException>()),
    );
  });
}
