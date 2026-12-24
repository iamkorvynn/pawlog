/// Biological sex options for a pet profile.
enum PetSex {
  male,
  female,
  unknown;

  String get storageKey {
    switch (this) {
      case PetSex.male:
        return 'male';
      case PetSex.female:
        return 'female';
      case PetSex.unknown:
        return 'unknown';
    }
  }

  String get label {
    switch (this) {
      case PetSex.male:
        return 'Male';
      case PetSex.female:
        return 'Female';
      case PetSex.unknown:
        return 'Unknown';
    }
  }

  static PetSex fromStorageKey(String? raw) {
    switch (raw) {
      case 'male':
        return PetSex.male;
      case 'female':
        return PetSex.female;
      default:
        return PetSex.unknown;
    }
  }

  static PetSex? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in PetSex.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}
