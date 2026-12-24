/// Pure inline validation functions for household settings and bulk actions.
abstract final class HouseholdValidators {
  static const int minBulkSnoozeDays = 1;
  static const int maxBulkSnoozeDays = 30;
  static const int maxHouseholdNameLength = 60;

  static String? validateBulkSnoozeDays(int? days) {
    if (days == null) {
      return 'Enter a snooze duration between $minBulkSnoozeDays and $maxBulkSnoozeDays days.';
    }
    if (days < minBulkSnoozeDays || days > maxBulkSnoozeDays) {
      return 'Snooze duration must be between $minBulkSnoozeDays and $maxBulkSnoozeDays days.';
    }
    return null;
  }

  static String? validateHouseholdName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxHouseholdNameLength) {
      return 'Household name must be $maxHouseholdNameLength characters or fewer.';
    }
    return null;
  }
}
