/// Symptom categories tracked in a pet's health diary.
enum SymptomType {
  vomiting,
  diarrhea,
  coughing,
  sneezing,
  lethargy,
  appetiteLoss,
  itching,
  limping,
  fever,
  eyeDischarge,
  earScratching,
  excessiveThirst,
  other;

  String get storageKey {
    switch (this) {
      case SymptomType.vomiting:
        return 'vomiting';
      case SymptomType.diarrhea:
        return 'diarrhea';
      case SymptomType.coughing:
        return 'coughing';
      case SymptomType.sneezing:
        return 'sneezing';
      case SymptomType.lethargy:
        return 'lethargy';
      case SymptomType.appetiteLoss:
        return 'appetite_loss';
      case SymptomType.itching:
        return 'itching';
      case SymptomType.limping:
        return 'limping';
      case SymptomType.fever:
        return 'fever';
      case SymptomType.eyeDischarge:
        return 'eye_discharge';
      case SymptomType.earScratching:
        return 'ear_scratching';
      case SymptomType.excessiveThirst:
        return 'excessive_thirst';
      case SymptomType.other:
        return 'other';
    }
  }

  String get label {
    switch (this) {
      case SymptomType.vomiting:
        return 'Vomiting';
      case SymptomType.diarrhea:
        return 'Diarrhea';
      case SymptomType.coughing:
        return 'Coughing';
      case SymptomType.sneezing:
        return 'Sneezing';
      case SymptomType.lethargy:
        return 'Lethargy';
      case SymptomType.appetiteLoss:
        return 'Appetite loss';
      case SymptomType.itching:
        return 'Itching';
      case SymptomType.limping:
        return 'Limping';
      case SymptomType.fever:
        return 'Fever';
      case SymptomType.eyeDischarge:
        return 'Eye discharge';
      case SymptomType.earScratching:
        return 'Ear scratching';
      case SymptomType.excessiveThirst:
        return 'Excessive thirst';
      case SymptomType.other:
        return 'Other';
    }
  }

  static SymptomType fromStorageKey(String? raw) {
    switch (raw) {
      case 'vomiting':
        return SymptomType.vomiting;
      case 'diarrhea':
        return SymptomType.diarrhea;
      case 'coughing':
        return SymptomType.coughing;
      case 'sneezing':
        return SymptomType.sneezing;
      case 'lethargy':
        return SymptomType.lethargy;
      case 'appetite_loss':
      case 'appetiteLoss':
        return SymptomType.appetiteLoss;
      case 'itching':
        return SymptomType.itching;
      case 'limping':
        return SymptomType.limping;
      case 'fever':
        return SymptomType.fever;
      case 'eye_discharge':
      case 'eyeDischarge':
        return SymptomType.eyeDischarge;
      case 'ear_scratching':
      case 'earScratching':
        return SymptomType.earScratching;
      case 'excessive_thirst':
      case 'excessiveThirst':
        return SymptomType.excessiveThirst;
      case 'other':
        return SymptomType.other;
      default:
        return SymptomType.other;
    }
  }

  /// Strict parser used by backup import validation. Returns `null` on unknown.
  static SymptomType? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in SymptomType.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Owner-recorded intensity scale for an observed symptom entry.
enum Severity {
  mild(1),
  moderate(2),
  severe(3),
  critical(4);

  const Severity(this.level);

  /// Numeric level from `1` ([mild]) to `4` ([critical]).
  final int level;

  String get storageKey {
    switch (this) {
      case Severity.mild:
        return 'mild';
      case Severity.moderate:
        return 'moderate';
      case Severity.severe:
        return 'severe';
      case Severity.critical:
        return 'critical';
    }
  }

  String get label {
    switch (this) {
      case Severity.mild:
        return 'Mild';
      case Severity.moderate:
        return 'Moderate';
      case Severity.severe:
        return 'Severe';
      case Severity.critical:
        return 'Critical';
    }
  }

  static Severity fromStorageKey(String? raw) {
    switch (raw) {
      case 'mild':
        return Severity.mild;
      case 'moderate':
        return Severity.moderate;
      case 'severe':
        return Severity.severe;
      case 'critical':
        return Severity.critical;
      default:
        return Severity.mild;
    }
  }

  /// Returns the matching [Severity] for [level] in `1..4`, or `null`.
  static Severity? fromLevel(int level) {
    for (final value in Severity.values) {
      if (value.level == level) return value;
    }
    return null;
  }

  /// Strict parser used by backup import validation. Returns `null` on unknown.
  static Severity? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in Severity.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Observed appetite level logged alongside a health diary entry.
enum AppetiteLevel {
  normal,
  reduced,
  none,
  increased;

  String get storageKey {
    switch (this) {
      case AppetiteLevel.normal:
        return 'normal';
      case AppetiteLevel.reduced:
        return 'reduced';
      case AppetiteLevel.none:
        return 'none';
      case AppetiteLevel.increased:
        return 'increased';
    }
  }

  String get label {
    switch (this) {
      case AppetiteLevel.normal:
        return 'Normal';
      case AppetiteLevel.reduced:
        return 'Reduced';
      case AppetiteLevel.none:
        return 'None';
      case AppetiteLevel.increased:
        return 'Increased';
    }
  }

  static AppetiteLevel fromStorageKey(String? raw) {
    switch (raw) {
      case 'normal':
        return AppetiteLevel.normal;
      case 'reduced':
        return AppetiteLevel.reduced;
      case 'none':
        return AppetiteLevel.none;
      case 'increased':
        return AppetiteLevel.increased;
      default:
        return AppetiteLevel.normal;
    }
  }

  /// Strict parser used by backup import validation. Returns `null` on unknown.
  static AppetiteLevel? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in AppetiteLevel.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Observed energy level logged alongside a health diary entry.
enum EnergyLevel {
  normal,
  low,
  veryLow,
  hyperactive;

  String get storageKey {
    switch (this) {
      case EnergyLevel.normal:
        return 'normal';
      case EnergyLevel.low:
        return 'low';
      case EnergyLevel.veryLow:
        return 'very_low';
      case EnergyLevel.hyperactive:
        return 'hyperactive';
    }
  }

  String get label {
    switch (this) {
      case EnergyLevel.normal:
        return 'Normal';
      case EnergyLevel.low:
        return 'Low';
      case EnergyLevel.veryLow:
        return 'Very low';
      case EnergyLevel.hyperactive:
        return 'Hyperactive';
    }
  }

  static EnergyLevel fromStorageKey(String? raw) {
    switch (raw) {
      case 'normal':
        return EnergyLevel.normal;
      case 'low':
        return EnergyLevel.low;
      case 'very_low':
      case 'veryLow':
        return EnergyLevel.veryLow;
      case 'hyperactive':
        return EnergyLevel.hyperactive;
      default:
        return EnergyLevel.normal;
    }
  }

  /// Strict parser used by backup import validation. Returns `null` on unknown.
  static EnergyLevel? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in EnergyLevel.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Immutable health diary observation recorded by a pet owner.
///
/// Entries are for personal tracking and sharing with a veterinarian only.
class SymptomEntryRecord {
  const SymptomEntryRecord({
    required this.id,
    required this.petId,
    required this.observedAt,
    required this.symptom,
    required this.severity,
    this.appetite = AppetiteLevel.normal,
    this.energy = EnergyLevel.normal,
    this.temperatureC,
    this.vetContacted = false,
    this.notes,
  });

  final int id;
  final int petId;
  final DateTime observedAt;
  final SymptomType symptom;
  final Severity severity;
  final AppetiteLevel appetite;
  final EnergyLevel energy;
  final double? temperatureC;
  final bool vetContacted;
  final String? notes;

  /// Whether this entry warrants prompting the owner to contact their vet.
  ///
  /// Returns `true` when [severity] is [Severity.severe] or higher, or when
  /// [appetite] is [AppetiteLevel.none] combined with [energy] at
  /// [EnergyLevel.veryLow].
  bool get needsVetPrompt =>
      severity.level >= Severity.severe.level ||
      (appetite == AppetiteLevel.none && energy == EnergyLevel.veryLow);
}
