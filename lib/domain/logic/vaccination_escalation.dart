import '../models/vaccination.dart';
import 'date_utils.dart';

/// Pure escalation messaging, reminder cadence, and urgency ordering helpers.
abstract final class VaccinationEscalation {
  /// Returns a calm, non-diagnostic message appropriate for [forecast].
  static String escalationMessage(VaccinationForecast forecast) {
    final trimmedTitle = forecast.title.trim();
    final name = trimmedTitle.isEmpty ? 'This vaccine' : trimmedTitle;
    final days = forecast.daysUntilDue;

    switch (forecast.status) {
      case VaccineStatus.criticalOverdue:
        if (days != null && days < 0) {
          return '$name is ${_formatDays(-days)} overdue. '
              'Book a vet visit when you can to get back on schedule.';
        }
        return '$name is overdue. '
            'Book a vet visit when you can to get back on schedule.';
      case VaccineStatus.overdue:
        if (days != null && days < 0) {
          return '$name is ${_formatDays(-days)} overdue. '
              'Consider booking a vet visit to update it.';
        }
        return '$name is overdue. Consider booking a vet visit to update it.';
      case VaccineStatus.dueToday:
        return '$name is due today. Book a vet visit if you have not already.';
      case VaccineStatus.dueSoon:
        if (days != null && days > 0) {
          return '$name is due in ${_formatDays(days)}. '
              'You may want to book a vet visit soon.';
        }
        return '$name is due soon. You may want to book a vet visit soon.';
      case VaccineStatus.upToDate:
        return '$name is up to date.';
      case VaccineStatus.unknown:
        return 'No next due date is recorded for $name. '
            'Check your records or ask your vet at your next visit.';
    }
  }

  /// How many days should elapse between reminders for [status].
  ///
  /// Returns `0` when no reminder cadence applies (`upToDate` and `unknown`).
  static int reminderCadenceDays(VaccineStatus status) {
    switch (status) {
      case VaccineStatus.criticalOverdue:
        return 3;
      case VaccineStatus.overdue:
        return 7;
      case VaccineStatus.dueToday:
        return 1;
      case VaccineStatus.dueSoon:
        return 14;
      case VaccineStatus.upToDate:
      case VaccineStatus.unknown:
        return 0;
    }
  }

  /// Whether a reminder should be triggered for [forecast] at [now].
  static bool shouldEscalate({
    required VaccinationForecast forecast,
    DateTime? lastRemindedAt,
    required DateTime now,
  }) {
    if (!forecast.isActionable) return false;
    final cadence = reminderCadenceDays(forecast.status);
    if (cadence <= 0) return false;
    if (lastRemindedAt == null) return true;
    final elapsedDays = PawDateUtils.daysBetween(lastRemindedAt, now);
    return elapsedDays >= cadence;
  }

  /// Returns a new list sorted from most urgent to least urgent.
  ///
  /// Ties break by higher [VaccinationForecast.escalationLevel], smaller
  /// [VaccinationForecast.daysUntilDue] (non-null before null), lowercase
  /// [VaccinationForecast.title], and [VaccinationForecast.petId].
  static List<VaccinationForecast> sortByUrgency(
    List<VaccinationForecast> forecasts,
  ) {
    final sorted = List<VaccinationForecast>.from(forecasts);
    sorted.sort(_compareUrgency);
    return sorted;
  }

  /// Returns the most urgent forecast in [forecasts], or `null` when empty.
  static VaccinationForecast? mostUrgent(List<VaccinationForecast> forecasts) {
    if (forecasts.isEmpty) return null;
    return sortByUrgency(forecasts).first;
  }

  static int _compareUrgency(VaccinationForecast a, VaccinationForecast b) {
    final statusCompare =
        _statusRank(a.status).compareTo(_statusRank(b.status));
    if (statusCompare != 0) return statusCompare;

    final levelCompare = b.escalationLevel.compareTo(a.escalationLevel);
    if (levelCompare != 0) return levelCompare;

    final daysA = a.daysUntilDue;
    final daysB = b.daysUntilDue;
    if (daysA != null && daysB != null) {
      final daysCompare = daysA.compareTo(daysB);
      if (daysCompare != 0) return daysCompare;
    } else if (daysA != null) {
      return -1;
    } else if (daysB != null) {
      return 1;
    }

    final titleCompare =
        a.title.toLowerCase().compareTo(b.title.toLowerCase());
    if (titleCompare != 0) return titleCompare;

    return a.petId.compareTo(b.petId);
  }

  static int _statusRank(VaccineStatus status) {
    switch (status) {
      case VaccineStatus.criticalOverdue:
        return 0;
      case VaccineStatus.overdue:
        return 1;
      case VaccineStatus.dueToday:
        return 2;
      case VaccineStatus.dueSoon:
        return 3;
      case VaccineStatus.upToDate:
        return 4;
      case VaccineStatus.unknown:
        return 5;
    }
  }

  static String _formatDays(int days) => days == 1 ? '1 day' : '$days days';
}
