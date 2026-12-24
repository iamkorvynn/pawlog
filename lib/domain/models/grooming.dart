/// Category of grooming service performed or scheduled for a pet.
enum GroomingService {
  bath,
  brush,
  haircut,
  nailTrim,
  earClean,
  teethClean,
  deShed,
  fullGroom;

  String get storageKey {
    switch (this) {
      case GroomingService.bath:
        return 'bath';
      case GroomingService.brush:
        return 'brush';
      case GroomingService.haircut:
        return 'haircut';
      case GroomingService.nailTrim:
        return 'nail_trim';
      case GroomingService.earClean:
        return 'ear_clean';
      case GroomingService.teethClean:
        return 'teeth_clean';
      case GroomingService.deShed:
        return 'de_shed';
      case GroomingService.fullGroom:
        return 'full_groom';
    }
  }

  String get label {
    switch (this) {
      case GroomingService.bath:
        return 'Bath';
      case GroomingService.brush:
        return 'Brush';
      case GroomingService.haircut:
        return 'Haircut';
      case GroomingService.nailTrim:
        return 'Nail trim';
      case GroomingService.earClean:
        return 'Ear clean';
      case GroomingService.teethClean:
        return 'Teeth clean';
      case GroomingService.deShed:
        return 'De-shed';
      case GroomingService.fullGroom:
        return 'Full groom';
    }
  }

  /// Baseline interval in days between sessions for a medium-coated pet.
  int get defaultIntervalDays {
    switch (this) {
      case GroomingService.bath:
        return 30;
      case GroomingService.brush:
        return 7;
      case GroomingService.haircut:
        return 42;
      case GroomingService.nailTrim:
        return 21;
      case GroomingService.earClean:
        return 30;
      case GroomingService.teethClean:
        return 7;
      case GroomingService.deShed:
        return 30;
      case GroomingService.fullGroom:
        return 42;
    }
  }

  static GroomingService fromStorageKey(String? raw) {
    switch (raw) {
      case 'bath':
        return GroomingService.bath;
      case 'brush':
        return GroomingService.brush;
      case 'haircut':
        return GroomingService.haircut;
      case 'nail_trim':
        return GroomingService.nailTrim;
      case 'ear_clean':
        return GroomingService.earClean;
      case 'teeth_clean':
        return GroomingService.teethClean;
      case 'de_shed':
        return GroomingService.deShed;
      case 'full_groom':
        return GroomingService.fullGroom;
      default:
        return GroomingService.bath;
    }
  }

  static GroomingService? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in GroomingService.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Coat category used to scale baseline grooming intervals.
enum CoatType {
  short,
  medium,
  long,
  doubleCoat,
  curly,
  hairless;

  String get storageKey {
    switch (this) {
      case CoatType.short:
        return 'short';
      case CoatType.medium:
        return 'medium';
      case CoatType.long:
        return 'long';
      case CoatType.doubleCoat:
        return 'double_coat';
      case CoatType.curly:
        return 'curly';
      case CoatType.hairless:
        return 'hairless';
    }
  }

  String get label {
    switch (this) {
      case CoatType.short:
        return 'Short';
      case CoatType.medium:
        return 'Medium';
      case CoatType.long:
        return 'Long';
      case CoatType.doubleCoat:
        return 'Double coat';
      case CoatType.curly:
        return 'Curly';
      case CoatType.hairless:
        return 'Hairless';
    }
  }

  /// Multiplier applied to [GroomingService.defaultIntervalDays].
  double get intervalFactor {
    switch (this) {
      case CoatType.short:
        return 1.2;
      case CoatType.medium:
        return 1.0;
      case CoatType.long:
        return 0.7;
      case CoatType.doubleCoat:
        return 0.8;
      case CoatType.curly:
        return 0.75;
      case CoatType.hairless:
        return 1.5;
    }
  }

  static CoatType fromStorageKey(String? raw) {
    switch (raw) {
      case 'short':
        return CoatType.short;
      case 'medium':
        return CoatType.medium;
      case 'long':
        return CoatType.long;
      case 'double_coat':
        return CoatType.doubleCoat;
      case 'curly':
        return CoatType.curly;
      case 'hairless':
        return CoatType.hairless;
      default:
        return CoatType.medium;
    }
  }

  static CoatType? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in CoatType.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Immutable record of a single completed grooming session.
class GroomingLogRecord {
  const GroomingLogRecord({
    required this.id,
    required this.petId,
    required this.groomedAt,
    required this.service,
    this.cost,
    this.groomerName,
    this.nextDueAt,
    this.notes,
  });

  final int id;
  final int petId;
  final DateTime groomedAt;
  final GroomingService service;
  final double? cost;
  final String? groomerName;
  final DateTime? nextDueAt;
  final String? notes;
}

/// Immutable recurring grooming plan domain object.
class GroomingPlanRecord {
  const GroomingPlanRecord({
    required this.id,
    required this.petId,
    required this.service,
    required this.intervalDays,
    required this.coatType,
    this.lastGroomedAt,
    required this.nextDueAt,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int petId;
  final GroomingService service;
  final int intervalDays;
  final CoatType coatType;
  final DateTime? lastGroomedAt;
  final DateTime nextDueAt;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Returns whether this plan is past due on the calendar day of [date].
  ///
  /// Plans due on the same calendar day as [date] and inactive plans return
  /// `false`.
  bool isOverdueOn(DateTime date) {
    if (!isActive) return false;
    final day = DateTime.utc(date.year, date.month, date.day);
    final due = DateTime.utc(nextDueAt.year, nextDueAt.month, nextDueAt.day);
    return due.isBefore(day);
  }
}
