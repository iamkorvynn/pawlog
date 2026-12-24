import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/care_repository.dart';
import '../data/pawlog_repository.dart';
import '../domain/logic/backup_serializer.dart';
import '../domain/logic/pet_query.dart';
import '../domain/logic/schedule_calculator.dart';
import '../domain/logic/stats_calculator.dart';
import '../domain/logic/weight_trends.dart';
import '../domain/models/app_preferences.dart';
import '../domain/models/care_type.dart';
import '../domain/models/due_status.dart';
import '../domain/models/pet_records.dart';
import '../domain/models/body_condition.dart';
import '../domain/models/feeding.dart';
import '../domain/models/grooming.dart';
import '../domain/models/health_diary.dart';
import '../domain/models/medication.dart';
import '../domain/models/pet_document.dart';
import '../domain/models/reminder_preferences.dart';
import '../domain/models/saved_filter.dart';
import '../domain/models/species.dart';
import '../domain/models/training.dart';
import '../domain/models/vet_visit.dart';
import '../domain/models/walk.dart';

/// Reactive application controller exposing derived PawLog state to the UI.
class PawLogController extends ChangeNotifier {
  PawLogController(
    this.repository, {
    DateTime Function()? clock,
    CareRepository? careRepository,
  })  : _clock = clock ?? DateTime.now,
        care = careRepository ??
            CareRepository(repository.db, clock: clock) {
    _subscribe();
  }

  final PawLogRepository repository;

  /// Care-expansion repository (medication, feeding, walks, and more).
  final CareRepository care;
  final DateTime Function() _clock;

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  List<PetRecord> _pets = const [];
  List<CareScheduleRecord> _schedules = const [];
  List<CareLogRecord> _logs = const [];
  List<WeightEntryRecord> _weights = const [];
  List<VetRecord> _vetRecords = const [];
  UserPreferences _preferences = const UserPreferences();

  /// Latest locally-applied preferences awaiting stream confirmation; stale
  /// stream emissions must not overwrite newer local state.
  UserPreferences? _pendingPreferences;
  List<MedicationPlanRecord> _medicationPlans = const [];
  List<MedicationDoseRecord> _medicationDoses = const [];
  List<FeedingPlanRecord> _feedingPlans = const [];
  List<MealLogRecord> _mealLogs = const [];
  List<WalkGoalRecord> _walkGoals = const [];
  List<WalkLogRecord> _walkLogs = const [];
  List<GroomingPlanRecord> _groomingPlans = const [];
  List<GroomingLogRecord> _groomingLogs = const [];
  List<VetAppointmentRecord> _vetAppointments = const [];
  List<CostEntryRecord> _costEntries = const [];
  List<SymptomEntryRecord> _symptomEntries = const [];
  List<TrainingGoalRecord> _trainingGoals = const [];
  List<TrainingEntryRecord> _trainingEntries = const [];
  List<PetDocumentRecord> _petDocuments = const [];
  List<SavedFilterRecord> _savedFilters = const [];
  List<PhotoEntryRecord> _photoEntries = const [];
  List<WeightGoalRecord> _weightGoals = const [];
  List<BodyConditionEntry> _bodyConditionEntries = const [];
  bool _isLoaded = false;
  int _loadedMask = 0;
  final Completer<void> _loadedCompleter = Completer<void>();

  /// Completes once all six initial Drift streams have emitted.
  Future<void> get initialized => _loadedCompleter.future;

  void _subscribe() {
    _subscriptions.add(
      repository.watchPets().listen((data) {
        _pets = data;
        _markLoaded(1);
      }),
    );
    _subscriptions.add(
      repository.watchSchedules().listen((data) {
        _schedules = data;
        _markLoaded(2);
      }),
    );
    _subscriptions.add(
      repository.watchLogs().listen((data) {
        _logs = data;
        _markLoaded(4);
      }),
    );
    _subscriptions.add(
      repository.watchWeights().listen((data) {
        _weights = data;
        _markLoaded(8);
      }),
    );
    _subscriptions.add(
      repository.watchVetRecords().listen((data) {
        _vetRecords = data;
        _markLoaded(16);
      }),
    );
    _subscriptions.add(
      repository.watchSettings().listen((data) {
        final pending = _pendingPreferences;
        if (pending != null && data != pending) {
          _markLoaded(32);
          return;
        }
        _pendingPreferences = null;
        _preferences = data;
        _markLoaded(32);
      }),
    );
    _subscribeCare();
  }

  void _subscribeCare() {
    void listen<T>(Stream<List<T>> stream, void Function(List<T>) assign) {
      _subscriptions.add(stream.listen((data) {
        assign(data);
        notifyListeners();
      }));
    }

    listen(care.watchMedicationPlans(), (d) => _medicationPlans = d);
    listen(care.watchMedicationDoses(), (d) => _medicationDoses = d);
    listen(care.watchFeedingPlans(), (d) => _feedingPlans = d);
    listen(care.watchMealLogs(), (d) => _mealLogs = d);
    listen(care.watchWalkGoals(), (d) => _walkGoals = d);
    listen(care.watchWalkLogs(), (d) => _walkLogs = d);
    listen(care.watchGroomingPlans(), (d) => _groomingPlans = d);
    listen(care.watchGroomingLogs(), (d) => _groomingLogs = d);
    listen(care.watchVetAppointments(), (d) => _vetAppointments = d);
    listen(care.watchCostEntries(), (d) => _costEntries = d);
    listen(care.watchSymptomEntries(), (d) => _symptomEntries = d);
    listen(care.watchTrainingGoals(), (d) => _trainingGoals = d);
    listen(care.watchTrainingEntries(), (d) => _trainingEntries = d);
    listen(care.watchPetDocuments(), (d) => _petDocuments = d);
    listen(care.watchSavedFilters(), (d) => _savedFilters = d);
    listen(care.watchPhotoEntries(), (d) => _photoEntries = d);
    listen(care.watchWeightGoals(), (d) => _weightGoals = d);
    listen(care.watchBodyConditionEntries(),
        (d) => _bodyConditionEntries = d);
  }

  void _markLoaded(int bit) {
    _loadedMask |= bit;
    if (_loadedMask == 63) {
      _isLoaded = true;
      if (!_loadedCompleter.isCompleted) {
        _loadedCompleter.complete();
      }
    }
    notifyListeners();
  }

  DateTime get now => _clock();
  bool get isLoaded => _isLoaded;

  List<PetRecord> get pets => _pets;
  List<PetRecord> get activePets => _pets.where((p) => !p.isArchived).toList();
  List<CareScheduleRecord> get schedules => _schedules;
  List<CareLogRecord> get logs => _logs;
  List<WeightEntryRecord> get weights => _weights;
  List<VetRecord> get vetRecords => _vetRecords;
  UserPreferences get preferences => _preferences;
  List<MedicationPlanRecord> get medicationPlans => _medicationPlans;
  List<MedicationDoseRecord> get medicationDoses => _medicationDoses;
  List<FeedingPlanRecord> get feedingPlans => _feedingPlans;
  List<MealLogRecord> get mealLogs => _mealLogs;
  List<WalkGoalRecord> get walkGoals => _walkGoals;
  List<WalkLogRecord> get walkLogs => _walkLogs;
  List<GroomingPlanRecord> get groomingPlans => _groomingPlans;
  List<GroomingLogRecord> get groomingLogs => _groomingLogs;
  List<VetAppointmentRecord> get vetAppointments => _vetAppointments;
  List<CostEntryRecord> get costEntries => _costEntries;
  List<SymptomEntryRecord> get symptomEntries => _symptomEntries;
  List<TrainingGoalRecord> get trainingGoals => _trainingGoals;
  List<TrainingEntryRecord> get trainingEntries => _trainingEntries;
  List<PetDocumentRecord> get petDocuments => _petDocuments;
  List<SavedFilterRecord> get savedFilters => _savedFilters;
  List<PhotoEntryRecord> get photoEntries => _photoEntries;
  List<WeightGoalRecord> get weightGoals => _weightGoals;
  List<BodyConditionEntry> get bodyConditionEntries =>
      _bodyConditionEntries;

  /// Reminder preferences derived from persisted settings.
  ReminderPreferences get reminderPreferences => ReminderPreferences(
        digestEnabled: _preferences.digestEnabled,
        digestHour: _preferences.digestHour,
        digestMinute: _preferences.digestMinute,
        quietHoursEnabled: _preferences.quietHoursEnabled,
        quietStartHour: _preferences.quietStartHour,
        quietEndHour: _preferences.quietEndHour,
        overdueAlertsEnabled: _preferences.overdueAlertsEnabled,
        vaccineAlertsEnabled: _preferences.vaccineAlertsEnabled,
        documentAlertsEnabled: _preferences.documentAlertsEnabled,
      );

  List<MedicationPlanRecord> medicationPlansForPet(int petId) =>
      _medicationPlans.where((e) => e.petId == petId).toList();
  List<MedicationDoseRecord> medicationDosesForPet(int petId) =>
      _medicationDoses.where((e) => e.petId == petId).toList();
  List<MealLogRecord> mealLogsForPet(int petId) =>
      _mealLogs.where((e) => e.petId == petId).toList();
  List<WalkLogRecord> walkLogsForPet(int petId) =>
      _walkLogs.where((e) => e.petId == petId).toList();
  List<GroomingPlanRecord> groomingPlansForPet(int petId) =>
      _groomingPlans.where((e) => e.petId == petId).toList();
  List<GroomingLogRecord> groomingLogsForPet(int petId) =>
      _groomingLogs.where((e) => e.petId == petId).toList();
  List<VetAppointmentRecord> vetAppointmentsForPet(int petId) =>
      _vetAppointments.where((e) => e.petId == petId).toList();
  List<CostEntryRecord> costEntriesForPet(int petId) =>
      _costEntries.where((e) => e.petId == petId).toList();
  List<SymptomEntryRecord> symptomEntriesForPet(int petId) =>
      _symptomEntries.where((e) => e.petId == petId).toList();
  List<TrainingEntryRecord> trainingEntriesForPet(int petId) =>
      _trainingEntries.where((e) => e.petId == petId).toList();
  List<TrainingGoalRecord> trainingGoalsForPet(int petId) =>
      _trainingGoals.where((e) => e.petId == petId).toList();
  List<PetDocumentRecord> petDocumentsForPet(int petId) =>
      _petDocuments.where((e) => e.petId == petId).toList();
  List<PhotoEntryRecord> photoEntriesForPet(int petId) =>
      _photoEntries.where((e) => e.petId == petId).toList();
  List<BodyConditionEntry> bodyConditionForPet(int petId) =>
      _bodyConditionEntries.where((e) => e.petId == petId).toList();

  WeightGoalRecord? activeWeightGoalForPet(int petId) {
    for (final goal in _weightGoals) {
      if (goal.petId == petId && goal.isActive) return goal;
    }
    return null;
  }

  FeedingPlanRecord? activeFeedingPlanForPet(int petId) {
    for (final plan in _feedingPlans) {
      if (plan.petId == petId && plan.isActive) return plan;
    }
    return null;
  }

  WalkGoalRecord? activeWalkGoalForPet(int petId) {
    for (final goal in _walkGoals) {
      if (goal.petId == petId && goal.isActive) return goal;
    }
    return null;
  }

  ThemeMode get themeMode {
    switch (_preferences.themeMode) {
      case AppThemeChoice.system:
        return ThemeMode.system;
      case AppThemeChoice.light:
        return ThemeMode.light;
      case AppThemeChoice.dark:
        return ThemeMode.dark;
    }
  }

  WeightUnit get weightUnit => _preferences.weightUnit;

  PetRecord? petById(int id) {
    for (final p in _pets) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<PetWithSummary> get petSummaries => _pets
      .map(
        (p) => ScheduleCalculator.summarizePet(
          p,
          _schedules,
          _logs,
          now: now,
        ),
      )
      .toList();

  PetWithSummary? summaryForPet(int petId) {
    final pet = petById(petId);
    if (pet == null) return null;
    return ScheduleCalculator.summarizePet(pet, _schedules, _logs, now: now);
  }

  List<ScheduledTask> get activeTasks =>
      ScheduleCalculator.allActiveTasks(_pets, _schedules, now: now);

  Map<DueStatus, List<ScheduledTask>> get groupedActiveTasks =>
      ScheduleCalculator.groupByStatus(activeTasks);

  List<ScheduledTask> get urgentTasks =>
      activeTasks.where((t) => t.status.isActionable).toList();

  int get overdueCount =>
      activeTasks.where((t) => t.status == DueStatus.overdue).length;

  int get dueTodayCount =>
      activeTasks.where((t) => t.status == DueStatus.dueToday).length;

  int get doneTodayCount => StatsCalculator.completedOnDay(_logs, day: now);

  Map<PetSpecies, int> get speciesCounts =>
      PetQueryEngine.countBySpecies(_pets);

  List<PetWithSummary> queryPets(PetFilter filter) =>
      PetQueryEngine.apply(petSummaries, filter);

  List<CareLogRecord> logsForPet(int petId, {CareType? careType}) => _logs
      .where((l) =>
          l.petId == petId && (careType == null || l.careType == careType))
      .toList();

  List<WeightEntryRecord> weightsForPet(int petId) =>
      _weights.where((w) => w.petId == petId).toList()
        ..sort((a, b) {
          final cmp = b.recordedAt.compareTo(a.recordedAt);
          if (cmp != 0) return cmp;
          return b.id.compareTo(a.id);
        });

  WeightTrendSummary weightTrendForPet(int petId) =>
      WeightTrends.summarize(weightsForPet(petId));

  List<VetRecord> vetRecordsForPet(int petId) =>
      _vetRecords.where((v) => v.petId == petId).toList()
        ..sort((a, b) {
          final cmp = b.date.compareTo(a.date);
          if (cmp != 0) return cmp;
          return b.id.compareTo(a.id);
        });

  CareStatsSummary statsSummary({CareType? filterType}) =>
      StatsCalculator.summarize(_logs, now: now, filterType: filterType);

  // ---------------------------------------------------------------------------
  // Mutations
  // ---------------------------------------------------------------------------

  Future<int> createPet(PetDraft draft) => repository.createPet(draft);

  Future<void> updatePet(int petId, PetDraft draft) =>
      repository.updatePet(petId, draft);

  Future<void> setPetArchived(int petId, {required bool archived}) =>
      repository.setPetArchived(petId, archived: archived);

  Future<PawLogBackup?> deletePetWithSnapshot(int petId) async {
    final snapshot = await repository.snapshotSinglePet(petId);
    await repository.deletePet(petId);
    return snapshot;
  }

  Future<void> restorePetSnapshot(PawLogBackup snapshot) =>
      repository.restorePetSnapshot(snapshot);

  Future<int> createSchedule(CareScheduleDraft draft) =>
      repository.createSchedule(draft);

  Future<void> updateSchedule(int scheduleId, CareScheduleDraft draft) =>
      repository.updateSchedule(scheduleId, draft);

  Future<void> deleteSchedule(int scheduleId) =>
      repository.deleteSchedule(scheduleId);

  Future<int> completeSchedule({
    required int scheduleId,
    DateTime? performedAt,
    String? notes,
  }) =>
      repository.completeSchedule(
        scheduleId: scheduleId,
        performedAt: performedAt,
        notes: notes,
      );

  Future<int> skipSchedule({
    required int scheduleId,
    DateTime? performedAt,
    String? notes,
  }) =>
      repository.skipSchedule(
        scheduleId: scheduleId,
        performedAt: performedAt,
        notes: notes,
      );

  Future<void> snoozeSchedule({
    required int scheduleId,
    required int days,
  }) =>
      repository.snoozeSchedule(scheduleId: scheduleId, days: days);

  Future<int> addAdHocCareLog({
    required int petId,
    required CareType careType,
    String? label,
    DateTime? performedAt,
    String? notes,
  }) =>
      repository.addAdHocCareLog(
        petId: petId,
        careType: careType,
        label: label,
        performedAt: performedAt,
        notes: notes,
      );

  Future<bool> undoCareLog(int logId) => repository.undoCareLog(logId);

  Future<int> addWeightEntry({
    required int petId,
    required double weightKg,
    DateTime? recordedAt,
    String? notes,
    int? bodyConditionScore,
  }) =>
      repository.addWeightEntry(
        petId: petId,
        weightKg: weightKg,
        recordedAt: recordedAt,
        notes: notes,
        bodyConditionScore: bodyConditionScore,
      );

  Future<void> deleteWeightEntry(int entryId) =>
      repository.deleteWeightEntry(entryId);

  Future<int> createVetRecord(VetRecordDraft draft) =>
      repository.createVetRecord(draft);

  Future<void> updateVetRecord(int id, VetRecordDraft draft) =>
      repository.updateVetRecord(id, draft);

  Future<void> deleteVetRecord(int id) => repository.deleteVetRecord(id);

  /// Applies preferences locally first so rapid sequential setters compose
  /// instead of overwriting each other with stale stream state.
  Future<void> _updatePreferences(UserPreferences next) {
    _preferences = next;
    _pendingPreferences = next;
    notifyListeners();
    return repository.updateSettings(next);
  }

  Future<void> setThemeMode(AppThemeChoice mode) =>
      _updatePreferences(_preferences.copyWith(themeMode: mode));

  Future<void> setWeightUnit(WeightUnit unit) =>
      _updatePreferences(_preferences.copyWith(weightUnit: unit));

  Future<void> setNotificationsEnabled(bool enabled) => _updatePreferences(_preferences.copyWith(notificationsEnabled: enabled));

  Future<void> completeOnboarding() => _updatePreferences(_preferences.copyWith(onboardingCompleted: true));

  Future<String> exportBackupJson() => repository.exportBackupJson();

  Future<PawLogBackup> importBackupJson(String jsonText) =>
      repository.importBackupJson(jsonText);

  Future<void> clearAllData({bool resetOnboarding = false}) =>
      repository.clearAllData(resetOnboarding: resetOnboarding);

  // ---------------------------------------------------------------------------
  // Care-expansion mutations
  // ---------------------------------------------------------------------------

  Future<int> createMedicationPlan(MedicationPlanRecord plan) =>
      care.createMedicationPlan(plan);
  Future<void> updateMedicationPlan(MedicationPlanRecord plan) =>
      care.updateMedicationPlan(plan);
  Future<void> deleteMedicationPlan(int id) => care.deleteMedicationPlan(id);
  Future<int> logMedicationDose(MedicationDoseRecord dose) =>
      care.logMedicationDose(dose);
  Future<void> deleteMedicationDose(int id) => care.deleteMedicationDose(id);

  Future<int> createFeedingPlan(FeedingPlanRecord plan) =>
      care.createFeedingPlan(plan);
  Future<void> updateFeedingPlan(FeedingPlanRecord plan) =>
      care.updateFeedingPlan(plan);
  Future<void> deleteFeedingPlan(int id) => care.deleteFeedingPlan(id);
  Future<int> logMeal(MealLogRecord meal) => care.logMeal(meal);
  Future<void> deleteMealLog(int id) => care.deleteMealLog(id);

  Future<int> createWalkGoal(WalkGoalRecord goal) => care.createWalkGoal(goal);
  Future<void> updateWalkGoal(WalkGoalRecord goal) => care.updateWalkGoal(goal);
  Future<void> deleteWalkGoal(int id) => care.deleteWalkGoal(id);
  Future<int> logWalk(WalkLogRecord walk) => care.logWalk(walk);
  Future<void> deleteWalkLog(int id) => care.deleteWalkLog(id);

  Future<int> createGroomingPlan(GroomingPlanRecord plan) =>
      care.createGroomingPlan(plan);
  Future<void> updateGroomingPlan(GroomingPlanRecord plan) =>
      care.updateGroomingPlan(plan);
  Future<void> deleteGroomingPlan(int id) => care.deleteGroomingPlan(id);
  Future<int> logGrooming(GroomingLogRecord log, {int? planId}) =>
      care.logGrooming(log, planId: planId);
  Future<void> deleteGroomingLog(int id) => care.deleteGroomingLog(id);

  Future<int> createVetAppointment(VetAppointmentRecord appt) =>
      care.createVetAppointment(appt);
  Future<void> updateVetAppointment(VetAppointmentRecord appt) =>
      care.updateVetAppointment(appt);
  Future<void> deleteVetAppointment(int id) => care.deleteVetAppointment(id);
  Future<int> addCostEntry(CostEntryRecord entry) => care.addCostEntry(entry);
  Future<void> deleteCostEntry(int id) => care.deleteCostEntry(id);

  Future<int> addSymptomEntry(SymptomEntryRecord entry) =>
      care.addSymptomEntry(entry);
  Future<void> updateSymptomEntry(SymptomEntryRecord entry) =>
      care.updateSymptomEntry(entry);
  Future<void> deleteSymptomEntry(int id) => care.deleteSymptomEntry(id);

  Future<int> createTrainingGoal(TrainingGoalRecord goal) =>
      care.createTrainingGoal(goal);
  Future<void> updateTrainingGoal(TrainingGoalRecord goal) =>
      care.updateTrainingGoal(goal);
  Future<void> deleteTrainingGoal(int id) => care.deleteTrainingGoal(id);
  Future<int> logTraining(TrainingEntryRecord entry) =>
      care.logTraining(entry);
  Future<void> deleteTrainingEntry(int id) => care.deleteTrainingEntry(id);

  Future<int> createPetDocument(PetDocumentRecord doc) =>
      care.createPetDocument(doc);
  Future<void> updatePetDocument(PetDocumentRecord doc) =>
      care.updatePetDocument(doc);
  Future<void> deletePetDocument(int id) => care.deletePetDocument(id);

  Future<int> createSavedFilter(SavedFilterRecord filter) =>
      care.createSavedFilter(filter);
  Future<void> updateSavedFilter(SavedFilterRecord filter) =>
      care.updateSavedFilter(filter);
  Future<void> deleteSavedFilter(int id) => care.deleteSavedFilter(id);
  Future<int> addPhotoEntry(PhotoEntryRecord photo) =>
      care.addPhotoEntry(photo);
  Future<void> deletePhotoEntry(int id) => care.deletePhotoEntry(id);
  Future<int> createWeightGoal(WeightGoalRecord goal) =>
      care.createWeightGoal(goal);
  Future<void> deleteWeightGoal(int id) => care.deleteWeightGoal(id);
  Future<int> addBodyConditionEntry(BodyConditionEntry entry) =>
      care.addBodyConditionEntry(entry);
  Future<void> deleteBodyConditionEntry(int id) =>
      care.deleteBodyConditionEntry(id);

  // ---------------------------------------------------------------------------
  // Extended preference setters
  // ---------------------------------------------------------------------------

  Future<void> setReminderPreferences(ReminderPreferences prefs) =>
      _updatePreferences(
        _preferences.copyWith(
          digestEnabled: prefs.digestEnabled,
          digestHour: prefs.digestHour,
          digestMinute: prefs.digestMinute,
          quietHoursEnabled: prefs.quietHoursEnabled,
          quietStartHour: prefs.quietStartHour,
          quietEndHour: prefs.quietEndHour,
          overdueAlertsEnabled: prefs.overdueAlertsEnabled,
          vaccineAlertsEnabled: prefs.vaccineAlertsEnabled,
          documentAlertsEnabled: prefs.documentAlertsEnabled,
        ),
      );

  Future<void> setCurrencyCode(String code) =>
      _updatePreferences(_preferences.copyWith(currencyCode: code));

  Future<void> setMonthlyBudget(double? budget) => _updatePreferences(
        budget == null
            ? _preferences.copyWith(clearMonthlyBudget: true)
            : _preferences.copyWith(monthlyBudget: budget),
      );

  Future<void> setReduceMotion(bool enabled) => _updatePreferences(_preferences.copyWith(reduceMotion: enabled));

  Future<void> setLargeText(bool enabled) =>
      _updatePreferences(_preferences.copyWith(largeText: enabled));

  /// Bulk-complete schedules, returning per-schedule success/failure.
  Future<({List<int> succeeded, List<int> failed})> bulkCompleteSchedules(
    List<int> scheduleIds,
  ) async {
    final succeeded = <int>[];
    final failed = <int>[];
    for (final id in scheduleIds) {
      try {
        await repository.completeSchedule(scheduleId: id);
        succeeded.add(id);
      } catch (_) {
        failed.add(id);
      }
    }
    return (succeeded: succeeded, failed: failed);
  }

  Future<({List<int> succeeded, List<int> failed})> bulkSnoozeSchedules(
    List<int> scheduleIds, {
    required int days,
  }) async {
    final succeeded = <int>[];
    final failed = <int>[];
    for (final id in scheduleIds) {
      try {
        await repository.snoozeSchedule(scheduleId: id, days: days);
        succeeded.add(id);
      } catch (_) {
        failed.add(id);
      }
    }
    return (succeeded: succeeded, failed: failed);
  }

  Future<({List<int> succeeded, List<int> failed})> bulkSkipSchedules(
    List<int> scheduleIds,
  ) async {
    final succeeded = <int>[];
    final failed = <int>[];
    for (final id in scheduleIds) {
      try {
        await repository.skipSchedule(scheduleId: id);
        succeeded.add(id);
      } catch (_) {
        failed.add(id);
      }
    }
    return (succeeded: succeeded, failed: failed);
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    super.dispose();
  }
}

/// Inherited notifier providing [PawLogController] down the widget tree.
class PawLogScope extends InheritedNotifier<PawLogController> {
  const PawLogScope({
    super.key,
    required PawLogController controller,
    required super.child,
  }) : super(notifier: controller);

  static PawLogController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PawLogScope>();
    assert(scope != null, 'No PawLogScope found in widget tree.');
    return scope!.notifier!;
  }
}
