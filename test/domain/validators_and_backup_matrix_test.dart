import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/backup_serializer.dart';
import 'package:pawlog/domain/logic/date_utils.dart';
import 'package:pawlog/domain/logic/validators.dart';
import 'package:pawlog/domain/models/app_preferences.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/pet_sex.dart';
import 'package:pawlog/domain/models/species.dart';

void main() {
  final now = DateTime(2026, 12, 25, 9, 0);

  group('All-enum backup round-trip matrix', () {
    for (final species in PetSpecies.values) {
      test('backup preserves species ${species.storageKey}', () {
        final backup = PawLogBackup(
          exportedAt: now,
          preferences: const UserPreferences(),
          pets: [
            PetRecord(
              id: 1,
              name: 'Companion',
              species: species,
              createdAt: now,
              updatedAt: now,
            ),
          ],
          schedules: const [],
          logs: const [],
          weights: const [],
          vetRecords: const [],
        );
        final decoded =
            BackupSerializer.decodeAndValidate(BackupSerializer.encode(backup));
        expect(decoded.pets.single.species, species);
      });
    }

    for (final sex in PetSex.values) {
      test('backup preserves sex ${sex.storageKey}', () {
        final backup = PawLogBackup(
          exportedAt: now,
          preferences: const UserPreferences(),
          pets: [
            PetRecord(
              id: 1,
              name: 'Companion',
              species: PetSpecies.other,
              sex: sex,
              createdAt: now,
              updatedAt: now,
            ),
          ],
          schedules: const [],
          logs: const [],
          weights: const [],
          vetRecords: const [],
        );
        final decoded =
            BackupSerializer.decodeAndValidate(BackupSerializer.encode(backup));
        expect(decoded.pets.single.sex, sex);
      });
    }

    for (final careType in CareType.values) {
      test('backup preserves careType ${careType.storageKey} in schedule and log', () {
        final backup = PawLogBackup(
          exportedAt: now,
          preferences: const UserPreferences(),
          pets: [
            PetRecord(
              id: 1,
              name: 'Companion',
              species: PetSpecies.dog,
              createdAt: now,
              updatedAt: now,
            ),
          ],
          schedules: [
            CareScheduleRecord(
              id: 1,
              petId: 1,
              careType: careType,
              intervalDays: careType.defaultIntervalDays,
              startDate: now,
              nextDueAt: PawDateUtils.addDays(now, careType.defaultIntervalDays),
            ),
          ],
          logs: [
            CareLogRecord(
              id: 1,
              petId: 1,
              scheduleId: 1,
              careType: careType,
              performedAt: now,
              previousDueAt: now,
            ),
          ],
          weights: const [],
          vetRecords: const [],
        );
        final decoded =
            BackupSerializer.decodeAndValidate(BackupSerializer.encode(backup));
        expect(decoded.schedules.single.careType, careType);
        expect(decoded.logs.single.careType, careType);
      });
    }

    for (final theme in AppThemeChoice.values) {
      for (final unit in WeightUnit.values) {
        test('backup preserves prefs ${theme.storageKey}/${unit.storageKey}', () {
          final backup = PawLogBackup(
            exportedAt: now,
            preferences: UserPreferences(
              themeMode: theme,
              weightUnit: unit,
              notificationsEnabled: true,
              onboardingCompleted: true,
            ),
            pets: const [],
            schedules: const [],
            logs: const [],
            weights: const [],
            vetRecords: const [],
          );
          final decoded =
              BackupSerializer.decodeAndValidate(BackupSerializer.encode(backup));
          expect(decoded.preferences.themeMode, theme);
          expect(decoded.preferences.weightUnit, unit);
        });
      }
    }
  });

  group('Backup missing top-level section matrix', () {
    for (final key in [
      'app',
      'schemaVersion',
      'exportedAt',
      'pets',
      'schedules',
      'logs',
      'weights',
      'vetRecords',
    ]) {
      test('rejects backup missing "$key"', () {
        final base = jsonDecode(
          BackupSerializer.encode(
            PawLogBackup(
              exportedAt: now,
              preferences: const UserPreferences(),
              pets: const [],
              schedules: const [],
              logs: const [],
              weights: const [],
              vetRecords: const [],
            ),
          ),
        ) as Map<String, dynamic>;
        base.remove(key);
        expect(
          () => BackupSerializer.decodeAndValidate(jsonEncode(base)),
          throwsA(isA<BackupValidationException>()),
        );
      });
    }
  });

  group('Validator boundary matrix', () {
    for (final len in [0, 1, 20, 40, 80, 81]) {
      test('petName length $len', () {
        final res = PawValidators.petName('a' * len);
        if (len >= 1 && len <= 80) {
          expect(res, isNull);
        } else {
          expect(res, isNotNull);
        }
      });
    }

    for (final len in [0, 1, 60, 61]) {
      test('scheduleLabel length $len', () {
        final res = PawValidators.scheduleLabel('a' * len);
        expect(len <= 60 ? res == null : res != null, isTrue);
      });
    }

    for (final len in [0, 1, 500, 1000, 1001]) {
      test('notes length $len', () {
        final res = PawValidators.notes('a' * len);
        expect(len <= 1000 ? res == null : res != null, isTrue);
      });
    }

    for (final interval in [-10, 0, 1, 7, 30, 365, 3650, 3651]) {
      test('intervalDays value $interval', () {
        final res = PawValidators.intervalDays('$interval');
        expect(interval >= 1 && interval <= 3650 ? res == null : res != null, isTrue);
      });
    }
  });

  group('Age calculation edge cases across months & leap days', () {
    final reference = DateTime(2026, 3, 1);
    final cases = [
      (DateTime(2026, 3, 1), '0 days'),
      (DateTime(2026, 2, 28), '1 day'),
      (DateTime(2026, 2, 15), '2 wks'),
      (DateTime(2026, 2, 1), '1 mo'),
      (DateTime(2025, 11, 1), '4 mos'),
      (DateTime(2025, 3, 1), '1 yr'),
      (DateTime(2024, 9, 1), '1y 6m'),
      (DateTime(2024, 2, 29), '2 yrs'),
      (DateTime(2020, 3, 1), '6 yrs'),
    ];
    for (final (dob, expected) in cases) {
      test('DOB ${dob.toIso8601String().substring(0, 10)} -> "$expected"', () {
        expect(PawDateUtils.formatAge(dob, now: reference), expected);
      });
    }
  });

  group('Weight conversion table matrix', () {
    final pairs = [
      (0.5, 1.1023),
      (1.0, 2.2046),
      (2.5, 5.5116),
      (4.0, 8.8185),
      (10.0, 22.0462),
      (25.0, 55.1156),
      (45.359237, 100.0),
    ];
    for (final (kg, lb) in pairs) {
      test('$kg kg ~= $lb lb', () {
        expect(WeightUnit.kgToLb(kg), closeTo(lb, 1e-3));
        expect(WeightUnit.lbToKg(lb), closeTo(kg, 1e-3));
      });
    }
  });
}
