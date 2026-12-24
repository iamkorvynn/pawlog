import '../models/health_diary.dart';
import 'date_utils.dart';

/// Tracking attention level derived from a logged health diary entry.
///
/// Levels reflect owner-recorded data only and are not a medical diagnosis.
enum HealthAlertLevel {
  none,
  monitor,
  contactVet,
  urgent;

  String get label {
    switch (this) {
      case HealthAlertLevel.none:
        return 'None';
      case HealthAlertLevel.monitor:
        return 'Monitor';
      case HealthAlertLevel.contactVet:
        return 'Contact vet';
      case HealthAlertLevel.urgent:
        return 'Urgent';
    }
  }

  String get message {
    switch (this) {
      case HealthAlertLevel.none:
        return 'Continue tracking observations as needed.';
      case HealthAlertLevel.monitor:
        return 'Keep tracking changes and note any new observations.';
      case HealthAlertLevel.contactVet:
        return 'Consider contacting your vet to review what you have logged.';
      case HealthAlertLevel.urgent:
        return 'Please contact your vet promptly about what you have logged.';
    }
  }
}

/// Comparison result for a logged temperature reading against general tracking
/// reference ranges. Not a diagnosis.
enum TemperatureStatus {
  low,
  normal,
  high,
  unknown;

  String get label {
    switch (this) {
      case TemperatureStatus.low:
        return 'Low';
      case TemperatureStatus.normal:
        return 'Normal';
      case TemperatureStatus.high:
        return 'High';
      case TemperatureStatus.unknown:
        return 'Unknown';
    }
  }
}

/// Pure alert-level, vet-prompt, and reference-range helpers for health logs.
///
/// All outputs are strictly for tracking and "contact your vet" prompts; this
/// class never provides medical diagnoses or treatment advice.
abstract final class HealthAlerts {
  /// Window used when checking recent uncontacted severe/critical entries.
  static const Duration recentSevereWindow = Duration(hours: 48);

  /// Minimum occurrences of the same symptom in 7 calendar days to prompt
  /// contacting a vet.
  static const int recurringThreshold = 3;

  /// General resting body temperature reference range for adult dogs (°C):
  /// `38.0°C – 39.2°C` (100.4°F – 102.6°F). For tracking only; contact your
  /// vet with any concerns.
  static const double dogMinTempC = 38.0;
  static const double dogMaxTempC = 39.2;

  /// General resting body temperature reference range for adult cats (°C):
  /// `38.1°C – 39.2°C` (100.5°F – 102.5°F). For tracking only; contact your
  /// vet with any concerns.
  static const double catMinTempC = 38.1;
  static const double catMaxTempC = 39.2;

  /// Maps a single [entry] to its tracking [HealthAlertLevel].
  static HealthAlertLevel alertLevel(SymptomEntryRecord entry) {
    if (entry.severity == Severity.critical) {
      return HealthAlertLevel.urgent;
    }
    if (entry.needsVetPrompt) {
      return HealthAlertLevel.contactVet;
    }
    if (entry.severity == Severity.moderate ||
        entry.appetite == AppetiteLevel.none ||
        entry.energy == EnergyLevel.veryLow) {
      return HealthAlertLevel.monitor;
    }
    return HealthAlertLevel.none;
  }

  /// Returns `true` when [entries] should display a "contact your vet" prompt
  /// at [now]:
  /// - a [Severity.severe] or [Severity.critical] entry was observed within
  ///   the last 48 hours and [SymptomEntryRecord.vetContacted] is `false`, or
  /// - the same [SymptomType] was logged 3 or more times in the last 7
  ///   calendar days (`daysAgo` in `0..6`).
  static bool shouldPromptVet(
    List<SymptomEntryRecord> entries,
    DateTime now,
  ) {
    return alertMessage(entries, now) != null;
  }

  /// Returns a calm, non-diagnostic "contact your vet" prompt string when
  /// [entries] meet a vet-prompt rule at [now], or `null` otherwise.
  static String? alertMessage(
    List<SymptomEntryRecord> entries,
    DateTime now,
  ) {
    var hasRecentUncontactedSevere = false;
    var hasRecentUncontactedCritical = false;
    final recentCounts = <SymptomType, int>{};

    for (final entry in entries) {
      final elapsed = now.difference(entry.observedAt);
      if (!entry.vetContacted &&
          !elapsed.isNegative &&
          elapsed <= recentSevereWindow) {
        if (entry.severity == Severity.critical) {
          hasRecentUncontactedCritical = true;
        } else if (entry.severity == Severity.severe) {
          hasRecentUncontactedSevere = true;
        }
      }

      final daysAgo = PawDateUtils.daysBetween(entry.observedAt, now);
      if (daysAgo >= 0 && daysAgo < 7) {
        recentCounts[entry.symptom] = (recentCounts[entry.symptom] ?? 0) + 1;
      }
    }

    if (hasRecentUncontactedCritical) {
      return 'A critical observation was logged in the last 48 hours. '
          'Please contact your vet promptly.';
    }
    if (hasRecentUncontactedSevere) {
      return 'A severe observation was logged in the last 48 hours. '
          'Please contact your vet.';
    }

    SymptomType? recurringSymptom;
    var highestCount = 0;
    for (final type in SymptomType.values) {
      final count = recentCounts[type] ?? 0;
      if (count >= recurringThreshold && count > highestCount) {
        highestCount = count;
        recurringSymptom = type;
      }
    }

    if (recurringSymptom != null) {
      return '${recurringSymptom.label} has been logged $highestCount times '
          'in the last 7 days. Consider contacting your vet to share your log.';
    }

    return null;
  }

  /// Compares [tempC] against general tracking reference ranges for
  /// [speciesLabel].
  ///
  /// Supported species ranges (inclusive, °C):
  /// - Dog (`dog`, `dogs`, `canine`): `38.0°C – 39.2°C`
  /// - Cat (`cat`, `cats`, `feline`): `38.1°C – 39.2°C`
  ///
  /// Returns [TemperatureStatus.unknown] for non-finite values or other
  /// species. Ranges are for tracking context only, not diagnosis; contact your
  /// vet with any concerns.
  static TemperatureStatus temperatureStatus(
    double tempC,
    String speciesLabel,
  ) {
    if (!tempC.isFinite) return TemperatureStatus.unknown;

    final normalized = speciesLabel.trim().toLowerCase();
    double minC;
    double maxC;

    switch (normalized) {
      case 'dog':
      case 'dogs':
      case 'canine':
        minC = dogMinTempC;
        maxC = dogMaxTempC;
        break;
      case 'cat':
      case 'cats':
      case 'feline':
        minC = catMinTempC;
        maxC = catMaxTempC;
        break;
      default:
        return TemperatureStatus.unknown;
    }

    if (tempC < minC) return TemperatureStatus.low;
    if (tempC > maxC) return TemperatureStatus.high;
    return TemperatureStatus.normal;
  }
}
