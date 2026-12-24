import 'date_utils.dart';

/// Pure inline validation functions for medication plans and dose logs.
abstract final class MedicationValidators {
  static const int maxNameLength = 80;
  static const int minFrequencyHours = 1;
  static const int maxFrequencyHours = 168;
  static const double maxDoseMgPerKg = 10000.0;
  static const double maxConcentrationMgPerMl = 10000.0;
  static const double maxTabletStrengthMg = 10000.0;
  static const double maxDoseMg = 100000.0;

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a medication name.';
    }
    if (trimmed.length > maxNameLength) {
      return 'Medication name must be $maxNameLength characters or fewer.';
    }
    return null;
  }

  static String? validateDoseMgPerKg(String? raw) {
    return _validatePositiveDouble(
      raw,
      emptyMessage: 'Enter a dose in mg/kg.',
      label: 'Dose rate',
      max: maxDoseMgPerKg,
      unit: 'mg/kg',
    );
  }

  static String? validateConcentration(String? raw) {
    return _validatePositiveDouble(
      raw,
      emptyMessage: 'Enter a concentration in mg/mL.',
      label: 'Concentration',
      max: maxConcentrationMgPerMl,
      unit: 'mg/mL',
    );
  }

  static String? validateTabletStrength(String? raw) {
    return _validatePositiveDouble(
      raw,
      emptyMessage: 'Enter a tablet strength in mg.',
      label: 'Tablet strength',
      max: maxTabletStrengthMg,
      unit: 'mg',
    );
  }

  static String? validateFrequencyHours(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a frequency in hours.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number of hours.';
    }
    if (parsed < minFrequencyHours || parsed > maxFrequencyHours) {
      return 'Frequency must be between $minFrequencyHours and $maxFrequencyHours hours.';
    }
    return null;
  }

  static String? validateCourseDates(DateTime start, DateTime? end) {
    if (end == null) return null;
    if (PawDateUtils.dateOnly(end).isBefore(PawDateUtils.dateOnly(start))) {
      return 'End date cannot be before the start date.';
    }
    return null;
  }

  static String? validateDoseMg(String? raw) {
    return _validatePositiveDouble(
      raw,
      emptyMessage: 'Enter a dose in mg.',
      label: 'Dose',
      max: maxDoseMg,
      unit: 'mg',
    );
  }

  static String? _validatePositiveDouble(
    String? raw, {
    required String emptyMessage,
    required String label,
    required double max,
    required String unit,
  }) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return emptyMessage;
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid number.';
    }
    if (parsed <= 0) {
      return '$label must be greater than 0.';
    }
    if (parsed > max) {
      final maxLabel = max == max.roundToDouble() ? max.toInt().toString() : '$max';
      return '$label must be $maxLabel $unit or less.';
    }
    return null;
  }
}
