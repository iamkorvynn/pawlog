import '../models/app_preferences.dart';
import 'date_utils.dart';

/// Pure inline validation functions shared across PawLog forms and tests.
abstract final class PawValidators {
  static const int maxNameLength = 80;
  static const int maxBreedLength = 80;
  static const int maxMicrochipLength = 40;
  static const int maxLabelLength = 60;
  static const int maxClinicLength = 100;
  static const int maxTitleLength = 100;
  static const int maxNotesLength = 1000;
  static const int maxIntervalDays = 3650;
  static const double maxWeightKg = 500.0;

  static String? petName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a pet name.';
    }
    if (trimmed.length > maxNameLength) {
      return 'Name must be $maxNameLength characters or fewer.';
    }
    return null;
  }

  static String? breed(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > maxBreedLength) {
      return 'Breed must be $maxBreedLength characters or fewer.';
    }
    return null;
  }

  static String? microchip(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxMicrochipLength) {
      return 'Microchip ID must be $maxMicrochipLength characters or fewer.';
    }
    final validChars = RegExp(r'^[A-Za-z0-9\- ]+$');
    if (!validChars.hasMatch(trimmed)) {
      return 'Use only letters, numbers, spaces, or hyphens.';
    }
    return null;
  }

  static String? notes(String? value) {
    final text = value ?? '';
    if (text.length > maxNotesLength) {
      return 'Notes must be $maxNotesLength characters or fewer.';
    }
    return null;
  }

  static String? dateOfBirth(DateTime? dob, {DateTime? now}) {
    if (dob == null) return null;
    final today = PawDateUtils.dateOnly(now ?? DateTime.now());
    if (PawDateUtils.dateOnly(dob).isAfter(today)) {
      return 'Date of birth cannot be in the future.';
    }
    return null;
  }

  static String? optionalWeight(String? raw, WeightUnit unit) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return requiredWeight(trimmed, unit);
  }

  static String? requiredWeight(String? raw, WeightUnit unit) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a weight in ${unit.symbol}.';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid number.';
    }
    if (parsed <= 0) {
      return 'Weight must be greater than 0.';
    }
    final kg = unit.toKg(parsed);
    if (kg > maxWeightKg) {
      final maxInUnit = unit.fromKg(maxWeightKg).round();
      return 'Weight must be $maxInUnit ${unit.symbol} or less.';
    }
    return null;
  }

  static String? intervalDays(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter an interval in days.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number of days.';
    }
    if (parsed < 1) {
      return 'Interval must be at least 1 day.';
    }
    if (parsed > maxIntervalDays) {
      return 'Interval must be $maxIntervalDays days or less.';
    }
    return null;
  }

  static String? snoozeDays(String? raw) {
    final trimmed = raw?.trim() ?? '';
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 1 || parsed > 90) {
      return 'Enter a number between 1 and 90 days.';
    }
    return null;
  }

  static String? scheduleLabel(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > maxLabelLength) {
      return 'Label must be $maxLabelLength characters or fewer.';
    }
    return null;
  }

  static String? vetTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a record title.';
    }
    if (trimmed.length > maxTitleLength) {
      return 'Title must be $maxTitleLength characters or fewer.';
    }
    return null;
  }

  static String? clinic(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > maxClinicLength) {
      return 'Clinic name must be $maxClinicLength characters or fewer.';
    }
    return null;
  }

  static String? vetDates({
    required DateTime date,
    DateTime? nextDueDate,
  }) {
    if (nextDueDate == null) return null;
    if (PawDateUtils.dateOnly(nextDueDate)
        .isBefore(PawDateUtils.dateOnly(date))) {
      return 'Next due date cannot be before the visit date.';
    }
    return null;
  }
}
