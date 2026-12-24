/// Category of reminder generated for PawLog notifications and digests.
enum ReminderKind {
  digest,
  overdue,
  dueToday,
  vaccine,
  document,
  medication;

  String get storageKey {
    switch (this) {
      case ReminderKind.digest:
        return 'digest';
      case ReminderKind.overdue:
        return 'overdue';
      case ReminderKind.dueToday:
        return 'due_today';
      case ReminderKind.vaccine:
        return 'vaccine';
      case ReminderKind.document:
        return 'document';
      case ReminderKind.medication:
        return 'medication';
    }
  }

  String get label {
    switch (this) {
      case ReminderKind.digest:
        return 'Daily digest';
      case ReminderKind.overdue:
        return 'Overdue';
      case ReminderKind.dueToday:
        return 'Due today';
      case ReminderKind.vaccine:
        return 'Vaccine';
      case ReminderKind.document:
        return 'Document';
      case ReminderKind.medication:
        return 'Medication';
    }
  }

  static ReminderKind fromStorageKey(String? raw) {
    switch (raw) {
      case 'digest':
        return ReminderKind.digest;
      case 'overdue':
        return ReminderKind.overdue;
      case 'due_today':
      case 'dueToday':
        return ReminderKind.dueToday;
      case 'vaccine':
        return ReminderKind.vaccine;
      case 'document':
        return ReminderKind.document;
      case 'medication':
        return ReminderKind.medication;
      default:
        return ReminderKind.digest;
    }
  }

  /// Strict parser returning `null` for non-strings or unknown keys.
  static ReminderKind? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in ReminderKind.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Immutable user preferences controlling reminder digests and quiet hours.
class ReminderPreferences {
  const ReminderPreferences({
    this.digestEnabled = true,
    this.digestHour = 8,
    this.digestMinute = 0,
    this.quietHoursEnabled = true,
    this.quietStartHour = 22,
    this.quietEndHour = 7,
    this.overdueAlertsEnabled = true,
    this.vaccineAlertsEnabled = true,
    this.documentAlertsEnabled = true,
  });

  /// Canonical defaults: 08:00 digest, 22:00–07:00 quiet hours, alerts on.
  static const ReminderPreferences defaults = ReminderPreferences();

  final bool digestEnabled;
  final int digestHour;
  final int digestMinute;
  final bool quietHoursEnabled;
  final int quietStartHour;
  final int quietEndHour;
  final bool overdueAlertsEnabled;
  final bool vaccineAlertsEnabled;
  final bool documentAlertsEnabled;

  ReminderPreferences copyWith({
    bool? digestEnabled,
    int? digestHour,
    int? digestMinute,
    bool? quietHoursEnabled,
    int? quietStartHour,
    int? quietEndHour,
    bool? overdueAlertsEnabled,
    bool? vaccineAlertsEnabled,
    bool? documentAlertsEnabled,
  }) {
    return ReminderPreferences(
      digestEnabled: digestEnabled ?? this.digestEnabled,
      digestHour: digestHour ?? this.digestHour,
      digestMinute: digestMinute ?? this.digestMinute,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietStartHour: quietStartHour ?? this.quietStartHour,
      quietEndHour: quietEndHour ?? this.quietEndHour,
      overdueAlertsEnabled: overdueAlertsEnabled ?? this.overdueAlertsEnabled,
      vaccineAlertsEnabled: vaccineAlertsEnabled ?? this.vaccineAlertsEnabled,
      documentAlertsEnabled:
          documentAlertsEnabled ?? this.documentAlertsEnabled,
    );
  }

  /// Serializes preferences into a flat storage map.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      'digestEnabled': digestEnabled,
      'digestHour': digestHour,
      'digestMinute': digestMinute,
      'quietHoursEnabled': quietHoursEnabled,
      'quietStartHour': quietStartHour,
      'quietEndHour': quietEndHour,
      'overdueAlertsEnabled': overdueAlertsEnabled,
      'vaccineAlertsEnabled': vaccineAlertsEnabled,
      'documentAlertsEnabled': documentAlertsEnabled,
    };
  }

  /// Deserializes preferences tolerantly from a storage map.
  ///
  /// Missing, malformed, or out-of-range values fall back to [defaults].
  factory ReminderPreferences.fromMap(Map<Object?, Object?>? map) {
    if (map == null) return defaults;
    return ReminderPreferences(
      digestEnabled: _readBool(map['digestEnabled'], defaults.digestEnabled),
      digestHour: _readInt(
        map['digestHour'],
        fallback: defaults.digestHour,
        min: 0,
        max: 23,
      ),
      digestMinute: _readInt(
        map['digestMinute'],
        fallback: defaults.digestMinute,
        min: 0,
        max: 59,
      ),
      quietHoursEnabled: _readBool(
        map['quietHoursEnabled'],
        defaults.quietHoursEnabled,
      ),
      quietStartHour: _readInt(
        map['quietStartHour'],
        fallback: defaults.quietStartHour,
        min: 0,
        max: 23,
      ),
      quietEndHour: _readInt(
        map['quietEndHour'],
        fallback: defaults.quietEndHour,
        min: 0,
        max: 23,
      ),
      overdueAlertsEnabled: _readBool(
        map['overdueAlertsEnabled'],
        defaults.overdueAlertsEnabled,
      ),
      vaccineAlertsEnabled: _readBool(
        map['vaccineAlertsEnabled'],
        defaults.vaccineAlertsEnabled,
      ),
      documentAlertsEnabled: _readBool(
        map['documentAlertsEnabled'],
        defaults.documentAlertsEnabled,
      ),
    );
  }

  static bool _readBool(Object? raw, bool fallback) {
    if (raw is bool) return raw;
    if (raw is int) {
      if (raw == 1) return true;
      if (raw == 0) return false;
      return fallback;
    }
    if (raw is String) {
      final normalized = raw.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') return true;
      if (normalized == 'false' || normalized == '0') return false;
    }
    return fallback;
  }

  static int _readInt(
    Object? raw, {
    required int fallback,
    required int min,
    required int max,
  }) {
    int? parsed;
    if (raw is int) {
      parsed = raw;
    } else if (raw is double && raw.isFinite && raw == raw.truncateToDouble()) {
      parsed = raw.toInt();
    } else if (raw is String) {
      parsed = int.tryParse(raw.trim());
    }
    if (parsed == null || parsed < min || parsed > max) {
      return fallback;
    }
    return parsed;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReminderPreferences &&
        other.digestEnabled == digestEnabled &&
        other.digestHour == digestHour &&
        other.digestMinute == digestMinute &&
        other.quietHoursEnabled == quietHoursEnabled &&
        other.quietStartHour == quietStartHour &&
        other.quietEndHour == quietEndHour &&
        other.overdueAlertsEnabled == overdueAlertsEnabled &&
        other.vaccineAlertsEnabled == vaccineAlertsEnabled &&
        other.documentAlertsEnabled == documentAlertsEnabled;
  }

  @override
  int get hashCode => Object.hash(
        digestEnabled,
        digestHour,
        digestMinute,
        quietHoursEnabled,
        quietStartHour,
        quietEndHour,
        overdueAlertsEnabled,
        vaccineAlertsEnabled,
        documentAlertsEnabled,
      );
}

/// Immutable scheduled reminder payload ready for notification delivery.
class ReminderItem {
  const ReminderItem({
    required this.kind,
    this.petId,
    required this.title,
    required this.body,
    required this.scheduledFor,
    this.priority = 0,
  });

  final ReminderKind kind;
  final int? petId;
  final String title;
  final String body;
  final DateTime scheduledFor;
  final int priority;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReminderItem &&
        other.kind == kind &&
        other.petId == petId &&
        other.title == title &&
        other.body == body &&
        other.scheduledFor == scheduledFor &&
        other.priority == priority;
  }

  @override
  int get hashCode => Object.hash(
        kind,
        petId,
        title,
        body,
        scheduledFor,
        priority,
      );
}
