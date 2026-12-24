/// Perceived exertion / pace category for a logged walk or play session.
enum WalkIntensity {
  gentle,
  moderate,
  brisk,
  play;

  String get storageKey {
    switch (this) {
      case WalkIntensity.gentle:
        return 'gentle';
      case WalkIntensity.moderate:
        return 'moderate';
      case WalkIntensity.brisk:
        return 'brisk';
      case WalkIntensity.play:
        return 'play';
    }
  }

  String get label {
    switch (this) {
      case WalkIntensity.gentle:
        return 'Gentle';
      case WalkIntensity.moderate:
        return 'Moderate';
      case WalkIntensity.brisk:
        return 'Brisk';
      case WalkIntensity.play:
        return 'Play';
    }
  }

  /// Approximate energy expenditure factor in kcal per kg of body weight per km.
  double get kcalPerKgPerKm {
    switch (this) {
      case WalkIntensity.gentle:
        return 0.8;
      case WalkIntensity.moderate:
        return 1.0;
      case WalkIntensity.brisk:
        return 1.2;
      case WalkIntensity.play:
        return 1.1;
    }
  }

  static WalkIntensity fromStorageKey(String? raw) {
    switch (raw) {
      case 'gentle':
        return WalkIntensity.gentle;
      case 'moderate':
        return WalkIntensity.moderate;
      case 'brisk':
        return WalkIntensity.brisk;
      case 'play':
        return WalkIntensity.play;
      default:
        return WalkIntensity.moderate;
    }
  }

  static WalkIntensity? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in WalkIntensity.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Immutable record of a single logged walk or outdoor exercise session.
class WalkLogRecord {
  const WalkLogRecord({
    required this.id,
    required this.petId,
    required this.startedAt,
    required this.durationMinutes,
    required this.distanceKm,
    this.intensity = WalkIntensity.moderate,
    this.routeNotes,
    this.notes,
  });

  final int id;
  final int petId;
  final DateTime startedAt;
  final int durationMinutes;
  final double distanceKm;
  final WalkIntensity intensity;
  final String? routeNotes;
  final String? notes;

  /// Average pace in minutes per kilometer, or `null` when duration or
  /// distance is non-positive or non-finite.
  double? get paceMinPerKm {
    if (!distanceKm.isFinite || distanceKm <= 0 || durationMinutes <= 0) {
      return null;
    }
    return durationMinutes / distanceKm;
  }

  /// Average speed in kilometers per hour, or `null` when duration is
  /// non-positive or distance is negative or non-finite.
  double? get speedKmh {
    if (!distanceKm.isFinite || distanceKm < 0 || durationMinutes <= 0) {
      return null;
    }
    return distanceKm / (durationMinutes / 60.0);
  }

  /// Timestamp when the walk finished based on [startedAt] and [durationMinutes].
  DateTime get endedAt => startedAt.add(Duration(minutes: durationMinutes));
}

/// Immutable weekly and daily exercise target for a pet.
class WalkGoalRecord {
  const WalkGoalRecord({
    required this.id,
    required this.petId,
    required this.weeklyDistanceKm,
    required this.weeklyMinutes,
    required this.dailyWalks,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int petId;
  final double weeklyDistanceKm;
  final int weeklyMinutes;
  final int dailyWalks;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
}
