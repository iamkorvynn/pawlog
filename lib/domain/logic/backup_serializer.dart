import 'dart:convert';

import '../models/app_preferences.dart';
import '../models/care_type.dart';
import '../models/pet_records.dart';
import '../models/pet_sex.dart';
import '../models/species.dart';
import 'backup_care_codec.dart';
import 'date_utils.dart';
import 'validators.dart';

/// Exception thrown when JSON backup import fails strict validation.
class BackupValidationException implements Exception {
  BackupValidationException(this.errors);

  final List<String> errors;

  String get summary => errors.join('\n');

  @override
  String toString() => 'BackupValidationException: ${errors.join('; ')}';
}

/// Complete portable snapshot of PawLog user data.
class PawLogBackup {
  const PawLogBackup({
    this.schemaVersion = BackupSerializer.currentSchemaVersion,
    required this.exportedAt,
    required this.preferences,
    required this.pets,
    required this.schedules,
    required this.logs,
    required this.weights,
    required this.vetRecords,
    this.care = const CareBackupData(),
  });

  final int schemaVersion;
  final DateTime exportedAt;
  final UserPreferences preferences;
  final List<PetRecord> pets;
  final List<CareScheduleRecord> schedules;
  final List<CareLogRecord> logs;
  final List<WeightEntryRecord> weights;
  final List<VetRecord> vetRecords;

  /// Care-expansion tables (backup schema v2; empty for v1 backups).
  final CareBackupData care;
}

/// Versioned JSON encoder and strict validator/decoder for PawLog backups.
abstract final class BackupSerializer {
  static const String appIdentifier = 'pawlog';
  static const int currentSchemaVersion = 2;

  /// Oldest backup schema still accepted on import.
  static const int minSupportedSchemaVersion = 1;

  static String encode(PawLogBackup backup) {
    final map = <String, Object?>{
      'app': appIdentifier,
      'schemaVersion': backup.schemaVersion,
      'exportedAt': backup.exportedAt.toIso8601String(),
      'preferences': {
        'themeMode': backup.preferences.themeMode.storageKey,
        'weightUnit': backup.preferences.weightUnit.storageKey,
        'notificationsEnabled': backup.preferences.notificationsEnabled,
        'onboardingCompleted': backup.preferences.onboardingCompleted,
        'digestEnabled': backup.preferences.digestEnabled,
        'digestHour': backup.preferences.digestHour,
        'digestMinute': backup.preferences.digestMinute,
        'quietHoursEnabled': backup.preferences.quietHoursEnabled,
        'quietStartHour': backup.preferences.quietStartHour,
        'quietEndHour': backup.preferences.quietEndHour,
        'overdueAlertsEnabled': backup.preferences.overdueAlertsEnabled,
        'vaccineAlertsEnabled': backup.preferences.vaccineAlertsEnabled,
        'documentAlertsEnabled': backup.preferences.documentAlertsEnabled,
        'currencyCode': backup.preferences.currencyCode,
        'monthlyBudget': backup.preferences.monthlyBudget,
        'reduceMotion': backup.preferences.reduceMotion,
        'largeText': backup.preferences.largeText,
      },
      'pets': backup.pets
          .map(
            (p) => {
              'id': p.id,
              'name': p.name,
              'species': p.species.storageKey,
              'breed': p.breed,
              'sex': p.sex.storageKey,
              'dateOfBirth': p.dateOfBirth?.toIso8601String(),
              'weightKg': p.weightKg,
              'targetWeightKg': p.targetWeightKg,
              'microchip': p.microchip,
              'photoPath': p.photoPath,
              'notes': p.notes,
              'isArchived': p.isArchived,
              'createdAt': p.createdAt.toIso8601String(),
              'updatedAt': p.updatedAt.toIso8601String(),
            },
          )
          .toList(),
      'schedules': backup.schedules
          .map(
            (s) => {
              'id': s.id,
              'petId': s.petId,
              'careType': s.careType.storageKey,
              'label': s.label,
              'intervalDays': s.intervalDays,
              'startDate': s.startDate.toIso8601String(),
              'lastCompletedAt': s.lastCompletedAt?.toIso8601String(),
              'nextDueAt': s.nextDueAt.toIso8601String(),
              'snoozedUntil': s.snoozedUntil?.toIso8601String(),
              'isEnabled': s.isEnabled,
            },
          )
          .toList(),
      'logs': backup.logs
          .map(
            (l) => {
              'id': l.id,
              'petId': l.petId,
              'scheduleId': l.scheduleId,
              'careType': l.careType.storageKey,
              'label': l.label,
              'performedAt': l.performedAt.toIso8601String(),
              'notes': l.notes,
              'wasSkipped': l.wasSkipped,
              'previousDueAt': l.previousDueAt?.toIso8601String(),
              'previousLastCompletedAt':
                  l.previousLastCompletedAt?.toIso8601String(),
              'previousSnoozedUntil': l.previousSnoozedUntil?.toIso8601String(),
            },
          )
          .toList(),
      'weights': backup.weights
          .map(
            (w) => {
              'id': w.id,
              'petId': w.petId,
              'recordedAt': w.recordedAt.toIso8601String(),
              'weightKg': w.weightKg,
              'bodyConditionScore': w.bodyConditionScore,
              'notes': w.notes,
            },
          )
          .toList(),
      'vetRecords': backup.vetRecords
          .map(
            (v) => {
              'id': v.id,
              'petId': v.petId,
              'title': v.title,
              'date': v.date.toIso8601String(),
              'nextDueDate': v.nextDueDate?.toIso8601String(),
              'clinic': v.clinic,
              'notes': v.notes,
              'isVaccine': v.isVaccine,
              'cost': v.cost,
              'batchNumber': v.batchNumber,
              'manufacturer': v.manufacturer,
            },
          )
          .toList(),
      ...CareBackupCodec.encode(backup.care),
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  /// Decodes and strictly validates a PawLog JSON backup string.
  /// Throws [BackupValidationException] with descriptive errors if invalid.
  static PawLogBackup decodeAndValidate(String jsonText) {
    final errors = <String>[];
    final trimmed = jsonText.trim();
    if (trimmed.isEmpty) {
      throw BackupValidationException(['Backup JSON is empty.']);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(trimmed);
    } on FormatException catch (e) {
      throw BackupValidationException(['Invalid JSON syntax: ${e.message}']);
    }

    if (decoded is! Map<String, dynamic>) {
      throw BackupValidationException(['Backup root must be a JSON object.']);
    }

    final app = decoded['app'];
    if (app != appIdentifier) {
      errors.add('Expected "app": "$appIdentifier", got ${jsonEncode(app)}.');
    }

    final schemaVersion = decoded['schemaVersion'];
    if (schemaVersion is! int ||
        schemaVersion < minSupportedSchemaVersion ||
        schemaVersion > currentSchemaVersion) {
      errors.add(
        'Unsupported schemaVersion: expected $minSupportedSchemaVersion–$currentSchemaVersion, got ${jsonEncode(schemaVersion)}.',
      );
    }

    final exportedAt = PawDateUtils.tryParseIso(decoded['exportedAt']);
    if (exportedAt == null) {
      errors.add('Missing or invalid "exportedAt" ISO-8601 date.');
    }

    // Preferences
    final prefMap = decoded['preferences'];
    UserPreferences preferences = const UserPreferences();
    if (prefMap != null) {
      if (prefMap is! Map<String, dynamic>) {
        errors.add('"preferences" must be a JSON object.');
      } else {
        final theme = AppThemeChoice.tryParseStrict(prefMap['themeMode']);
        if (prefMap['themeMode'] != null && theme == null) {
          errors.add('Invalid preferences.themeMode: ${jsonEncode(prefMap['themeMode'])}.');
        }
        final unit = WeightUnit.tryParseStrict(prefMap['weightUnit']);
        if (prefMap['weightUnit'] != null && unit == null) {
          errors.add('Invalid preferences.weightUnit: ${jsonEncode(prefMap['weightUnit'])}.');
        }
        final notif = prefMap['notificationsEnabled'];
        if (notif != null && notif is! bool) {
          errors.add('preferences.notificationsEnabled must be a boolean.');
        }
        final onboard = prefMap['onboardingCompleted'];
        if (onboard != null && onboard is! bool) {
          errors.add('preferences.onboardingCompleted must be a boolean.');
        }
        bool readBool(String key, bool fallback) {
          final value = prefMap[key];
          if (value == null) return fallback;
          if (value is bool) return value;
          errors.add('preferences.$key must be a boolean.');
          return fallback;
        }

        int readHour(String key, int fallback) {
          final value = prefMap[key];
          if (value == null) return fallback;
          if (value is int && value >= 0 && value <= 23) return value;
          errors.add('preferences.$key must be an hour 0–23.');
          return fallback;
        }

        final budgetRaw = prefMap['monthlyBudget'];
        if (budgetRaw != null && budgetRaw is! num) {
          errors.add('preferences.monthlyBudget must be a number or null.');
        }
        final currencyRaw = prefMap['currencyCode'];
        if (currencyRaw != null && currencyRaw is! String) {
          errors.add('preferences.currencyCode must be a string.');
        }
        preferences = UserPreferences(
          themeMode: theme ?? AppThemeChoice.system,
          weightUnit: unit ?? WeightUnit.kg,
          notificationsEnabled: notif is bool ? notif : false,
          onboardingCompleted: onboard is bool ? onboard : false,
          digestEnabled: readBool('digestEnabled', false),
          digestHour: readHour('digestHour', 8),
          digestMinute: () {
            final value = prefMap['digestMinute'];
            if (value == null) return 0;
            if (value is int && value >= 0 && value <= 59) return value;
            errors.add('preferences.digestMinute must be 0–59.');
            return 0;
          }(),
          quietHoursEnabled: readBool('quietHoursEnabled', false),
          quietStartHour: readHour('quietStartHour', 22),
          quietEndHour: readHour('quietEndHour', 7),
          overdueAlertsEnabled: readBool('overdueAlertsEnabled', true),
          vaccineAlertsEnabled: readBool('vaccineAlertsEnabled', true),
          documentAlertsEnabled: readBool('documentAlertsEnabled', true),
          currencyCode: currencyRaw is String ? currencyRaw : 'INR',
          monthlyBudget: budgetRaw is num ? budgetRaw.toDouble() : null,
          reduceMotion: readBool('reduceMotion', false),
          largeText: readBool('largeText', false),
        );
      }
    }

    // Pets
    final pets = <PetRecord>[];
    final petIds = <int>{};
    final rawPets = decoded['pets'];
    if (rawPets is! List) {
      errors.add('Missing or invalid "pets" array.');
    } else {
      for (var i = 0; i < rawPets.length; i++) {
        final item = rawPets[i];
        if (item is! Map<String, dynamic>) {
          errors.add('pets[$i] must be an object.');
          continue;
        }
        final id = _readPositiveInt(item, 'id', 'pets[$i]', errors);
        if (id != null && !petIds.add(id)) {
          errors.add('pets[$i].id ($id) is duplicated.');
        }
        final name = _readString(item, 'name', 'pets[$i]', errors);
        if (name != null) {
          final nameErr = PawValidators.petName(name);
          if (nameErr != null) errors.add('pets[$i].name: $nameErr');
        }
        final species = PetSpecies.tryParseStrict(item['species']);
        if (species == null) {
          errors.add('pets[$i].species is invalid: ${jsonEncode(item['species'])}.');
        }
        final sex = item['sex'] == null
            ? PetSex.unknown
            : PetSex.tryParseStrict(item['sex']);
        if (sex == null) {
          errors.add('pets[$i].sex is invalid: ${jsonEncode(item['sex'])}.');
        }
        final dob = _readOptionalDate(item, 'dateOfBirth', 'pets[$i]', errors);
        final weightKg = _readOptionalPositiveDouble(
          item,
          'weightKg',
          'pets[$i]',
          errors,
          max: PawValidators.maxWeightKg,
        );
        final targetWeightKg = _readOptionalPositiveDouble(
          item,
          'targetWeightKg',
          'pets[$i]',
          errors,
          max: PawValidators.maxWeightKg,
        );
        final breed = _readOptionalString(item, 'breed', 'pets[$i]', errors);
        final microchip =
            _readOptionalString(item, 'microchip', 'pets[$i]', errors);
        final photoPath =
            _readOptionalString(item, 'photoPath', 'pets[$i]', errors);
        final notes = _readOptionalString(item, 'notes', 'pets[$i]', errors);
        final isArchived = item['isArchived'] ?? false;
        if (isArchived is! bool) {
          errors.add('pets[$i].isArchived must be a boolean.');
        }
        final createdAt = _readDate(item, 'createdAt', 'pets[$i]', errors);
        final updatedAt = _readDate(item, 'updatedAt', 'pets[$i]', errors);

        if (id != null &&
            name != null &&
            species != null &&
            sex != null &&
            isArchived is bool &&
            createdAt != null &&
            updatedAt != null) {
          pets.add(
            PetRecord(
              id: id,
              name: name.trim(),
              species: species,
              breed: breed,
              sex: sex,
              dateOfBirth: dob,
              weightKg: weightKg,
              targetWeightKg: targetWeightKg,
              microchip: microchip,
              photoPath: photoPath,
              notes: notes,
              isArchived: isArchived,
              createdAt: createdAt,
              updatedAt: updatedAt,
            ),
          );
        }
      }
    }

    // Schedules
    final schedules = <CareScheduleRecord>[];
    final scheduleIds = <int>{};
    final rawSchedules = decoded['schedules'];
    if (rawSchedules is! List) {
      errors.add('Missing or invalid "schedules" array.');
    } else {
      for (var i = 0; i < rawSchedules.length; i++) {
        final item = rawSchedules[i];
        if (item is! Map<String, dynamic>) {
          errors.add('schedules[$i] must be an object.');
          continue;
        }
        final id = _readPositiveInt(item, 'id', 'schedules[$i]', errors);
        if (id != null && !scheduleIds.add(id)) {
          errors.add('schedules[$i].id ($id) is duplicated.');
        }
        final petId = _readPositiveInt(item, 'petId', 'schedules[$i]', errors);
        if (petId != null && !petIds.contains(petId)) {
          errors.add('schedules[$i].petId ($petId) does not match any pet.');
        }
        final careType = CareType.tryParseStrict(item['careType']);
        if (careType == null) {
          errors.add(
            'schedules[$i].careType is invalid: ${jsonEncode(item['careType'])}.',
          );
        }
        final label = _readOptionalString(item, 'label', 'schedules[$i]', errors);
        final intervalDays =
            _readPositiveInt(item, 'intervalDays', 'schedules[$i]', errors);
        if (intervalDays != null &&
            intervalDays > PawValidators.maxIntervalDays) {
          errors.add(
            'schedules[$i].intervalDays exceeds ${PawValidators.maxIntervalDays}.',
          );
        }
        final startDate = _readDate(item, 'startDate', 'schedules[$i]', errors);
        final lastCompletedAt = _readOptionalDate(
          item,
          'lastCompletedAt',
          'schedules[$i]',
          errors,
        );
        final nextDueAt = _readDate(item, 'nextDueAt', 'schedules[$i]', errors);
        final snoozedUntil = _readOptionalDate(
          item,
          'snoozedUntil',
          'schedules[$i]',
          errors,
        );
        final isEnabled = item['isEnabled'] ?? true;
        if (isEnabled is! bool) {
          errors.add('schedules[$i].isEnabled must be a boolean.');
        }

        if (id != null &&
            petId != null &&
            careType != null &&
            intervalDays != null &&
            startDate != null &&
            nextDueAt != null &&
            isEnabled is bool) {
          schedules.add(
            CareScheduleRecord(
              id: id,
              petId: petId,
              careType: careType,
              label: label,
              intervalDays: intervalDays,
              startDate: startDate,
              lastCompletedAt: lastCompletedAt,
              nextDueAt: nextDueAt,
              snoozedUntil: snoozedUntil,
              isEnabled: isEnabled,
            ),
          );
        }
      }
    }

    // Logs
    final logs = <CareLogRecord>[];
    final logIds = <int>{};
    final rawLogs = decoded['logs'];
    if (rawLogs is! List) {
      errors.add('Missing or invalid "logs" array.');
    } else {
      for (var i = 0; i < rawLogs.length; i++) {
        final item = rawLogs[i];
        if (item is! Map<String, dynamic>) {
          errors.add('logs[$i] must be an object.');
          continue;
        }
        final id = _readPositiveInt(item, 'id', 'logs[$i]', errors);
        if (id != null && !logIds.add(id)) {
          errors.add('logs[$i].id ($id) is duplicated.');
        }
        final petId = _readPositiveInt(item, 'petId', 'logs[$i]', errors);
        if (petId != null && !petIds.contains(petId)) {
          errors.add('logs[$i].petId ($petId) does not match any pet.');
        }
        final scheduleId = _readOptionalPositiveInt(
          item,
          'scheduleId',
          'logs[$i]',
          errors,
        );
        if (scheduleId != null && !scheduleIds.contains(scheduleId)) {
          errors.add(
            'logs[$i].scheduleId ($scheduleId) does not match any schedule.',
          );
        }
        final careType = CareType.tryParseStrict(item['careType']);
        if (careType == null) {
          errors.add(
            'logs[$i].careType is invalid: ${jsonEncode(item['careType'])}.',
          );
        }
        final label = _readOptionalString(item, 'label', 'logs[$i]', errors);
        final performedAt = _readDate(item, 'performedAt', 'logs[$i]', errors);
        final notes = _readOptionalString(item, 'notes', 'logs[$i]', errors);
        final wasSkipped = item['wasSkipped'] ?? false;
        if (wasSkipped is! bool) {
          errors.add('logs[$i].wasSkipped must be a boolean.');
        }
        final previousDueAt =
            _readOptionalDate(item, 'previousDueAt', 'logs[$i]', errors);
        final previousLastCompletedAt = _readOptionalDate(
          item,
          'previousLastCompletedAt',
          'logs[$i]',
          errors,
        );
        final previousSnoozedUntil = _readOptionalDate(
          item,
          'previousSnoozedUntil',
          'logs[$i]',
          errors,
        );

        if (id != null &&
            petId != null &&
            careType != null &&
            performedAt != null &&
            wasSkipped is bool) {
          logs.add(
            CareLogRecord(
              id: id,
              petId: petId,
              scheduleId: scheduleId,
              careType: careType,
              label: label,
              performedAt: performedAt,
              notes: notes,
              wasSkipped: wasSkipped,
              previousDueAt: previousDueAt,
              previousLastCompletedAt: previousLastCompletedAt,
              previousSnoozedUntil: previousSnoozedUntil,
            ),
          );
        }
      }
    }

    // Weight entries
    final weights = <WeightEntryRecord>[];
    final weightIds = <int>{};
    final rawWeights = decoded['weights'];
    if (rawWeights is! List) {
      errors.add('Missing or invalid "weights" array.');
    } else {
      for (var i = 0; i < rawWeights.length; i++) {
        final item = rawWeights[i];
        if (item is! Map<String, dynamic>) {
          errors.add('weights[$i] must be an object.');
          continue;
        }
        final id = _readPositiveInt(item, 'id', 'weights[$i]', errors);
        if (id != null && !weightIds.add(id)) {
          errors.add('weights[$i].id ($id) is duplicated.');
        }
        final petId = _readPositiveInt(item, 'petId', 'weights[$i]', errors);
        if (petId != null && !petIds.contains(petId)) {
          errors.add('weights[$i].petId ($petId) does not match any pet.');
        }
        final recordedAt = _readDate(item, 'recordedAt', 'weights[$i]', errors);
        final weightKg = _readOptionalPositiveDouble(
          item,
          'weightKg',
          'weights[$i]',
          errors,
          required: true,
          max: PawValidators.maxWeightKg,
        );
        final notes = _readOptionalString(item, 'notes', 'weights[$i]', errors);
        final bcsRaw = item['bodyConditionScore'];
        int? bodyConditionScore;
        if (bcsRaw != null) {
          if (bcsRaw is int && bcsRaw >= 1 && bcsRaw <= 9) {
            bodyConditionScore = bcsRaw;
          } else {
            errors.add(
              'weights[$i].bodyConditionScore must be an integer 1–9 or null.',
            );
          }
        }

        if (id != null &&
            petId != null &&
            recordedAt != null &&
            weightKg != null) {
          weights.add(
            WeightEntryRecord(
              id: id,
              petId: petId,
              recordedAt: recordedAt,
              weightKg: weightKg,
              bodyConditionScore: bodyConditionScore,
              notes: notes,
            ),
          );
        }
      }
    }

    // Vet records
    final vetRecords = <VetRecord>[];
    final vetIds = <int>{};
    final rawVets = decoded['vetRecords'];
    if (rawVets is! List) {
      errors.add('Missing or invalid "vetRecords" array.');
    } else {
      for (var i = 0; i < rawVets.length; i++) {
        final item = rawVets[i];
        if (item is! Map<String, dynamic>) {
          errors.add('vetRecords[$i] must be an object.');
          continue;
        }
        final id = _readPositiveInt(item, 'id', 'vetRecords[$i]', errors);
        if (id != null && !vetIds.add(id)) {
          errors.add('vetRecords[$i].id ($id) is duplicated.');
        }
        final petId = _readPositiveInt(item, 'petId', 'vetRecords[$i]', errors);
        if (petId != null && !petIds.contains(petId)) {
          errors.add('vetRecords[$i].petId ($petId) does not match any pet.');
        }
        final title = _readString(item, 'title', 'vetRecords[$i]', errors);
        if (title != null) {
          final titleErr = PawValidators.vetTitle(title);
          if (titleErr != null) errors.add('vetRecords[$i].title: $titleErr');
        }
        final date = _readDate(item, 'date', 'vetRecords[$i]', errors);
        final nextDueDate =
            _readOptionalDate(item, 'nextDueDate', 'vetRecords[$i]', errors);
        if (date != null && nextDueDate != null) {
          final dateErr = PawValidators.vetDates(
            date: date,
            nextDueDate: nextDueDate,
          );
          if (dateErr != null) {
            errors.add('vetRecords[$i].nextDueDate: $dateErr');
          }
        }
        final clinic = _readOptionalString(item, 'clinic', 'vetRecords[$i]', errors);
        final notes = _readOptionalString(item, 'notes', 'vetRecords[$i]', errors);
        final isVaccine = item['isVaccine'] ?? false;
        if (isVaccine is! bool) {
          errors.add('vetRecords[$i].isVaccine must be a boolean.');
        }
        final cost = _readOptionalPositiveDouble(
          item,
          'cost',
          'vetRecords[$i]',
          errors,
        );
        final batchNumber =
            _readOptionalString(item, 'batchNumber', 'vetRecords[$i]', errors);
        final manufacturer = _readOptionalString(
          item,
          'manufacturer',
          'vetRecords[$i]',
          errors,
        );

        if (id != null &&
            petId != null &&
            title != null &&
            date != null &&
            isVaccine is bool) {
          vetRecords.add(
            VetRecord(
              id: id,
              petId: petId,
              title: title.trim(),
              date: date,
              nextDueDate: nextDueDate,
              clinic: clinic,
              notes: notes,
              isVaccine: isVaccine,
              cost: cost,
              batchNumber: batchNumber,
              manufacturer: manufacturer,
            ),
          );
        }
      }
    }

    final care = CareBackupCodec.decode(
      decoded,
      petIds: petIds,
      errors: errors,
    );

    if (errors.isNotEmpty) {
      throw BackupValidationException(errors);
    }

    return PawLogBackup(
      schemaVersion: currentSchemaVersion,
      exportedAt: exportedAt!,
      preferences: preferences,
      pets: pets,
      schedules: schedules,
      logs: logs,
      weights: weights,
      vetRecords: vetRecords,
      care: care,
    );
  }

  static int? _readPositiveInt(
    Map<String, dynamic> map,
    String key,
    String path,
    List<String> errors,
  ) {
    final val = map[key];
    if (val is! int || val < 1) {
      errors.add('$path.$key must be a positive integer.');
      return null;
    }
    return val;
  }

  static int? _readOptionalPositiveInt(
    Map<String, dynamic> map,
    String key,
    String path,
    List<String> errors,
  ) {
    final val = map[key];
    if (val == null) return null;
    if (val is! int || val < 1) {
      errors.add('$path.$key must be a positive integer or null.');
      return null;
    }
    return val;
  }

  static String? _readString(
    Map<String, dynamic> map,
    String key,
    String path,
    List<String> errors,
  ) {
    final val = map[key];
    if (val is! String || val.trim().isEmpty) {
      errors.add('$path.$key must be a non-empty string.');
      return null;
    }
    return val;
  }

  static String? _readOptionalString(
    Map<String, dynamic> map,
    String key,
    String path,
    List<String> errors,
  ) {
    final val = map[key];
    if (val == null) return null;
    if (val is! String) {
      errors.add('$path.$key must be a string or null.');
      return null;
    }
    return val;
  }

  static DateTime? _readDate(
    Map<String, dynamic> map,
    String key,
    String path,
    List<String> errors,
  ) {
    final parsed = PawDateUtils.tryParseIso(map[key]);
    if (parsed == null) {
      errors.add('$path.$key must be a valid ISO-8601 date string.');
      return null;
    }
    return parsed;
  }

  static DateTime? _readOptionalDate(
    Map<String, dynamic> map,
    String key,
    String path,
    List<String> errors,
  ) {
    final raw = map[key];
    if (raw == null) return null;
    final parsed = PawDateUtils.tryParseIso(raw);
    if (parsed == null) {
      errors.add('$path.$key must be a valid ISO-8601 date string or null.');
      return null;
    }
    return parsed;
  }

  static double? _readOptionalPositiveDouble(
    Map<String, dynamic> map,
    String key,
    String path,
    List<String> errors, {
    bool required = false,
    double? max,
  }) {
    final raw = map[key];
    if (raw == null) {
      if (required) {
        errors.add('$path.$key is required and must be a positive number.');
      }
      return null;
    }
    if (raw is! num || !raw.toDouble().isFinite || raw.toDouble() <= 0) {
      errors.add('$path.$key must be a positive number.');
      return null;
    }
    final value = raw.toDouble();
    if (max != null && value > max) {
      errors.add('$path.$key must be $max or less.');
      return null;
    }
    return value;
  }
}
