/// Forecast status for a vaccination record relative to the current date.
enum VaccineStatus {
  upToDate,
  dueSoon,
  dueToday,
  overdue,
  criticalOverdue,
  unknown;

  String get storageKey {
    switch (this) {
      case VaccineStatus.upToDate:
        return 'up_to_date';
      case VaccineStatus.dueSoon:
        return 'due_soon';
      case VaccineStatus.dueToday:
        return 'due_today';
      case VaccineStatus.overdue:
        return 'overdue';
      case VaccineStatus.criticalOverdue:
        return 'critical_overdue';
      case VaccineStatus.unknown:
        return 'unknown';
    }
  }

  String get label {
    switch (this) {
      case VaccineStatus.upToDate:
        return 'Up to date';
      case VaccineStatus.dueSoon:
        return 'Due soon';
      case VaccineStatus.dueToday:
        return 'Due today';
      case VaccineStatus.overdue:
        return 'Overdue';
      case VaccineStatus.criticalOverdue:
        return 'Critically overdue';
      case VaccineStatus.unknown:
        return 'Unknown';
    }
  }

  static VaccineStatus fromStorageKey(String? raw) {
    switch (raw) {
      case 'up_to_date':
        return VaccineStatus.upToDate;
      case 'due_soon':
        return VaccineStatus.dueSoon;
      case 'due_today':
        return VaccineStatus.dueToday;
      case 'overdue':
        return VaccineStatus.overdue;
      case 'critical_overdue':
        return VaccineStatus.criticalOverdue;
      case 'unknown':
        return VaccineStatus.unknown;
      default:
        return VaccineStatus.unknown;
    }
  }

  static VaccineStatus? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in VaccineStatus.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Immutable vaccination forecast computed from a vet record.
class VaccinationForecast {
  const VaccinationForecast({
    required this.petId,
    required this.title,
    this.lastGivenAt,
    this.nextDueAt,
    required this.status,
    this.daysUntilDue,
    required this.escalationLevel,
  }) : assert(
          escalationLevel >= 0 && escalationLevel <= 3,
          'escalationLevel must be between 0 and 3',
        );

  final int petId;
  final String title;
  final DateTime? lastGivenAt;
  final DateTime? nextDueAt;
  final VaccineStatus status;

  /// Calendar days until [nextDueAt]; negative values indicate overdue days.
  final int? daysUntilDue;

  /// Escalation tier from `0` (routine) to `3` (critically overdue).
  final int escalationLevel;

  /// Whether this forecast calls for upcoming or overdue follow-up action.
  bool get isActionable {
    switch (status) {
      case VaccineStatus.dueSoon:
      case VaccineStatus.dueToday:
      case VaccineStatus.overdue:
      case VaccineStatus.criticalOverdue:
        return true;
      case VaccineStatus.upToDate:
      case VaccineStatus.unknown:
        return false;
    }
  }
}

/// Immutable step definition within a vaccine schedule or booster series.
class VaccineSeriesStep {
  const VaccineSeriesStep({
    required this.title,
    required this.intervalDays,
    required this.isBooster,
  });

  final String title;
  final int intervalDays;
  final bool isBooster;
}
