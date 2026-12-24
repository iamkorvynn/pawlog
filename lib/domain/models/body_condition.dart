/// Nine-point veterinary body condition score (BCS) scale.
enum BodyCondition {
  emaciated,
  veryThin,
  thin,
  underweight,
  ideal,
  overweight,
  heavy,
  obese,
  severelyObese;

  /// Numeric 9-point score from `1` (emaciated) to `9` (severely obese).
  int get score {
    switch (this) {
      case BodyCondition.emaciated:
        return 1;
      case BodyCondition.veryThin:
        return 2;
      case BodyCondition.thin:
        return 3;
      case BodyCondition.underweight:
        return 4;
      case BodyCondition.ideal:
        return 5;
      case BodyCondition.overweight:
        return 6;
      case BodyCondition.heavy:
        return 7;
      case BodyCondition.obese:
        return 8;
      case BodyCondition.severelyObese:
        return 9;
    }
  }

  String get storageKey {
    switch (this) {
      case BodyCondition.emaciated:
        return 'emaciated';
      case BodyCondition.veryThin:
        return 'very_thin';
      case BodyCondition.thin:
        return 'thin';
      case BodyCondition.underweight:
        return 'underweight';
      case BodyCondition.ideal:
        return 'ideal';
      case BodyCondition.overweight:
        return 'overweight';
      case BodyCondition.heavy:
        return 'heavy';
      case BodyCondition.obese:
        return 'obese';
      case BodyCondition.severelyObese:
        return 'severely_obese';
    }
  }

  String get label {
    switch (this) {
      case BodyCondition.emaciated:
        return 'Emaciated';
      case BodyCondition.veryThin:
        return 'Very thin';
      case BodyCondition.thin:
        return 'Thin';
      case BodyCondition.underweight:
        return 'Underweight';
      case BodyCondition.ideal:
        return 'Ideal';
      case BodyCondition.overweight:
        return 'Overweight';
      case BodyCondition.heavy:
        return 'Heavy';
      case BodyCondition.obese:
        return 'Obese';
      case BodyCondition.severelyObese:
        return 'Severely obese';
    }
  }

  /// Whether this score falls in the ideal veterinary range (`4`–`5`).
  bool get isIdeal => score == 4 || score == 5;

  /// Whether this score warrants closer attention (`<= 3` or `>= 7`).
  bool get needsAttention => score <= 3 || score >= 7;

  /// Returns the matching [BodyCondition] for [score] in `1..9`, or `null`.
  static BodyCondition? fromScore(int? score) {
    if (score == null) return null;
    for (final value in BodyCondition.values) {
      if (value.score == score) return value;
    }
    return null;
  }

  /// Parses an exact [storageKey], returning `null` for any other input.
  static BodyCondition? tryParseStrict(String? raw) {
    if (raw == null) return null;
    for (final value in BodyCondition.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Immutable pet weight goal domain object (canonical weights stored in kg).
class WeightGoalRecord {
  const WeightGoalRecord({
    required this.id,
    required this.petId,
    required this.targetWeightKg,
    this.targetDate,
    required this.startWeightKg,
    required this.createdAt,
    this.isActive = true,
  });

  final int id;
  final int petId;
  final double targetWeightKg;
  final DateTime? targetDate;
  final double startWeightKg;
  final DateTime createdAt;
  final bool isActive;
}

/// Dated body condition score observation for a pet.
class BodyConditionEntry {
  const BodyConditionEntry({
    required this.id,
    required this.petId,
    required this.recordedAt,
    required this.score,
    this.notes,
  });

  final int id;
  final int petId;
  final DateTime recordedAt;
  final BodyCondition score;
  final String? notes;
}
