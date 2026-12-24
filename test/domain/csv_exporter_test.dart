import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/csv_exporter.dart';
import 'package:pawlog/domain/logic/export_filename.dart';
import 'package:pawlog/domain/models/export_bundle.dart';
import 'package:pawlog/domain/models/feeding.dart';
import 'package:pawlog/domain/models/medication.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/pet_sex.dart';
import 'package:pawlog/domain/models/species.dart';
import 'package:pawlog/domain/models/vet_visit.dart';
import 'package:pawlog/domain/models/walk.dart';

void main() {
  final createdAt = DateTime.utc(2026, 1, 10, 9, 0);
  final updatedAt = DateTime.utc(2026, 2, 12, 15, 30);
  const petNames = {1: 'Milo', 2: 'Bella, "the Great"'};
  const planNames = {10: 'Carprofen'};

  group('CsvExporter.petsCsv', () {
    test('emits header only when pet list is empty', () {
      expect(
        CsvExporter.petsCsv(const []),
        'ID,Name,Species,Breed,Sex,Date of Birth,Weight (kg),Microchip,'
        'Archived,Notes,Created At,Updated At\r\n',
      );
    });

    test('exports all pet fields with formatted values', () {
      final csv = CsvExporter.petsCsv([
        PetRecord(
          id: 1,
          name: 'Milo',
          species: PetSpecies.dog,
          breed: 'Beagle',
          sex: PetSex.male,
          dateOfBirth: DateTime(2021, 6, 15),
          weightKg: 11.500,
          microchip: '985112000123456',
          notes: 'Loves treats, "peanut butter"\nGentle',
          isArchived: false,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
      ]);
      expect(
        csv,
        'ID,Name,Species,Breed,Sex,Date of Birth,Weight (kg),Microchip,'
        'Archived,Notes,Created At,Updated At\r\n'
        '1,Milo,Dog,Beagle,Male,2021-06-15,11.5,985112000123456,no,'
        '"Loves treats, ""peanut butter""\nGentle",'
        '2026-01-10T09:00:00.000Z,2026-02-12T15:30:00.000Z\r\n',
      );
    });

    test('sorts case-insensitively by name then by id without mutating input',
        () {
      final pets = [
        PetRecord(
          id: 3,
          name: 'zoe',
          species: PetSpecies.cat,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        PetRecord(
          id: 2,
          name: 'Bella',
          species: PetSpecies.dog,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        PetRecord(
          id: 1,
          name: 'bella',
          species: PetSpecies.dog,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
      ];
      final lines = CsvExporter.petsCsv(pets).trimRight().split('\r\n');
      expect(lines.length, 4);
      expect(lines[1], startsWith('1,bella,'));
      expect(lines[2], startsWith('2,Bella,'));
      expect(lines[3], startsWith('3,zoe,'));
      expect(pets.first.id, 3);
    });
  });

  group('CsvExporter.careLogsCsv', () {
    test('emits header only when empty', () {
      expect(
        CsvExporter.careLogsCsv(const [], petNames),
        'ID,Pet,Schedule ID,Care Type,Label,Performed At,Skipped,Notes\r\n',
      );
    });

    test('exports care log rows and handles missing pet name', () {
      final csv = CsvExporter.careLogsCsv([
        CareLogRecord(
          id: 5,
          petId: 2,
          scheduleId: 7,
          careType: CareType.grooming,
          label: 'Nail trim',
          performedAt: DateTime.utc(2026, 3, 2, 10, 0),
          wasSkipped: true,
          notes: 'Rescheduled',
        ),
        CareLogRecord(
          id: 4,
          petId: 99,
          careType: CareType.feeding,
          performedAt: DateTime.utc(2026, 3, 1, 8, 0),
        ),
      ], petNames);
      expect(
        csv,
        'ID,Pet,Schedule ID,Care Type,Label,Performed At,Skipped,Notes\r\n'
        '4,,,Feeding,,2026-03-01T08:00:00.000Z,no,\r\n'
        '5,"Bella, ""the Great""",7,Grooming,Nail trim,'
        '2026-03-02T10:00:00.000Z,yes,Rescheduled\r\n',
      );
    });

    test('sorts chronologically by performedAt then by id', () {
      final logs = [
        CareLogRecord(
          id: 2,
          petId: 1,
          careType: CareType.walk,
          performedAt: DateTime.utc(2026, 3, 5, 12, 0),
        ),
        CareLogRecord(
          id: 1,
          petId: 1,
          careType: CareType.walk,
          performedAt: DateTime.utc(2026, 3, 5, 12, 0),
        ),
        CareLogRecord(
          id: 3,
          petId: 1,
          careType: CareType.feeding,
          performedAt: DateTime.utc(2026, 3, 4, 8, 0),
        ),
      ];
      final lines =
          CsvExporter.careLogsCsv(logs, petNames).trimRight().split('\r\n');
      expect(lines[1], startsWith('3,'));
      expect(lines[2], startsWith('1,'));
      expect(lines[3], startsWith('2,'));
    });
  });

  group('CsvExporter.weightsCsv', () {
    test('emits header only when empty', () {
      expect(
        CsvExporter.weightsCsv(const [], petNames),
        'ID,Pet,Recorded At,Weight (kg),Notes\r\n',
      );
    });

    test('exports rows sorted by recordedAt with trimmed weight decimals', () {
      final csv = CsvExporter.weightsCsv([
        WeightEntryRecord(
          id: 2,
          petId: 1,
          recordedAt: DateTime.utc(2026, 4, 10, 9, 0),
          weightKg: 12.0,
          notes: 'Healthy',
        ),
        WeightEntryRecord(
          id: 1,
          petId: 1,
          recordedAt: DateTime.utc(2026, 4, 1, 9, 0),
          weightKg: 11.750,
        ),
      ], petNames);
      expect(
        csv,
        'ID,Pet,Recorded At,Weight (kg),Notes\r\n'
        '1,Milo,2026-04-01T09:00:00.000Z,11.75,\r\n'
        '2,Milo,2026-04-10T09:00:00.000Z,12,Healthy\r\n',
      );
    });
  });

  group('CsvExporter.vetRecordsCsv', () {
    test('emits header only when empty', () {
      expect(
        CsvExporter.vetRecordsCsv(const [], petNames),
        'ID,Pet,Title,Date,Next Due Date,Clinic,Vaccine,Notes\r\n',
      );
    });

    test('exports vet and vaccine fields with ISO dates', () {
      final csv = CsvExporter.vetRecordsCsv([
        VetRecord(
          id: 1,
          petId: 1,
          title: 'Rabies',
          date: DateTime(2026, 5, 10),
          nextDueDate: DateTime(2027, 5, 10),
          clinic: 'Greenwood Vet',
          isVaccine: true,
          notes: 'Left shoulder',
        ),
      ], petNames);
      expect(
        csv,
        'ID,Pet,Title,Date,Next Due Date,Clinic,Vaccine,Notes\r\n'
        '1,Milo,Rabies,2026-05-10,2027-05-10,Greenwood Vet,yes,Left shoulder\r\n',
      );
    });

    test('sorts by date then title case-insensitively then id', () {
      final records = [
        VetRecord(id: 3, petId: 1, title: 'Checkup', date: DateTime(2026, 5, 1)),
        VetRecord(id: 2, petId: 1, title: 'annual', date: DateTime(2026, 5, 1)),
        VetRecord(id: 1, petId: 1, title: 'Annual', date: DateTime(2026, 5, 1)),
        VetRecord(id: 4, petId: 1, title: 'X-ray', date: DateTime(2026, 4, 20)),
      ];
      final lines = CsvExporter.vetRecordsCsv(records, petNames)
          .trimRight()
          .split('\r\n');
      expect(lines[1], startsWith('4,'));
      expect(lines[2], startsWith('1,'));
      expect(lines[3], startsWith('2,'));
      expect(lines[4], startsWith('3,'));
    });
  });

  group('CsvExporter.medicationDosesCsv', () {
    test('emits header only when empty', () {
      expect(
        CsvExporter.medicationDosesCsv(const [], petNames, planNames),
        'ID,Pet,Medication Plan,Given At,Dose (mg),Volume (ml),Status,Notes\r\n',
      );
    });

    test('exports dose fields, status label, and missing plan fallback', () {
      final csv = CsvExporter.medicationDosesCsv(
        [
          MedicationDoseRecord(
            id: 2,
            planId: 10,
            petId: 1,
            givenAt: DateTime.utc(2026, 6, 2, 20, 0),
            doseMg: 25.0,
            volumeMl: 0.50,
            status: DoseStatus.given,
            notes: 'With dinner',
          ),
          MedicationDoseRecord(
            id: 1,
            planId: 99,
            petId: 1,
            givenAt: DateTime.utc(2026, 6, 1, 8, 0),
            doseMg: 12.5,
            status: DoseStatus.skipped,
          ),
        ],
        petNames,
        planNames,
      );
      expect(
        csv,
        'ID,Pet,Medication Plan,Given At,Dose (mg),Volume (ml),Status,Notes\r\n'
        '1,Milo,,2026-06-01T08:00:00.000Z,12.5,,Skipped,\r\n'
        '2,Milo,Carprofen,2026-06-02T20:00:00.000Z,25,0.5,Given,With dinner\r\n',
      );
    });

    test('sorts chronologically by givenAt', () {
      final lines = CsvExporter.medicationDosesCsv(
        [
          MedicationDoseRecord(
            id: 2,
            planId: 10,
            petId: 1,
            givenAt: DateTime.utc(2026, 6, 3, 8, 0),
            doseMg: 25,
          ),
          MedicationDoseRecord(
            id: 1,
            planId: 10,
            petId: 1,
            givenAt: DateTime.utc(2026, 6, 1, 8, 0),
            doseMg: 25,
          ),
        ],
        petNames,
        planNames,
      ).trimRight().split('\r\n');
      expect(lines[1], startsWith('1,'));
      expect(lines[2], startsWith('2,'));
    });
  });

  group('CsvExporter.mealsCsv', () {
    test('emits header only when empty', () {
      expect(
        CsvExporter.mealsCsv(const [], petNames),
        'ID,Pet,Fed At,Meal Type,Food,Grams,kcal per 100g,Calories (kcal),'
        'Notes\r\n',
      );
    });

    test('exports computed calories and handles unset kcal density', () {
      final csv = CsvExporter.mealsCsv([
        MealLogRecord(
          id: 2,
          petId: 1,
          fedAt: DateTime.utc(2026, 7, 1, 18, 0),
          mealType: MealType.dinner,
          foodName: 'Chicken kibble',
          grams: 150.0,
          kcalPer100g: 360.0,
          notes: 'Ate quickly',
        ),
        MealLogRecord(
          id: 1,
          petId: 1,
          fedAt: DateTime.utc(2026, 7, 1, 7, 30),
          mealType: MealType.breakfast,
          foodName: 'Wet food',
          grams: 85.0,
        ),
      ], petNames);
      expect(
        csv,
        'ID,Pet,Fed At,Meal Type,Food,Grams,kcal per 100g,Calories (kcal),'
        'Notes\r\n'
        '1,Milo,2026-07-01T07:30:00.000Z,Breakfast,Wet food,85,,,\r\n'
        '2,Milo,2026-07-01T18:00:00.000Z,Dinner,Chicken kibble,150,360,540,'
        'Ate quickly\r\n',
      );
    });
  });

  group('CsvExporter.walksCsv', () {
    test('emits header only when empty', () {
      expect(
        CsvExporter.walksCsv(const [], petNames),
        'ID,Pet,Started At,Duration (min),Distance (km),Intensity,'
        'Route Notes,Notes\r\n',
      );
    });

    test('exports walk fields sorted chronologically by startedAt', () {
      final csv = CsvExporter.walksCsv([
        WalkLogRecord(
          id: 2,
          petId: 1,
          startedAt: DateTime.utc(2026, 8, 2, 17, 0),
          durationMinutes: 45,
          distanceKm: 3.50,
          intensity: WalkIntensity.brisk,
          routeNotes: 'River trail',
          notes: 'Saw squirrels',
        ),
        WalkLogRecord(
          id: 1,
          petId: 1,
          startedAt: DateTime.utc(2026, 8, 1, 7, 0),
          durationMinutes: 20,
          distanceKm: 1.2,
          intensity: WalkIntensity.gentle,
        ),
      ], petNames);
      expect(
        csv,
        'ID,Pet,Started At,Duration (min),Distance (km),Intensity,'
        'Route Notes,Notes\r\n'
        '1,Milo,2026-08-01T07:00:00.000Z,20,1.2,Gentle,,\r\n'
        '2,Milo,2026-08-02T17:00:00.000Z,45,3.5,Brisk,River trail,'
        'Saw squirrels\r\n',
      );
    });
  });

  group('CsvExporter.costsCsv', () {
    test('emits header only when empty', () {
      expect(
        CsvExporter.costsCsv(const [], petNames),
        'ID,Pet,Spent At,Category,Amount,Notes\r\n',
      );
    });

    test('exports cost entries sorted by spentAt with trimmed amounts', () {
      final csv = CsvExporter.costsCsv([
        CostEntryRecord(
          id: 2,
          petId: 1,
          category: 'Vet',
          amount: 120.50,
          spentAt: DateTime(2026, 9, 15),
          notes: 'Annual check',
        ),
        CostEntryRecord(
          id: 1,
          petId: 1,
          category: 'Food',
          amount: 45.0,
          spentAt: DateTime(2026, 9, 1),
        ),
      ], petNames);
      expect(
        csv,
        'ID,Pet,Spent At,Category,Amount,Notes\r\n'
        '1,Milo,2026-09-01,Food,45,\r\n'
        '2,Milo,2026-09-15,Vet,120.5,Annual check\r\n',
      );
    });
  });

  group('ExportFilename', () {
    test('forTable formats pawlog-<table>-YYYYMMDD.csv with zero padding', () {
      expect(
        ExportFilename.forTable('pets', DateTime(2026, 3, 7)),
        'pawlog-pets-20260307.csv',
      );
    });

    test('forTable sanitizes table name', () {
      expect(
        ExportFilename.forTable('Care Logs', DateTime(2026, 12, 26)),
        'pawlog-care-logs-20261226.csv',
      );
    });

    test('backupFilename formats pawlog-backup-YYYYMMDD-HHmm.json', () {
      expect(
        ExportFilename.backupFilename(DateTime(2026, 1, 5, 8, 4)),
        'pawlog-backup-20260105-0804.json',
      );
    });

    test('sanitize keeps safe lowercase characters and underscores', () {
      expect(ExportFilename.sanitize('care_logs-2026'), 'care_logs-2026');
    });

    test('sanitize replaces spaces and unsafe characters with hyphens', () {
      expect(
        ExportFilename.sanitize('My/Weird:File*Name?'),
        'my-weird-file-name',
      );
    });

    test('sanitize strips path traversal and trims edge separators', () {
      expect(ExportFilename.sanitize('../secret__'), 'secret');
      expect(ExportFilename.sanitize('  --hello--  '), 'hello');
    });

    test('sanitize falls back to export when empty or non-ASCII only', () {
      expect(ExportFilename.sanitize(''), 'export');
      expect(ExportFilename.sanitize('///'), 'export');
      expect(ExportFilename.sanitize('犬の記録'), 'export');
    });
  });

  group('ExportFormat', () {
    test('exposes label, storageKey, and extension', () {
      expect(ExportFormat.csv.label, 'CSV');
      expect(ExportFormat.csv.storageKey, 'csv');
      expect(ExportFormat.csv.extension, 'csv');
      expect(ExportFormat.json.label, 'JSON');
      expect(ExportFormat.json.storageKey, 'json');
      expect(ExportFormat.json.extension, 'json');
    });

    test('fromStorageKey parses known keys and defaults to csv', () {
      expect(ExportFormat.fromStorageKey('csv'), ExportFormat.csv);
      expect(ExportFormat.fromStorageKey('json'), ExportFormat.json);
      expect(ExportFormat.fromStorageKey('xml'), ExportFormat.csv);
      expect(ExportFormat.fromStorageKey(null), ExportFormat.csv);
    });

    test('tryParseStrict accepts exact storage keys only', () {
      expect(ExportFormat.tryParseStrict('csv'), ExportFormat.csv);
      expect(ExportFormat.tryParseStrict('json'), ExportFormat.json);
      expect(ExportFormat.tryParseStrict('CSV'), isNull);
      expect(ExportFormat.tryParseStrict('yaml'), isNull);
      expect(ExportFormat.tryParseStrict(42), isNull);
      expect(ExportFormat.tryParseStrict(null), isNull);
    });
  });

  group('ExportFile & ExportBundle', () {
    test('sizeBytes returns UTF-8 length including multibyte characters', () {
      const ascii = ExportFile(
        name: 'a.csv',
        content: 'ID,Name\r\n',
        format: ExportFormat.csv,
        rowCount: 0,
      );
      const unicode = ExportFile(
        name: 'u.csv',
        content: '🐾',
        format: ExportFormat.csv,
        rowCount: 1,
      );
      const empty = ExportFile(
        name: 'e.csv',
        content: '',
        format: ExportFormat.csv,
        rowCount: 0,
      );
      expect(ascii.sizeBytes, 9);
      expect(unicode.sizeBytes, utf8.encode('🐾').length);
      expect(unicode.sizeBytes, greaterThan(unicode.content.length));
      expect(empty.sizeBytes, 0);
    });

    test('empty bundle aggregates zeros and empty fileNames', () {
      final bundle = ExportBundle(
        generatedAt: DateTime.utc(2026, 12, 26),
        files: const [],
      );
      expect(bundle.totalRows, 0);
      expect(bundle.totalBytes, 0);
      expect(bundle.fileNames, isEmpty);
    });

    test('populated bundle sums totalRows, totalBytes, and lists fileNames',
        () {
      const f1 = ExportFile(
        name: 'pawlog-pets-20261226.csv',
        content: 'ID\r\n1\r\n',
        format: ExportFormat.csv,
        rowCount: 1,
      );
      const f2 = ExportFile(
        name: 'pawlog-backup-20261226-1800.json',
        content: '{"ok":true}',
        format: ExportFormat.json,
        rowCount: 3,
      );
      final bundle = ExportBundle(
        generatedAt: DateTime.utc(2026, 12, 26, 18, 0),
        files: const [f1, f2],
      );
      expect(bundle.totalRows, 4);
      expect(bundle.totalBytes, f1.sizeBytes + f2.sizeBytes);
      expect(bundle.fileNames, [
        'pawlog-pets-20261226.csv',
        'pawlog-backup-20261226-1800.json',
      ]);
    });
  });

  group('ExportOptions', () {
    test('const defaults enable all thirteen tables', () {
      const opts = ExportOptions();
      expect(opts.includePets, isTrue);
      expect(opts.includeCareLogs, isTrue);
      expect(opts.includeWeights, isTrue);
      expect(opts.includeVetRecords, isTrue);
      expect(opts.includeMedications, isTrue);
      expect(opts.includeMeals, isTrue);
      expect(opts.includeWalks, isTrue);
      expect(opts.includeCosts, isTrue);
      expect(opts.includeGrooming, isTrue);
      expect(opts.includeTraining, isTrue);
      expect(opts.includeSymptoms, isTrue);
      expect(opts.includeDocuments, isTrue);
      expect(opts.includeVetAppointments, isTrue);
      expect(opts.selectedCount, 13);
    });

    test('copyWith updates only requested fields and recalculates selectedCount',
        () {
      const base = ExportOptions();
      final updated = base.copyWith(
        includeMeals: false,
        includeWalks: false,
        includeCosts: false,
      );
      expect(updated.includePets, isTrue);
      expect(updated.includeCareLogs, isTrue);
      expect(updated.includeWeights, isTrue);
      expect(updated.includeVetRecords, isTrue);
      expect(updated.includeMedications, isTrue);
      expect(updated.includeMeals, isFalse);
      expect(updated.includeWalks, isFalse);
      expect(updated.includeCosts, isFalse);
      expect(updated.selectedCount, 10);
    });

    test('selectedCount returns 0 when all tables are excluded', () {
      const none = ExportOptions(
        includePets: false,
        includeCareLogs: false,
        includeWeights: false,
        includeVetRecords: false,
        includeMedications: false,
        includeMeals: false,
        includeWalks: false,
        includeCosts: false,
        includeGrooming: false,
        includeTraining: false,
        includeSymptoms: false,
        includeDocuments: false,
        includeVetAppointments: false,
      );
      expect(none.selectedCount, 0);
    });
  });
}
