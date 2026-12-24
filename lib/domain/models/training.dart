/// Category of training or behavioural skill practised with a pet.
enum TrainingCategory {
  obedience,
  tricks,
  socialisation,
  leashSkills,
  recall,
  behaviour,
  enrichment;

  String get storageKey {
    switch (this) {
      case TrainingCategory.obedience:
        return 'obedience';
      case TrainingCategory.tricks:
        return 'tricks';
      case TrainingCategory.socialisation:
        return 'socialisation';
      case TrainingCategory.leashSkills:
        return 'leash_skills';
      case TrainingCategory.recall:
        return 'recall';
      case TrainingCategory.behaviour:
        return 'behaviour';
      case TrainingCategory.enrichment:
        return 'enrichment';
    }
  }

  String get label {
    switch (this) {
      case TrainingCategory.obedience:
        return 'Obedience';
      case TrainingCategory.tricks:
        return 'Tricks';
      case TrainingCategory.socialisation:
        return 'Socialisation';
      case TrainingCategory.leashSkills:
        return 'Leash skills';
      case TrainingCategory.recall:
        return 'Recall';
      case TrainingCategory.behaviour:
        return 'Behaviour';
      case TrainingCategory.enrichment:
        return 'Enrichment';
    }
  }

  static TrainingCategory fromStorageKey(String? raw) {
    switch (raw) {
      case 'obedience':
        return TrainingCategory.obedience;
      case 'tricks':
        return TrainingCategory.tricks;
      case 'socialisation':
        return TrainingCategory.socialisation;
      case 'leash_skills':
        return TrainingCategory.leashSkills;
      case 'recall':
        return TrainingCategory.recall;
      case 'behaviour':
        return TrainingCategory.behaviour;
      case 'enrichment':
        return TrainingCategory.enrichment;
      default:
        return TrainingCategory.obedience;
    }
  }

  static TrainingCategory? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in TrainingCategory.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Proficiency level for a tracked training skill.
enum SkillLevel {
  beginner,
  learning,
  reliable,
  mastered;

  String get storageKey {
    switch (this) {
      case SkillLevel.beginner:
        return 'beginner';
      case SkillLevel.learning:
        return 'learning';
      case SkillLevel.reliable:
        return 'reliable';
      case SkillLevel.mastered:
        return 'mastered';
    }
  }

  String get label {
    switch (this) {
      case SkillLevel.beginner:
        return 'Beginner';
      case SkillLevel.learning:
        return 'Learning';
      case SkillLevel.reliable:
        return 'Reliable';
      case SkillLevel.mastered:
        return 'Mastered';
    }
  }

  /// Ordered proficiency rank (`1..4`) used for progress calculations.
  int get rank {
    switch (this) {
      case SkillLevel.beginner:
        return 1;
      case SkillLevel.learning:
        return 2;
      case SkillLevel.reliable:
        return 3;
      case SkillLevel.mastered:
        return 4;
    }
  }

  static SkillLevel fromStorageKey(String? raw) {
    switch (raw) {
      case 'beginner':
        return SkillLevel.beginner;
      case 'learning':
        return SkillLevel.learning;
      case 'reliable':
        return SkillLevel.reliable;
      case 'mastered':
        return SkillLevel.mastered;
      default:
        return SkillLevel.beginner;
    }
  }

  static SkillLevel? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in SkillLevel.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Immutable record of a single logged training or behaviour session.
class TrainingEntryRecord {
  const TrainingEntryRecord({
    required this.id,
    required this.petId,
    required this.trainedAt,
    required this.skill,
    required this.category,
    required this.durationMinutes,
    required this.successRate,
    this.isMilestone = false,
    this.notes,
  });

  final int id;
  final int petId;
  final DateTime trainedAt;
  final String skill;
  final TrainingCategory category;
  final int durationMinutes;

  /// Session success ratio in `0.0..1.0`.
  final double successRate;

  final bool isMilestone;
  final String? notes;
}

/// Immutable training goal targeting a [SkillLevel] for a single skill.
class TrainingGoalRecord {
  const TrainingGoalRecord({
    required this.id,
    required this.petId,
    required this.skill,
    required this.category,
    required this.targetLevel,
    this.targetDate,
    required this.currentLevel,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int petId;
  final String skill;
  final TrainingCategory category;
  final SkillLevel targetLevel;
  final DateTime? targetDate;
  final SkillLevel currentLevel;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Ratio of [currentLevel.rank] to [targetLevel.rank], clamped to `0.0..1.0`.
  double get progressRatio {
    final targetRank = targetLevel.rank;
    if (targetRank <= 0) return 0.0;
    return (currentLevel.rank / targetRank).clamp(0.0, 1.0);
  }
}
