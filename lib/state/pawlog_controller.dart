import 'dart:async';

import 'package:material_ui/material_ui.dart';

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
import '../domain/models/species.dart';

/// Reactive application controller exposing derived PawLog state to the UI.
class PawLogController extends ChangeNotifier {
  PawLogController(this.repository, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now {
    _subscribe();
  }

  final PawLogRepository repository;
  final DateTime Function() _clock;

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  List<PetRecord> _pets = const [];
  List<CareScheduleRecord> _schedules = const [];
  List<CareLogRecord> _logs = const [];
  List<WeightEntryRecord> _weights = const [];
  List<VetRecord> _vetRecords = const [];
  UserPreferences _preferences = const UserPreferences();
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
        _preferences = data;
        _markLoaded(32);
      }),
    );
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
  }) =>
      repository.addWeightEntry(
        petId: petId,
        weightKg: weightKg,
        recordedAt: recordedAt,
        notes: notes,
      );

  Future<void> deleteWeightEntry(int entryId) =>
      repository.deleteWeightEntry(entryId);

  Future<int> createVetRecord(VetRecordDraft draft) =>
      repository.createVetRecord(draft);

  Future<void> updateVetRecord(int id, VetRecordDraft draft) =>
      repository.updateVetRecord(id, draft);

  Future<void> deleteVetRecord(int id) => repository.deleteVetRecord(id);

  Future<void> setThemeMode(AppThemeChoice mode) =>
      repository.updateSettings(_preferences.copyWith(themeMode: mode));

  Future<void> setWeightUnit(WeightUnit unit) =>
      repository.updateSettings(_preferences.copyWith(weightUnit: unit));

  Future<void> setNotificationsEnabled(bool enabled) => repository
      .updateSettings(_preferences.copyWith(notificationsEnabled: enabled));

  Future<void> completeOnboarding() => repository
      .updateSettings(_preferences.copyWith(onboardingCompleted: true));

  Future<String> exportBackupJson() => repository.exportBackupJson();

  Future<PawLogBackup> importBackupJson(String jsonText) =>
      repository.importBackupJson(jsonText);

  Future<void> clearAllData({bool resetOnboarding = false}) =>
      repository.clearAllData(resetOnboarding: resetOnboarding);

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
