import '../models/training.dart';

/// Pure curriculum, session-duration, progression, and rest-day planner for
/// pet training.
abstract final class TrainingPlanner {
  static const double levelUpSuccessThreshold = 0.85;
  static const int levelUpMinSessions = 5;
  static const int maxSkillSuggestions = 5;

  /// Returns the ordered built-in curriculum skills for [category].
  static List<String> curriculumFor(TrainingCategory category) {
    switch (category) {
      case TrainingCategory.obedience:
        return const [
          'Sit',
          'Down',
          'Stay',
          'Leave it',
          'Drop it',
          'Wait at doors',
          'Settle on mat',
          'Heel',
        ];
      case TrainingCategory.tricks:
        return const [
          'Touch',
          'Paw',
          'Spin',
          'Roll over',
          'Play dead',
          'Bow',
          'Wave',
          'Weave',
        ];
      case TrainingCategory.socialisation:
        return const [
          'Calm greetings',
          'Body handling',
          'Novel surfaces',
          'Household sounds',
          'Passing dogs calmly',
          'Crate comfort',
          'Vet table calm',
        ];
      case TrainingCategory.leashSkills:
        return const [
          'Loose leash indoors',
          'Check-in on leash',
          'U-turn cue',
          'Side walking',
          'Stop and sit',
          'Distraction passing',
          'Calm curb pause',
        ];
      case TrainingCategory.recall:
        return const [
          'Name response',
          'Indoor recall',
          'Long-line recall',
          'Whistle recall',
          'Recall from play',
          'Emergency stop',
          'Distracted recall',
        ];
      case TrainingCategory.behaviour:
        return const [
          'Default settle',
          'Impulse control',
          'No jumping',
          'Quiet cue',
          'Place command',
          'Resource trade',
          'Alone-time calm',
        ];
      case TrainingCategory.enrichment:
        return const [
          'Find it',
          'Snuffle mat search',
          'Cup shell game',
          'Scent trail',
          'Puzzle feeder',
          'Hide and seek',
          'Shaping box',
        ];
    }
  }

  /// Recommends a focused training session length in minutes based on
  /// [category] and optional pet [ageMonths].
  ///
  /// Throws [ArgumentError] when [ageMonths] is negative.
  static int suggestedSessionMinutes({
    int? ageMonths,
    required TrainingCategory category,
  }) {
    if (ageMonths != null && ageMonths < 0) {
      throw ArgumentError.value(
        ageMonths,
        'ageMonths',
        'Must be non-negative.',
      );
    }

    final base = _baseMinutesFor(category);
    if (ageMonths == null) return base;

    if (ageMonths < 6) {
      return _clampInt((base * 0.5).round(), 5, 10);
    }
    if (ageMonths < 12) {
      return _clampInt((base * 0.75).round(), 8, 15);
    }
    if (ageMonths >= 84) {
      return _clampInt((base * 0.75).round(), 8, 15);
    }
    return base;
  }

  /// Returns up to [maxSkillSuggestions] (5) upcoming skills from the built-in
  /// curriculum for [category], excluding any skill in [masteredSkills]
  /// (trimmed and case-insensitive).
  static List<String> nextSkillSuggestions({
    required List<String> masteredSkills,
    required TrainingCategory category,
  }) {
    final mastered = <String>{
      for (final skill in masteredSkills)
        if (skill.trim().isNotEmpty) skill.trim().toLowerCase(),
    };

    final suggestions = <String>[];
    for (final skill in curriculumFor(category)) {
      if (mastered.contains(skill.toLowerCase())) continue;
      suggestions.add(skill);
      if (suggestions.length == maxSkillSuggestions) break;
    }
    return suggestions;
  }

  /// Returns whether a skill is ready to advance to the next [SkillLevel].
  ///
  /// Requires a finite [averageSuccessRate] of at least `0.85` and at least
  /// `5` sessions at the current level.
  static bool shouldLevelUp({
    required double averageSuccessRate,
    required int sessionsAtLevel,
  }) {
    return averageSuccessRate.isFinite &&
        averageSuccessRate >= levelUpSuccessThreshold &&
        sessionsAtLevel >= levelUpMinSessions;
  }

  /// Returns concise pacing and rest-day guidance from weekly training volume.
  static String restDayAdvice({
    required int sessionsThisWeek,
    required int totalMinutesThisWeek,
  }) {
    if (sessionsThisWeek <= 0 && totalMinutesThisWeek <= 0) {
      return 'No sessions logged this week yet — start with a short, upbeat session when you are ready.';
    }
    if (sessionsThisWeek >= 10 || totalMinutesThisWeek >= 180) {
      return 'High training volume this week — schedule a full rest day with light decompression walks and sleep.';
    }
    if (sessionsThisWeek >= 6 || totalMinutesThisWeek >= 120) {
      return 'Solid week so far — consider a lighter enrichment or rest day tomorrow to help learning stick.';
    }
    if (sessionsThisWeek >= 3 || totalMinutesThisWeek >= 45) {
      return 'Balanced pace this week — keep alternating focused practice with relaxed play.';
    }
    return 'Light week so far — another brief session tomorrow fits comfortably.';
  }

  static int _baseMinutesFor(TrainingCategory category) {
    switch (category) {
      case TrainingCategory.obedience:
        return 15;
      case TrainingCategory.tricks:
        return 10;
      case TrainingCategory.socialisation:
        return 15;
      case TrainingCategory.leashSkills:
        return 20;
      case TrainingCategory.recall:
        return 15;
      case TrainingCategory.behaviour:
        return 15;
      case TrainingCategory.enrichment:
        return 15;
    }
  }

  static int _clampInt(int value, int min, int max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }
}
