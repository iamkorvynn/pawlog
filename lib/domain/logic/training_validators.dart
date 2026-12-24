/// Pure inline validation functions for training session logs and goals.
abstract final class TrainingValidators {
  static const int maxSkillLength = 80;
  static const int minDurationMinutes = 1;
  static const int maxDurationMinutes = 240;
  static const double minSuccessRatePercent = 0.0;
  static const double maxSuccessRatePercent = 100.0;
  static const int maxNotesLength = 500;

  /// Validates a required skill name (max [maxSkillLength] characters).
  static String? validateSkill(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a skill name.';
    }
    if (trimmed.length > maxSkillLength) {
      return 'Skill name must be $maxSkillLength characters or fewer.';
    }
    return null;
  }

  /// Validates a required training duration in whole minutes (`1..240`
  /// inclusive).
  static String? validateDurationMinutes(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a duration in minutes.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number of minutes.';
    }
    if (parsed < minDurationMinutes || parsed > maxDurationMinutes) {
      return 'Duration must be between $minDurationMinutes and $maxDurationMinutes minutes.';
    }
    return null;
  }

  /// Validates a required success rate expressed as a percentage (`0..100`
  /// inclusive).
  static String? validateSuccessRate(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a success rate from 0 to 100%.';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid percentage.';
    }
    if (parsed < minSuccessRatePercent || parsed > maxSuccessRatePercent) {
      return 'Success rate must be between 0% and 100%.';
    }
    return null;
  }

  /// Validates optional training notes (max [maxNotesLength] characters).
  static String? validateNotes(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxNotesLength) {
      return 'Notes must be $maxNotesLength characters or fewer.';
    }
    return null;
  }
}
