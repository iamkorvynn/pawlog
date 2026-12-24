/// Category of veterinary visit scheduled or recorded for a pet.
enum VetVisitType {
  checkup,
  vaccination,
  dental,
  surgery,
  emergency,
  followUp,
  labWork,
  other;

  String get storageKey {
    switch (this) {
      case VetVisitType.checkup:
        return 'checkup';
      case VetVisitType.vaccination:
        return 'vaccination';
      case VetVisitType.dental:
        return 'dental';
      case VetVisitType.surgery:
        return 'surgery';
      case VetVisitType.emergency:
        return 'emergency';
      case VetVisitType.followUp:
        return 'follow_up';
      case VetVisitType.labWork:
        return 'lab_work';
      case VetVisitType.other:
        return 'other';
    }
  }

  String get label {
    switch (this) {
      case VetVisitType.checkup:
        return 'Checkup';
      case VetVisitType.vaccination:
        return 'Vaccination';
      case VetVisitType.dental:
        return 'Dental';
      case VetVisitType.surgery:
        return 'Surgery';
      case VetVisitType.emergency:
        return 'Emergency';
      case VetVisitType.followUp:
        return 'Follow-up';
      case VetVisitType.labWork:
        return 'Lab work';
      case VetVisitType.other:
        return 'Other';
    }
  }

  /// Suggested interval in days between visits of this type, or `0` when the
  /// visit type is not routinely recurring.
  int get defaultIntervalDays {
    switch (this) {
      case VetVisitType.checkup:
        return 365;
      case VetVisitType.vaccination:
        return 365;
      case VetVisitType.dental:
        return 365;
      case VetVisitType.surgery:
        return 0;
      case VetVisitType.emergency:
        return 0;
      case VetVisitType.followUp:
        return 30;
      case VetVisitType.labWork:
        return 180;
      case VetVisitType.other:
        return 0;
    }
  }

  /// Parses a persisted storage key, falling back to [VetVisitType.other] when
  /// unrecognized.
  static VetVisitType fromStorageKey(String? raw) {
    switch (raw) {
      case 'checkup':
        return VetVisitType.checkup;
      case 'vaccination':
        return VetVisitType.vaccination;
      case 'dental':
        return VetVisitType.dental;
      case 'surgery':
        return VetVisitType.surgery;
      case 'emergency':
        return VetVisitType.emergency;
      case 'follow_up':
        return VetVisitType.followUp;
      case 'lab_work':
        return VetVisitType.labWork;
      case 'other':
        return VetVisitType.other;
      default:
        return VetVisitType.other;
    }
  }

  static VetVisitType? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in VetVisitType.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Lifecycle status for a scheduled veterinary appointment.
enum AppointmentStatus {
  scheduled,
  completed,
  cancelled,
  missed;

  String get storageKey {
    switch (this) {
      case AppointmentStatus.scheduled:
        return 'scheduled';
      case AppointmentStatus.completed:
        return 'completed';
      case AppointmentStatus.cancelled:
        return 'cancelled';
      case AppointmentStatus.missed:
        return 'missed';
    }
  }

  String get label {
    switch (this) {
      case AppointmentStatus.scheduled:
        return 'Scheduled';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
      case AppointmentStatus.missed:
        return 'Missed';
    }
  }

  static AppointmentStatus fromStorageKey(String? raw) {
    switch (raw) {
      case 'scheduled':
        return AppointmentStatus.scheduled;
      case 'completed':
        return AppointmentStatus.completed;
      case 'cancelled':
        return AppointmentStatus.cancelled;
      case 'missed':
        return AppointmentStatus.missed;
      default:
        return AppointmentStatus.scheduled;
    }
  }

  static AppointmentStatus? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in AppointmentStatus.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Immutable planned or completed veterinary appointment domain object.
class VetAppointmentRecord {
  const VetAppointmentRecord({
    required this.id,
    required this.petId,
    required this.title,
    required this.visitType,
    required this.scheduledAt,
    this.clinic,
    this.vetName,
    this.estimatedCost,
    this.actualCost,
    this.status = AppointmentStatus.scheduled,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int petId;
  final String title;
  final VetVisitType visitType;
  final DateTime scheduledAt;
  final String? clinic;
  final String? vetName;
  final double? estimatedCost;
  final double? actualCost;
  final AppointmentStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Returns whether this appointment is still scheduled on or after the
  /// calendar day of [date].
  bool isUpcomingOn(DateTime date) {
    if (status != AppointmentStatus.scheduled) return false;
    final day = DateTime.utc(date.year, date.month, date.day);
    final scheduledDay = DateTime.utc(
      scheduledAt.year,
      scheduledAt.month,
      scheduledAt.day,
    );
    return !scheduledDay.isBefore(day);
  }

  /// Recorded [actualCost] when present, otherwise [estimatedCost].
  double? get effectiveCost => actualCost ?? estimatedCost;
}

/// Immutable general pet expense entry.
class CostEntryRecord {
  const CostEntryRecord({
    required this.id,
    required this.petId,
    required this.category,
    required this.amount,
    required this.spentAt,
    this.notes,
  });

  final int id;
  final int petId;
  final String category;
  final double amount;
  final DateTime spentAt;
  final String? notes;
}
