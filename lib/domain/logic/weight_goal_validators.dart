import 'date_utils.dart';

/// Pure inline validation functions for weight goals and body condition logs.
abstract final class WeightGoalValidators {
  static const double minWeightKg = 0.01;
  static const double maxWeightKg = 500.0;
  static const int minBodyConditionScore = 1;
  static const int maxBodyConditionScore = 9;

  /// Validates a species-agnostic weight in kg within `0.01..500`.
  static String? validateWeightKg(String? raw) {
    return _validateWeightRange(
      raw,
      emptyMessage: 'Enter a weight in kg.',
      label: 'Weight',
    );
  }

  /// Validates a goal target weight in kg within `0.01..500`.
  static String? validateTargetWeight(String? raw) {
    return _validateWeightRange(
      raw,
      emptyMessage: 'Enter a target weight in kg.',
      label: 'Target weight',
    );
  }

  /// Validates a 9-point body condition score integer (`1..9`).
  static String? validateBodyConditionScore(int? score) {
    if (score == null) {
      return 'Select a body condition score between $minBodyConditionScore and $maxBodyConditionScore.';
    }
    if (score < minBodyConditionScore || score > maxBodyConditionScore) {
      return 'Body condition score must be between $minBodyConditionScore and $maxBodyConditionScore.';
    }
    return null;
  }

  /// Validates that an optional [target] date is not before [created] (by day).
  static String? validateGoalDates(DateTime created, DateTime? target) {
    if (target == null) return null;
    if (PawDateUtils.dateOnly(target).isBefore(PawDateUtils.dateOnly(created))) {
      return 'Target date cannot be before the goal start date.';
    }
    return null;
  }

  static String? _validateWeightRange(
    String? raw, {
    required String emptyMessage,
    required String label,
  }) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return emptyMessage;
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid number.';
    }
    if (parsed < minWeightKg) {
      return '$label must be at least $minWeightKg kg.';
    }
    if (parsed > maxWeightKg) {
      return '$label must be ${maxWeightKg.toInt()} kg or less.';
    }
    return null;
  }
}
