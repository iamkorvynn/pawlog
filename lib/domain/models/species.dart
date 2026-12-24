/// Species categories supported by PawLog.
enum PetSpecies {
  dog,
  cat,
  bird,
  fish,
  smallPet,
  other;

  String get storageKey {
    switch (this) {
      case PetSpecies.dog:
        return 'dog';
      case PetSpecies.cat:
        return 'cat';
      case PetSpecies.bird:
        return 'bird';
      case PetSpecies.fish:
        return 'fish';
      case PetSpecies.smallPet:
        return 'small_pet';
      case PetSpecies.other:
        return 'other';
    }
  }

  String get label {
    switch (this) {
      case PetSpecies.dog:
        return 'Dog';
      case PetSpecies.cat:
        return 'Cat';
      case PetSpecies.bird:
        return 'Bird';
      case PetSpecies.fish:
        return 'Fish';
      case PetSpecies.smallPet:
        return 'Small pet';
      case PetSpecies.other:
        return 'Other';
    }
  }

  static PetSpecies fromStorageKey(String? raw) {
    switch (raw) {
      case 'dog':
        return PetSpecies.dog;
      case 'cat':
        return PetSpecies.cat;
      case 'bird':
        return PetSpecies.bird;
      case 'fish':
        return PetSpecies.fish;
      case 'small_pet':
      case 'smallPet':
        return PetSpecies.smallPet;
      case 'other':
        return PetSpecies.other;
      default:
        return PetSpecies.other;
    }
  }

  /// Strict parser used by backup import validation. Returns null on unknown.
  static PetSpecies? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in PetSpecies.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}
