import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/csv_exporter.dart';
import 'package:pawlog/domain/models/export_bundle.dart';
import 'package:pawlog/domain/models/grooming.dart';
import 'package:pawlog/domain/models/health_diary.dart';
import 'package:pawlog/domain/models/pet_document.dart';
import 'package:pawlog/domain/models/training.dart';
import 'package:pawlog/domain/models/vet_visit.dart';

void main() {
  final now = DateTime(2026, 12, 26, 10);
  const names = {1: 'Milo'};

  test('grooming CSV has headers, pet name, and service label', () {
    final csv = CsvExporter.groomingCsv(
      [
        GroomingLogRecord(
          id: 1,
          petId: 1,
          groomedAt: now,
          service: GroomingService.bath,
          cost: 500,
          groomerName: 'Paws Spa',
        ),
      ],
      names,
    );
    expect(csv, contains('Service'));
    expect(csv, contains('Milo'));
    expect(csv, contains('Bath'));
    expect(csv, contains('Paws Spa'));
  });

  test('training CSV converts success rate to percent', () {
    final csv = CsvExporter.trainingCsv(
      [
        TrainingEntryRecord(
          id: 1,
          petId: 1,
          trainedAt: now,
          skill: 'Recall',
          category: TrainingCategory.recall,
          durationMinutes: 15,
          successRate: 0.8,
          isMilestone: true,
        ),
      ],
      names,
    );
    expect(csv, contains('Recall'));
    expect(csv, contains('80'));
    expect(csv, contains('yes'));
  });

  test('symptoms CSV includes severity and vet-contacted flag', () {
    final csv = CsvExporter.symptomsCsv(
      [
        SymptomEntryRecord(
          id: 1,
          petId: 1,
          observedAt: now,
          symptom: SymptomType.coughing,
          severity: Severity.moderate,
          vetContacted: true,
        ),
      ],
      names,
    );
    expect(csv, contains('Coughing'));
    expect(csv, contains('Moderate'));
    expect(csv, contains('yes'));
  });

  test('documents CSV includes category and reference', () {
    final csv = CsvExporter.documentsCsv(
      [
        PetDocumentRecord(
          id: 1,
          petId: 1,
          title: 'Insurance policy',
          category: DocumentCategory.insurance,
          referenceNumber: 'POL-1',
          createdAt: now,
          updatedAt: now,
        ),
      ],
      names,
    );
    expect(csv, contains('Insurance'));
    expect(csv, contains('POL-1'));
  });

  test('vet appointments CSV includes status and costs', () {
    final csv = CsvExporter.vetAppointmentsCsv(
      [
        VetAppointmentRecord(
          id: 1,
          petId: 1,
          title: 'Dental check',
          visitType: VetVisitType.dental,
          scheduledAt: now,
          estimatedCost: 2000,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      names,
    );
    expect(csv, contains('Dental'));
    expect(csv, contains('2000'));
    expect(csv, contains('Scheduled'));
  });

  test('empty care CSVs still emit headers', () {
    expect(CsvExporter.groomingCsv(const [], names), contains('Service'));
    expect(CsvExporter.trainingCsv(const [], names), contains('Skill'));
    expect(CsvExporter.symptomsCsv(const [], names), contains('Symptom'));
    expect(CsvExporter.documentsCsv(const [], names), contains('Category'));
    expect(
      CsvExporter.vetAppointmentsCsv(const [], names),
      contains('Visit Type'),
    );
  });

  test('export options count includes care tables', () {
    const options = ExportOptions();
    expect(options.selectedCount, 13);
    expect(options.copyWith(includeGrooming: false).selectedCount, 12);
  });
}
