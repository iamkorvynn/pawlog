/// Outcome status recorded for a single medication dose event.
enum DoseStatus {
  given,
  missed,
  skipped;

  String get storageKey {
    switch (this) {
      case DoseStatus.given:
        return 'given';
      case DoseStatus.missed:
        return 'missed';
      case DoseStatus.skipped:
        return 'skipped';
    }
  }

  String get label {
    switch (this) {
      case DoseStatus.given:
        return 'Given';
      case DoseStatus.missed:
        return 'Missed';
      case DoseStatus.skipped:
        return 'Skipped';
    }
  }

  static DoseStatus fromStorageKey(String? raw) {
    switch (raw) {
      case 'given':
        return DoseStatus.given;
      case 'missed':
        return DoseStatus.missed;
      case 'skipped':
        return DoseStatus.skipped;
      default:
        return DoseStatus.given;
    }
  }

  static DoseStatus? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in DoseStatus.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Immutable medication dosing plan domain object.
class MedicationPlanRecord {
  const MedicationPlanRecord({
    required this.id,
    required this.petId,
    required this.name,
    required this.doseMgPerKg,
    this.concentrationMgPerMl,
    this.tabletStrengthMg,
    required this.frequencyHours,
    required this.startDate,
    this.endDate,
    this.instructions,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int petId;
  final String name;
  final double doseMgPerKg;
  final double? concentrationMgPerMl;
  final double? tabletStrengthMg;
  final int frequencyHours;
  final DateTime startDate;
  final DateTime? endDate;
  final String? instructions;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Returns whether this plan is active on the calendar day of [date].
  ///
  /// Both [startDate] and [endDate] are treated inclusively. Inactive plans
  /// always return `false`.
  bool isCourseActiveOn(DateTime date) {
    if (!isActive) return false;
    final day = DateTime.utc(date.year, date.month, date.day);
    final start = DateTime.utc(startDate.year, startDate.month, startDate.day);
    if (day.isBefore(start)) return false;
    final end = endDate;
    if (end != null) {
      final endDay = DateTime.utc(end.year, end.month, end.day);
      if (day.isAfter(endDay)) return false;
    }
    return true;
  }

  /// Inclusive number of calendar days in the course, or `null` when
  /// open-ended. Returns `0` if [endDate] precedes [startDate].
  int? get courseDays {
    final end = endDate;
    if (end == null) return null;
    final startDay = DateTime.utc(startDate.year, startDate.month, startDate.day);
    final endDay = DateTime.utc(end.year, end.month, end.day);
    final diff = endDay.difference(startDay).inDays;
    if (diff < 0) return 0;
    return diff + 1;
  }
}

/// Historical record of a given, missed, or skipped medication dose.
class MedicationDoseRecord {
  const MedicationDoseRecord({
    required this.id,
    required this.planId,
    required this.petId,
    required this.givenAt,
    required this.doseMg,
    this.volumeMl,
    this.status = DoseStatus.given,
    this.notes,
  });

  final int id;
  final int planId;
  final int petId;
  final DateTime givenAt;
  final double doseMg;
  final double? volumeMl;
  final DoseStatus status;
  final String? notes;

  bool get wasGiven => status == DoseStatus.given;
}
