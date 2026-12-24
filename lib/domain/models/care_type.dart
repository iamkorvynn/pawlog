/// Recurring and logged pet care types supported by PawLog.
enum CareType {
  feeding,
  walk,
  grooming,
  medication,
  vet,
  vaccine,
  fleaTick;

  String get storageKey {
    switch (this) {
      case CareType.feeding:
        return 'feeding';
      case CareType.walk:
        return 'walk';
      case CareType.grooming:
        return 'grooming';
      case CareType.medication:
        return 'medication';
      case CareType.vet:
        return 'vet';
      case CareType.vaccine:
        return 'vaccine';
      case CareType.fleaTick:
        return 'flea_tick';
    }
  }

  String get label {
    switch (this) {
      case CareType.feeding:
        return 'Feeding';
      case CareType.walk:
        return 'Walk';
      case CareType.grooming:
        return 'Grooming';
      case CareType.medication:
        return 'Medication';
      case CareType.vet:
        return 'Vet visit';
      case CareType.vaccine:
        return 'Vaccine';
      case CareType.fleaTick:
        return 'Flea & tick';
    }
  }

  String get shortLabel {
    switch (this) {
      case CareType.feeding:
        return 'Feed';
      case CareType.walk:
        return 'Walk';
      case CareType.grooming:
        return 'Groom';
      case CareType.medication:
        return 'Meds';
      case CareType.vet:
        return 'Vet';
      case CareType.vaccine:
        return 'Vaccine';
      case CareType.fleaTick:
        return 'Flea/Tick';
    }
  }

  String get completedVerb {
    switch (this) {
      case CareType.feeding:
        return 'Fed';
      case CareType.walk:
        return 'Walked';
      case CareType.grooming:
        return 'Groomed';
      case CareType.medication:
        return 'Medicated';
      case CareType.vet:
        return 'Vet checked';
      case CareType.vaccine:
        return 'Vaccinated';
      case CareType.fleaTick:
        return 'Treated';
    }
  }

  int get defaultIntervalDays {
    switch (this) {
      case CareType.feeding:
        return 1;
      case CareType.walk:
        return 1;
      case CareType.grooming:
        return 30;
      case CareType.medication:
        return 1;
      case CareType.vet:
        return 365;
      case CareType.vaccine:
        return 365;
      case CareType.fleaTick:
        return 30;
    }
  }

  static CareType fromStorageKey(String? raw) {
    switch (raw) {
      case 'feeding':
        return CareType.feeding;
      case 'walk':
        return CareType.walk;
      case 'grooming':
        return CareType.grooming;
      case 'medication':
        return CareType.medication;
      case 'vet':
        return CareType.vet;
      case 'vaccine':
        return CareType.vaccine;
      case 'flea_tick':
      case 'fleaTick':
        return CareType.fleaTick;
      default:
        return CareType.feeding;
    }
  }

  static CareType? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in CareType.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}
