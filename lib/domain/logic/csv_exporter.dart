import '../models/feeding.dart';
import '../models/medication.dart';
import '../models/pet_records.dart';
import '../models/vet_visit.dart';
import '../models/walk.dart';
import 'csv_writer.dart';

/// Converts PawLog domain records into RFC 4180 CSV documents.
///
/// Each method leaves the caller's list untouched, emits human-readable headers
/// even when the input list is empty, and sorts records deterministically by
/// date or name.
abstract final class CsvExporter {
  /// Exports [pets] sorted case-insensitively by name, then by ID.
  static String petsCsv(List<PetRecord> pets) {
    const headers = [
      'ID',
      'Name',
      'Species',
      'Breed',
      'Sex',
      'Date of Birth',
      'Weight (kg)',
      'Microchip',
      'Archived',
      'Notes',
      'Created At',
      'Updated At',
    ];
    final sorted = List<PetRecord>.of(pets)
      ..sort((a, b) {
        final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        if (byName != 0) return byName;
        return a.id.compareTo(b.id);
      });
    final rows = [
      for (final pet in sorted)
        <Object?>[
          pet.id,
          pet.name,
          pet.species.label,
          pet.breed,
          pet.sex.label,
          CsvWriter.formatDate(pet.dateOfBirth),
          CsvWriter.formatNumber(pet.weightKg),
          pet.microchip,
          CsvWriter.boolText(pet.isArchived),
          pet.notes,
          CsvWriter.formatDateTime(pet.createdAt),
          CsvWriter.formatDateTime(pet.updatedAt),
        ],
    ];
    return CsvWriter.document(headers: headers, rows: rows);
  }

  /// Exports [logs] sorted chronologically by `performedAt`, then by ID.
  static String careLogsCsv(
    List<CareLogRecord> logs,
    Map<int, String> petNameById,
  ) {
    const headers = [
      'ID',
      'Pet',
      'Schedule ID',
      'Care Type',
      'Label',
      'Performed At',
      'Skipped',
      'Notes',
    ];
    final sorted = List<CareLogRecord>.of(logs)
      ..sort((a, b) {
        final byDate = a.performedAt.compareTo(b.performedAt);
        if (byDate != 0) return byDate;
        return a.id.compareTo(b.id);
      });
    final rows = [
      for (final log in sorted)
        <Object?>[
          log.id,
          _lookupName(petNameById, log.petId),
          log.scheduleId,
          log.careType.label,
          log.label,
          CsvWriter.formatDateTime(log.performedAt),
          CsvWriter.boolText(log.wasSkipped),
          log.notes,
        ],
    ];
    return CsvWriter.document(headers: headers, rows: rows);
  }

  /// Exports [weights] sorted chronologically by `recordedAt`, then by ID.
  static String weightsCsv(
    List<WeightEntryRecord> weights,
    Map<int, String> petNameById,
  ) {
    const headers = [
      'ID',
      'Pet',
      'Recorded At',
      'Weight (kg)',
      'Notes',
    ];
    final sorted = List<WeightEntryRecord>.of(weights)
      ..sort((a, b) {
        final byDate = a.recordedAt.compareTo(b.recordedAt);
        if (byDate != 0) return byDate;
        return a.id.compareTo(b.id);
      });
    final rows = [
      for (final entry in sorted)
        <Object?>[
          entry.id,
          _lookupName(petNameById, entry.petId),
          CsvWriter.formatDateTime(entry.recordedAt),
          CsvWriter.formatNumber(entry.weightKg),
          entry.notes,
        ],
    ];
    return CsvWriter.document(headers: headers, rows: rows);
  }

  /// Exports [records] sorted by `date`, then case-insensitively by title,
  /// then by ID.
  static String vetRecordsCsv(
    List<VetRecord> records,
    Map<int, String> petNameById,
  ) {
    const headers = [
      'ID',
      'Pet',
      'Title',
      'Date',
      'Next Due Date',
      'Clinic',
      'Vaccine',
      'Notes',
    ];
    final sorted = List<VetRecord>.of(records)
      ..sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        if (byDate != 0) return byDate;
        final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
        if (byTitle != 0) return byTitle;
        return a.id.compareTo(b.id);
      });
    final rows = [
      for (final record in sorted)
        <Object?>[
          record.id,
          _lookupName(petNameById, record.petId),
          record.title,
          CsvWriter.formatDate(record.date),
          CsvWriter.formatDate(record.nextDueDate),
          record.clinic,
          CsvWriter.boolText(record.isVaccine),
          record.notes,
        ],
    ];
    return CsvWriter.document(headers: headers, rows: rows);
  }

  /// Exports [doses] sorted chronologically by `givenAt`, then by ID.
  static String medicationDosesCsv(
    List<MedicationDoseRecord> doses,
    Map<int, String> petNameById,
    Map<int, String> planNameById,
  ) {
    const headers = [
      'ID',
      'Pet',
      'Medication Plan',
      'Given At',
      'Dose (mg)',
      'Volume (ml)',
      'Status',
      'Notes',
    ];
    final sorted = List<MedicationDoseRecord>.of(doses)
      ..sort((a, b) {
        final byDate = a.givenAt.compareTo(b.givenAt);
        if (byDate != 0) return byDate;
        return a.id.compareTo(b.id);
      });
    final rows = [
      for (final dose in sorted)
        <Object?>[
          dose.id,
          _lookupName(petNameById, dose.petId),
          _lookupName(planNameById, dose.planId),
          CsvWriter.formatDateTime(dose.givenAt),
          CsvWriter.formatNumber(dose.doseMg),
          CsvWriter.formatNumber(dose.volumeMl),
          dose.status.label,
          dose.notes,
        ],
    ];
    return CsvWriter.document(headers: headers, rows: rows);
  }

  /// Exports [meals] sorted chronologically by `fedAt`, then by ID.
  static String mealsCsv(
    List<MealLogRecord> meals,
    Map<int, String> petNameById,
  ) {
    const headers = [
      'ID',
      'Pet',
      'Fed At',
      'Meal Type',
      'Food',
      'Grams',
      'kcal per 100g',
      'Calories (kcal)',
      'Notes',
    ];
    final sorted = List<MealLogRecord>.of(meals)
      ..sort((a, b) {
        final byDate = a.fedAt.compareTo(b.fedAt);
        if (byDate != 0) return byDate;
        return a.id.compareTo(b.id);
      });
    final rows = [
      for (final meal in sorted)
        <Object?>[
          meal.id,
          _lookupName(petNameById, meal.petId),
          CsvWriter.formatDateTime(meal.fedAt),
          meal.mealType.label,
          meal.foodName,
          CsvWriter.formatNumber(meal.grams),
          CsvWriter.formatNumber(meal.kcalPer100g),
          CsvWriter.formatNumber(meal.kcal),
          meal.notes,
        ],
    ];
    return CsvWriter.document(headers: headers, rows: rows);
  }

  /// Exports [walks] sorted chronologically by `startedAt`, then by ID.
  static String walksCsv(
    List<WalkLogRecord> walks,
    Map<int, String> petNameById,
  ) {
    const headers = [
      'ID',
      'Pet',
      'Started At',
      'Duration (min)',
      'Distance (km)',
      'Intensity',
      'Route Notes',
      'Notes',
    ];
    final sorted = List<WalkLogRecord>.of(walks)
      ..sort((a, b) {
        final byDate = a.startedAt.compareTo(b.startedAt);
        if (byDate != 0) return byDate;
        return a.id.compareTo(b.id);
      });
    final rows = [
      for (final walk in sorted)
        <Object?>[
          walk.id,
          _lookupName(petNameById, walk.petId),
          CsvWriter.formatDateTime(walk.startedAt),
          walk.durationMinutes,
          CsvWriter.formatNumber(walk.distanceKm),
          walk.intensity.label,
          walk.routeNotes,
          walk.notes,
        ],
    ];
    return CsvWriter.document(headers: headers, rows: rows);
  }

  /// Exports [costs] sorted chronologically by `spentAt`, then by ID.
  static String costsCsv(
    List<CostEntryRecord> costs,
    Map<int, String> petNameById,
  ) {
    const headers = [
      'ID',
      'Pet',
      'Spent At',
      'Category',
      'Amount',
      'Notes',
    ];
    final sorted = List<CostEntryRecord>.of(costs)
      ..sort((a, b) {
        final byDate = a.spentAt.compareTo(b.spentAt);
        if (byDate != 0) return byDate;
        return a.id.compareTo(b.id);
      });
    final rows = [
      for (final cost in sorted)
        <Object?>[
          cost.id,
          _lookupName(petNameById, cost.petId),
          CsvWriter.formatDate(cost.spentAt),
          cost.category,
          CsvWriter.formatNumber(cost.amount),
          cost.notes,
        ],
    ];
    return CsvWriter.document(headers: headers, rows: rows);
  }

  static String _lookupName(Map<int, String> map, int id) => map[id] ?? '';
}
