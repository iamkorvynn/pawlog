import 'app_preferences.dart';
import 'care_type.dart';
import 'due_status.dart';
import 'pet_sex.dart';
import 'species.dart';

/// Immutable pet profile domain object.
class PetRecord {
  const PetRecord({
    required this.id,
    required this.name,
    required this.species,
    this.breed,
    this.sex = PetSex.unknown,
    this.dateOfBirth,
    this.weightKg,
    this.microchip,
    this.photoPath,
    this.notes,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final PetSpecies species;
  final String? breed;
  final PetSex sex;
  final DateTime? dateOfBirth;
  final double? weightKg;
  final String? microchip;
  final String? photoPath;
  final String? notes;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Immutable recurring care schedule domain object.
class CareScheduleRecord {
  const CareScheduleRecord({
    required this.id,
    required this.petId,
    required this.careType,
    this.label,
    required this.intervalDays,
    required this.startDate,
    this.lastCompletedAt,
    required this.nextDueAt,
    this.snoozedUntil,
    this.isEnabled = true,
  });

  final int id;
  final int petId;
  final CareType careType;
  final String? label;
  final int intervalDays;
  final DateTime startDate;
  final DateTime? lastCompletedAt;
  final DateTime nextDueAt;
  final DateTime? snoozedUntil;
  final bool isEnabled;

  String get displayTitle {
    final trimmed = label?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : careType.label;
  }

  /// Effective date used to evaluate overdue / due-today / upcoming status.
  DateTime get effectiveDueAt {
    final snooze = snoozedUntil;
    if (snooze != null && snooze.isAfter(nextDueAt)) {
      return snooze;
    }
    return nextDueAt;
  }
}

/// Historical record of a completed or skipped care action.
class CareLogRecord {
  const CareLogRecord({
    required this.id,
    required this.petId,
    this.scheduleId,
    required this.careType,
    this.label,
    required this.performedAt,
    this.notes,
    this.wasSkipped = false,
    this.previousDueAt,
    this.previousLastCompletedAt,
    this.previousSnoozedUntil,
  });

  final int id;
  final int petId;
  final int? scheduleId;
  final CareType careType;
  final String? label;
  final DateTime performedAt;
  final String? notes;
  final bool wasSkipped;
  final DateTime? previousDueAt;
  final DateTime? previousLastCompletedAt;
  final DateTime? previousSnoozedUntil;

  String get displayTitle {
    final trimmed = label?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : careType.label;
  }

  bool get canUndoSchedule => scheduleId != null && previousDueAt != null;
}

/// Dated weight measurement for a pet (canonical weight stored in kg).
class WeightEntryRecord {
  const WeightEntryRecord({
    required this.id,
    required this.petId,
    required this.recordedAt,
    required this.weightKg,
    this.notes,
  });

  final int id;
  final int petId;
  final DateTime recordedAt;
  final double weightKg;
  final String? notes;
}

/// Vet or vaccine record with optional next-due date.
class VetRecord {
  const VetRecord({
    required this.id,
    required this.petId,
    required this.title,
    required this.date,
    this.nextDueDate,
    this.clinic,
    this.notes,
    this.isVaccine = false,
  });

  final int id;
  final int petId;
  final String title;
  final DateTime date;
  final DateTime? nextDueDate;
  final String? clinic;
  final String? notes;
  final bool isVaccine;
}

/// Persisted user preferences snapshot.
class UserPreferences {
  const UserPreferences({
    this.themeMode = AppThemeChoice.system,
    this.weightUnit = WeightUnit.kg,
    this.notificationsEnabled = false,
    this.onboardingCompleted = false,
  });

  final AppThemeChoice themeMode;
  final WeightUnit weightUnit;
  final bool notificationsEnabled;
  final bool onboardingCompleted;

  UserPreferences copyWith({
    AppThemeChoice? themeMode,
    WeightUnit? weightUnit,
    bool? notificationsEnabled,
    bool? onboardingCompleted,
  }) {
    return UserPreferences(
      themeMode: themeMode ?? this.themeMode,
      weightUnit: weightUnit ?? this.weightUnit,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}

/// Computed view of a care schedule attached to its owning pet.
class ScheduledTask {
  const ScheduledTask({
    required this.pet,
    required this.schedule,
    required this.status,
    required this.daysDelta,
    required this.effectiveDueDate,
    required this.isSnoozed,
  });

  final PetRecord pet;
  final CareScheduleRecord schedule;
  final DueStatus status;

  /// Negative = overdue by N days, 0 = due today, positive = due in N days.
  final int daysDelta;
  final DateTime effectiveDueDate;
  final bool isSnoozed;
}

/// Aggregated summary for a pet row or detail header.
class PetWithSummary {
  const PetWithSummary({
    required this.pet,
    required this.schedules,
    required this.tasks,
    required this.overallStatus,
    required this.nextDueTask,
    required this.overdueCount,
    required this.dueTodayCount,
    required this.upcomingCount,
    required this.careCompletionRatio,
    required this.streakDays,
  });

  final PetRecord pet;
  final List<CareScheduleRecord> schedules;
  final List<ScheduledTask> tasks;
  final DueStatus overallStatus;
  final ScheduledTask? nextDueTask;
  final int overdueCount;
  final int dueTodayCount;
  final int upcomingCount;
  final double careCompletionRatio;
  final int streakDays;
}
