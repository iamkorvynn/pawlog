import '../models/pet_records.dart';
import '../models/vaccination.dart';
import 'date_utils.dart';
import 'vaccination_escalation.dart';

/// Aggregated status counts across a set of vaccination forecasts.
///
/// [dueSoon] includes both `dueSoon` and `dueToday` forecasts; [overdue]
/// includes both `overdue` and `criticalOverdue` forecasts.
class VaccinationCoverage {
  const VaccinationCoverage({
    required this.total,
    required this.upToDate,
    required this.dueSoon,
    required this.overdue,
    required this.unknown,
  });

  final int total;
  final int upToDate;
  final int dueSoon;
  final int overdue;
  final int unknown;

  /// Fraction of forecasts that are currently up to date (`0.0` when empty).
  double get coverageRatio => total == 0 ? 0.0 : upToDate / total;
}

/// Pure vaccination status forecasting, booster projection, and coverage helper.
abstract final class VaccinationForecaster {
  static const int defaultDueSoonWindowDays = 30;
  static const int overdueEscalationDays = 30;
  static const int criticalOverdueDays = 90;
  static const int defaultBoosterIntervalDays = 365;
  static const int _boosterSeriesCount = 3;

  static const Map<String, int> _standardIntervals = {
    'rabies': 365,
    'distemper': 365,
    'parvovirus': 365,
    'bordetella': 182,
    'feline leukemia': 365,
    'fvrcp': 365,
  };

  /// Computes a [VaccinationForecast] for [record] relative to [now].
  ///
  /// Non-vaccine records and vaccines without a `nextDueDate` produce
  /// [VaccineStatus.unknown] with `escalationLevel` `0` and `daysUntilDue`
  /// `null`.
  ///
  /// Escalation tiers for overdue vaccines:
  /// - `> 90` days overdue -> [VaccineStatus.criticalOverdue], level `3`
  /// - `31..90` days overdue -> [VaccineStatus.overdue], level `2`
  /// - `1..30` days overdue -> [VaccineStatus.overdue], level `1`
  /// - `0` days (due today) -> [VaccineStatus.dueToday], level `0`
  /// - `1..dueSoonWindowDays` days -> [VaccineStatus.dueSoon], level `0`
  /// - `> dueSoonWindowDays` days -> [VaccineStatus.upToDate], level `0`
  static VaccinationForecast forecastFor(
    VetRecord record, {
    required DateTime now,
    int dueSoonWindowDays = defaultDueSoonWindowDays,
  }) {
    if (dueSoonWindowDays < 0) {
      throw ArgumentError.value(
        dueSoonWindowDays,
        'dueSoonWindowDays',
        'Must be non-negative.',
      );
    }

    if (!record.isVaccine) {
      return VaccinationForecast(
        petId: record.petId,
        title: record.title,
        status: VaccineStatus.unknown,
        escalationLevel: 0,
      );
    }

    final nextDue = record.nextDueDate;
    if (nextDue == null) {
      return VaccinationForecast(
        petId: record.petId,
        title: record.title,
        lastGivenAt: record.date,
        status: VaccineStatus.unknown,
        escalationLevel: 0,
      );
    }

    final daysUntilDue = PawDateUtils.daysBetween(now, nextDue);
    final VaccineStatus status;
    final int escalationLevel;

    if (daysUntilDue < -criticalOverdueDays) {
      status = VaccineStatus.criticalOverdue;
      escalationLevel = 3;
    } else if (daysUntilDue < -overdueEscalationDays) {
      status = VaccineStatus.overdue;
      escalationLevel = 2;
    } else if (daysUntilDue < 0) {
      status = VaccineStatus.overdue;
      escalationLevel = 1;
    } else if (daysUntilDue == 0) {
      status = VaccineStatus.dueToday;
      escalationLevel = 0;
    } else if (daysUntilDue <= dueSoonWindowDays) {
      status = VaccineStatus.dueSoon;
      escalationLevel = 0;
    } else {
      status = VaccineStatus.upToDate;
      escalationLevel = 0;
    }

    return VaccinationForecast(
      petId: record.petId,
      title: record.title,
      lastGivenAt: record.date,
      nextDueAt: nextDue,
      status: status,
      daysUntilDue: daysUntilDue,
      escalationLevel: escalationLevel,
    );
  }

  /// Forecasts all [records] relative to [now], sorted most urgent first.
  static List<VaccinationForecast> forecastAll(
    List<VetRecord> records, {
    required DateTime now,
    int dueSoonWindowDays = defaultDueSoonWindowDays,
  }) {
    final forecasts = [
      for (final record in records)
        forecastFor(
          record,
          now: now,
          dueSoonWindowDays: dueSoonWindowDays,
        ),
    ];
    return VaccinationEscalation.sortByUrgency(forecasts);
  }

  /// Returns the calendar date [intervalDays] after [givenAt] (DST-safe).
  static DateTime nextDueFrom({
    required DateTime givenAt,
    required int intervalDays,
  }) {
    if (intervalDays <= 0) {
      throw ArgumentError.value(
        intervalDays,
        'intervalDays',
        'Must be greater than 0.',
      );
    }
    return PawDateUtils.addDays(givenAt, intervalDays);
  }

  /// Returns the standard booster interval in days for common vaccines using a
  /// case-insensitive substring match, or `null` if unknown.
  static int? standardIntervalDays(String title) {
    final normalized = title.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final entry in _standardIntervals.entries) {
      if (normalized.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  /// Projects the next 3 booster due dates after [firstGivenAt], using
  /// [standardIntervalDays] for [title] or defaulting to 365 days.
  static List<DateTime> boosterSeries({
    required String title,
    required DateTime firstGivenAt,
  }) {
    final intervalDays =
        standardIntervalDays(title) ?? defaultBoosterIntervalDays;
    return [
      for (var step = 1; step <= _boosterSeriesCount; step++)
        nextDueFrom(
          givenAt: firstGivenAt,
          intervalDays: intervalDays * step,
        ),
    ];
  }

  /// Summarizes status counts across [forecasts].
  static VaccinationCoverage coverageSummary(
    List<VaccinationForecast> forecasts,
  ) {
    var upToDate = 0;
    var dueSoon = 0;
    var overdue = 0;
    var unknown = 0;

    for (final forecast in forecasts) {
      switch (forecast.status) {
        case VaccineStatus.upToDate:
          upToDate += 1;
        case VaccineStatus.dueSoon:
        case VaccineStatus.dueToday:
          dueSoon += 1;
        case VaccineStatus.overdue:
        case VaccineStatus.criticalOverdue:
          overdue += 1;
        case VaccineStatus.unknown:
          unknown += 1;
      }
    }

    return VaccinationCoverage(
      total: forecasts.length,
      upToDate: upToDate,
      dueSoon: dueSoon,
      overdue: overdue,
      unknown: unknown,
    );
  }
}
