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
    this.targetWeightKg,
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
  final double? targetWeightKg;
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
    this.bodyConditionScore,
    this.notes,
  });

  final int id;
  final int petId;
  final DateTime recordedAt;
  final double weightKg;
  final int? bodyConditionScore;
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
    this.cost,
    this.batchNumber,
    this.manufacturer,
  });

  final int id;
  final int petId;
  final String title;
  final DateTime date;
  final DateTime? nextDueDate;
  final String? clinic;
  final String? notes;
  final bool isVaccine;
  final double? cost;
  final String? batchNumber;
  final String? manufacturer;
}

/// Persisted user preferences snapshot.
class UserPreferences {
  const UserPreferences({
    this.themeMode = AppThemeChoice.system,
    this.weightUnit = WeightUnit.kg,
    this.notificationsEnabled = false,
    this.onboardingCompleted = false,
    this.digestEnabled = false,
    this.digestHour = 8,
    this.digestMinute = 0,
    this.quietHoursEnabled = false,
    this.quietStartHour = 22,
    this.quietEndHour = 7,
    this.overdueAlertsEnabled = true,
    this.vaccineAlertsEnabled = true,
    this.documentAlertsEnabled = true,
    this.currencyCode = 'INR',
    this.monthlyBudget,
    this.reduceMotion = false,
    this.largeText = false,
  });

  final AppThemeChoice themeMode;
  final WeightUnit weightUnit;
  final bool notificationsEnabled;
  final bool onboardingCompleted;
  final bool digestEnabled;
  final int digestHour;
  final int digestMinute;
  final bool quietHoursEnabled;
  final int quietStartHour;
  final int quietEndHour;
  final bool overdueAlertsEnabled;
  final bool vaccineAlertsEnabled;
  final bool documentAlertsEnabled;
  final String currencyCode;
  final double? monthlyBudget;
  final bool reduceMotion;
  final bool largeText;

  UserPreferences copyWith({
    AppThemeChoice? themeMode,
    WeightUnit? weightUnit,
    bool? notificationsEnabled,
    bool? onboardingCompleted,
    bool? digestEnabled,
    int? digestHour,
    int? digestMinute,
    bool? quietHoursEnabled,
    int? quietStartHour,
    int? quietEndHour,
    bool? overdueAlertsEnabled,
    bool? vaccineAlertsEnabled,
    bool? documentAlertsEnabled,
    String? currencyCode,
    double? monthlyBudget,
    bool clearMonthlyBudget = false,
    bool? reduceMotion,
    bool? largeText,
  }) {
    return UserPreferences(
      themeMode: themeMode ?? this.themeMode,
      weightUnit: weightUnit ?? this.weightUnit,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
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
      currencyCode: currencyCode ?? this.currencyCode,
      monthlyBudget:
          clearMonthlyBudget ? null : (monthlyBudget ?? this.monthlyBudget),
      reduceMotion: reduceMotion ?? this.reduceMotion,
      largeText: largeText ?? this.largeText,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserPreferences &&
          themeMode == other.themeMode &&
          weightUnit == other.weightUnit &&
          notificationsEnabled == other.notificationsEnabled &&
          onboardingCompleted == other.onboardingCompleted &&
          digestEnabled == other.digestEnabled &&
          digestHour == other.digestHour &&
          digestMinute == other.digestMinute &&
          quietHoursEnabled == other.quietHoursEnabled &&
          quietStartHour == other.quietStartHour &&
          quietEndHour == other.quietEndHour &&
          overdueAlertsEnabled == other.overdueAlertsEnabled &&
          vaccineAlertsEnabled == other.vaccineAlertsEnabled &&
          documentAlertsEnabled == other.documentAlertsEnabled &&
          currencyCode == other.currencyCode &&
          monthlyBudget == other.monthlyBudget &&
          reduceMotion == other.reduceMotion &&
          largeText == other.largeText;

  @override
  int get hashCode => Object.hash(
        themeMode,
        weightUnit,
        notificationsEnabled,
        onboardingCompleted,
        digestEnabled,
        digestHour,
        digestMinute,
        quietHoursEnabled,
        quietStartHour,
        quietEndHour,
        overdueAlertsEnabled,
        vaccineAlertsEnabled,
        documentAlertsEnabled,
        currencyCode,
        monthlyBudget,
        reduceMotion,
        largeText,
      );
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
