import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/health_alerts.dart';
import 'package:pawlog/domain/logic/health_validators.dart';
import 'package:pawlog/domain/models/health_diary.dart';

SymptomEntryRecord _entry({
  int id = 1,
  int petId = 1,
  required DateTime observedAt,
  SymptomType symptom = SymptomType.vomiting,
  Severity severity = Severity.mild,
  AppetiteLevel appetite = AppetiteLevel.normal,
  EnergyLevel energy = EnergyLevel.normal,
  double? temperatureC,
  bool vetContacted = false,
  String? notes,
}) {
  return SymptomEntryRecord(
    id: id,
    petId: petId,
    observedAt: observedAt,
    symptom: symptom,
    severity: severity,
    appetite: appetite,
    energy: energy,
    temperatureC: temperatureC,
    vetContacted: vetContacted,
    notes: notes,
  );
}

void main() {
  final now = DateTime(2026, 6, 15, 14, 30);

  group('Health diary enums and parsing', () {
    test('SymptomType has unique storageKeys and non-empty labels', () {
      final keys = SymptomType.values.map((v) => v.storageKey).toSet();
      expect(keys.length, SymptomType.values.length);
      expect(SymptomType.values.length, 13);
      for (final value in SymptomType.values) {
        expect(value.storageKey, isNotEmpty);
        expect(value.label, isNotEmpty);
      }
    });

    test('SymptomType.fromStorageKey handles snake_case, aliases, fallback', () {
      for (final value in SymptomType.values) {
        expect(SymptomType.fromStorageKey(value.storageKey), value);
      }
      expect(
        SymptomType.fromStorageKey('appetiteLoss'),
        SymptomType.appetiteLoss,
      );
      expect(
        SymptomType.fromStorageKey('eyeDischarge'),
        SymptomType.eyeDischarge,
      );
      expect(
        SymptomType.fromStorageKey('earScratching'),
        SymptomType.earScratching,
      );
      expect(
        SymptomType.fromStorageKey('excessiveThirst'),
        SymptomType.excessiveThirst,
      );
      expect(SymptomType.fromStorageKey(null), SymptomType.other);
      expect(SymptomType.fromStorageKey('unknown'), SymptomType.other);
    });

    test('SymptomType.tryParseStrict accepts exact storageKey only', () {
      for (final value in SymptomType.values) {
        expect(SymptomType.tryParseStrict(value.storageKey), value);
      }
      expect(SymptomType.tryParseStrict('appetiteLoss'), isNull);
      expect(SymptomType.tryParseStrict('Vomiting'), isNull);
      expect(SymptomType.tryParseStrict(' vomiting '), isNull);
      expect(SymptomType.tryParseStrict(42), isNull);
      expect(SymptomType.tryParseStrict(null), isNull);
    });

    test('Severity exposes expected levels, labels, and fromStorageKey', () {
      expect(Severity.mild.level, 1);
      expect(Severity.moderate.level, 2);
      expect(Severity.severe.level, 3);
      expect(Severity.critical.level, 4);
      for (final value in Severity.values) {
        expect(value.label, isNotEmpty);
        expect(Severity.fromStorageKey(value.storageKey), value);
      }
      expect(Severity.fromStorageKey(null), Severity.mild);
      expect(Severity.fromStorageKey('invalid'), Severity.mild);
    });

    test('Severity.tryParseStrict accepts exact storageKey only', () {
      for (final value in Severity.values) {
        expect(Severity.tryParseStrict(value.storageKey), value);
      }
      expect(Severity.tryParseStrict('Severe'), isNull);
      expect(Severity.tryParseStrict('mild '), isNull);
      expect(Severity.tryParseStrict(3), isNull);
      expect(Severity.tryParseStrict(null), isNull);
    });

    test('Severity.fromLevel maps 1..4 and returns null otherwise', () {
      expect(Severity.fromLevel(1), Severity.mild);
      expect(Severity.fromLevel(2), Severity.moderate);
      expect(Severity.fromLevel(3), Severity.severe);
      expect(Severity.fromLevel(4), Severity.critical);
      expect(Severity.fromLevel(0), isNull);
      expect(Severity.fromLevel(-1), isNull);
      expect(Severity.fromLevel(5), isNull);
    });

    test('AppetiteLevel parses leniently and strictly', () {
      for (final value in AppetiteLevel.values) {
        expect(value.label, isNotEmpty);
        expect(AppetiteLevel.fromStorageKey(value.storageKey), value);
        expect(AppetiteLevel.tryParseStrict(value.storageKey), value);
      }
      expect(AppetiteLevel.fromStorageKey('nope'), AppetiteLevel.normal);
      expect(AppetiteLevel.tryParseStrict('NORMAL'), isNull);
      expect(AppetiteLevel.tryParseStrict(null), isNull);
    });

    test('EnergyLevel parses leniently (with alias) and strictly', () {
      for (final value in EnergyLevel.values) {
        expect(value.label, isNotEmpty);
        expect(EnergyLevel.fromStorageKey(value.storageKey), value);
        expect(EnergyLevel.tryParseStrict(value.storageKey), value);
      }
      expect(EnergyLevel.fromStorageKey('veryLow'), EnergyLevel.veryLow);
      expect(EnergyLevel.fromStorageKey('nope'), EnergyLevel.normal);
      expect(EnergyLevel.tryParseStrict('veryLow'), isNull);
      expect(EnergyLevel.tryParseStrict(null), isNull);
    });
  });

  group('SymptomEntryRecord.needsVetPrompt', () {
    test('is false for mild or moderate entries with normal state', () {
      expect(_entry(observedAt: now, severity: Severity.mild).needsVetPrompt,
          isFalse);
      expect(
        _entry(observedAt: now, severity: Severity.moderate).needsVetPrompt,
        isFalse,
      );
    });

    test('is true for severe and critical entries', () {
      expect(_entry(observedAt: now, severity: Severity.severe).needsVetPrompt,
          isTrue);
      expect(
        _entry(observedAt: now, severity: Severity.critical).needsVetPrompt,
        isTrue,
      );
    });

    test('is true when appetite is none and energy is veryLow', () {
      final entry = _entry(
        observedAt: now,
        severity: Severity.mild,
        appetite: AppetiteLevel.none,
        energy: EnergyLevel.veryLow,
      );

      expect(entry.needsVetPrompt, isTrue);
    });

    test('is false when only appetite is none or only energy is veryLow', () {
      final noAppetite = _entry(
        observedAt: now,
        severity: Severity.mild,
        appetite: AppetiteLevel.none,
        energy: EnergyLevel.low,
      );
      final veryLowEnergy = _entry(
        observedAt: now,
        severity: Severity.mild,
        appetite: AppetiteLevel.reduced,
        energy: EnergyLevel.veryLow,
      );

      expect(noAppetite.needsVetPrompt, isFalse);
      expect(veryLowEnergy.needsVetPrompt, isFalse);
    });
  });

  group('HealthAlerts.alertLevel', () {
    test('HealthAlertLevel exposes non-empty labels and messages', () {
      for (final level in HealthAlertLevel.values) {
        expect(level.label, isNotEmpty);
        expect(level.message, isNotEmpty);
      }
      expect(HealthAlertLevel.contactVet.message.toLowerCase(),
          contains('vet'));
      expect(HealthAlertLevel.urgent.message.toLowerCase(), contains('vet'));
    });

    test('returns none for mild entry with normal appetite and energy', () {
      expect(
        HealthAlerts.alertLevel(_entry(observedAt: now)),
        HealthAlertLevel.none,
      );
    });

    test('returns monitor for moderate entry', () {
      expect(
        HealthAlerts.alertLevel(
          _entry(observedAt: now, severity: Severity.moderate),
        ),
        HealthAlertLevel.monitor,
      );
    });

    test('returns monitor for mild entry with single severe state flag', () {
      expect(
        HealthAlerts.alertLevel(
          _entry(observedAt: now, appetite: AppetiteLevel.none),
        ),
        HealthAlertLevel.monitor,
      );
      expect(
        HealthAlerts.alertLevel(
          _entry(observedAt: now, energy: EnergyLevel.veryLow),
        ),
        HealthAlertLevel.monitor,
      );
    });

    test('returns contactVet for mild entry with none appetite + veryLow energy',
        () {
      expect(
        HealthAlerts.alertLevel(
          _entry(
            observedAt: now,
            appetite: AppetiteLevel.none,
            energy: EnergyLevel.veryLow,
          ),
        ),
        HealthAlertLevel.contactVet,
      );
    });

    test('returns contactVet for severe entry', () {
      expect(
        HealthAlerts.alertLevel(
          _entry(observedAt: now, severity: Severity.severe),
        ),
        HealthAlertLevel.contactVet,
      );
    });

    test('returns urgent for critical entry', () {
      expect(
        HealthAlerts.alertLevel(
          _entry(observedAt: now, severity: Severity.critical),
        ),
        HealthAlertLevel.urgent,
      );
    });
  });

  group('HealthAlerts.shouldPromptVet and alertMessage', () {
    test('returns false and null for empty entries', () {
      expect(HealthAlerts.shouldPromptVet(const [], now), isFalse);
      expect(HealthAlerts.alertMessage(const [], now), isNull);
    });

    test('prompts for uncontacted severe entry at exact 48h boundary', () {
      final entries = [
        _entry(
          observedAt: now.subtract(const Duration(hours: 48)),
          severity: Severity.severe,
          vetContacted: false,
        ),
      ];

      expect(HealthAlerts.shouldPromptVet(entries, now), isTrue);
      expect(
        HealthAlerts.alertMessage(entries, now),
        contains('contact your vet'),
      );
    });

    test('does not prompt for uncontacted severe entry past 48h', () {
      final entries = [
        _entry(
          observedAt: now.subtract(const Duration(hours: 48, minutes: 1)),
          severity: Severity.severe,
          vetContacted: false,
        ),
      ];

      expect(HealthAlerts.shouldPromptVet(entries, now), isFalse);
      expect(HealthAlerts.alertMessage(entries, now), isNull);
    });

    test('does not prompt for recent severe entry when vetContacted is true',
        () {
      final entries = [
        _entry(
          observedAt: now.subtract(const Duration(hours: 6)),
          severity: Severity.severe,
          vetContacted: true,
        ),
      ];

      expect(HealthAlerts.shouldPromptVet(entries, now), isFalse);
    });

    test('prompts urgently for uncontacted critical entry within 48h', () {
      final entries = [
        _entry(
          observedAt: now.subtract(const Duration(hours: 2)),
          severity: Severity.critical,
          vetContacted: false,
        ),
      ];

      expect(HealthAlerts.shouldPromptVet(entries, now), isTrue);
      expect(HealthAlerts.alertMessage(entries, now), contains('critical'));
      expect(
        HealthAlerts.alertMessage(entries, now),
        contains('contact your vet'),
      );
    });

    test('ignores future severe entries outside past 48h window', () {
      final entries = [
        _entry(
          observedAt: now.add(const Duration(hours: 2)),
          severity: Severity.severe,
          vetContacted: false,
        ),
      ];

      expect(HealthAlerts.shouldPromptVet(entries, now), isFalse);
    });

    test('prompts when same symptom occurs 3 times in last 7 calendar days', () {
      final entries = [
        _entry(
          id: 1,
          observedAt: DateTime(2026, 6, 15, 9, 0),
          symptom: SymptomType.coughing,
          vetContacted: true,
        ),
        _entry(
          id: 2,
          observedAt: DateTime(2026, 6, 12, 9, 0),
          symptom: SymptomType.coughing,
          vetContacted: true,
        ),
        _entry(
          id: 3,
          observedAt: DateTime(2026, 6, 9, 0, 1),
          symptom: SymptomType.coughing,
          vetContacted: true,
        ),
      ];

      expect(HealthAlerts.shouldPromptVet(entries, now), isTrue);
      final message = HealthAlerts.alertMessage(entries, now)!;
      expect(message, contains('Coughing'));
      expect(message, contains('3 times'));
      expect(message, contains('contacting your vet'));
    });

    test('does not prompt when 3rd occurrence is outside 7 calendar days', () {
      final entries = [
        _entry(
          id: 1,
          observedAt: DateTime(2026, 6, 15, 9, 0),
          symptom: SymptomType.sneezing,
        ),
        _entry(
          id: 2,
          observedAt: DateTime(2026, 6, 12, 9, 0),
          symptom: SymptomType.sneezing,
        ),
        _entry(
          id: 3,
          observedAt: DateTime(2026, 6, 8, 23, 59),
          symptom: SymptomType.sneezing,
        ),
      ];

      expect(HealthAlerts.shouldPromptVet(entries, now), isFalse);
    });

    test('does not prompt for 3 different symptoms in last 7 days', () {
      final entries = [
        _entry(id: 1, observedAt: now, symptom: SymptomType.sneezing),
        _entry(id: 2, observedAt: now, symptom: SymptomType.itching),
        _entry(id: 3, observedAt: now, symptom: SymptomType.limping),
      ];

      expect(HealthAlerts.shouldPromptVet(entries, now), isFalse);
    });

    test('prioritizes critical over severe and severe over recurring symptom',
        () {
      final severeAndRecurring = [
        _entry(id: 1, observedAt: now, symptom: SymptomType.vomiting),
        _entry(id: 2, observedAt: now, symptom: SymptomType.vomiting),
        _entry(id: 3, observedAt: now, symptom: SymptomType.vomiting),
        _entry(
          id: 4,
          observedAt: now.subtract(const Duration(hours: 1)),
          severity: Severity.severe,
        ),
      ];
      expect(
        HealthAlerts.alertMessage(severeAndRecurring, now),
        contains('severe'),
      );

      final withCritical = [
        ...severeAndRecurring,
        _entry(
          id: 5,
          observedAt: now.subtract(const Duration(hours: 1)),
          severity: Severity.critical,
        ),
      ];
      expect(
        HealthAlerts.alertMessage(withCritical, now),
        contains('critical'),
      );
    });
  });

  group('HealthAlerts.temperatureStatus', () {
    test('evaluates dog reference range 38.0..39.2 C inclusively', () {
      expect(
        HealthAlerts.temperatureStatus(37.9, 'Dog'),
        TemperatureStatus.low,
      );
      expect(
        HealthAlerts.temperatureStatus(38.0, 'dog'),
        TemperatureStatus.normal,
      );
      expect(
        HealthAlerts.temperatureStatus(39.2, ' canine '),
        TemperatureStatus.normal,
      );
      expect(
        HealthAlerts.temperatureStatus(39.3, 'dogs'),
        TemperatureStatus.high,
      );
    });

    test('evaluates cat reference range 38.1..39.2 C inclusively', () {
      expect(
        HealthAlerts.temperatureStatus(38.0, 'Cat'),
        TemperatureStatus.low,
      );
      expect(
        HealthAlerts.temperatureStatus(38.1, 'cat'),
        TemperatureStatus.normal,
      );
      expect(
        HealthAlerts.temperatureStatus(39.2, ' feline '),
        TemperatureStatus.normal,
      );
      expect(
        HealthAlerts.temperatureStatus(39.3, 'cats'),
        TemperatureStatus.high,
      );
    });

    test('returns unknown for other species, blank labels, or non-finite temp',
        () {
      expect(
        HealthAlerts.temperatureStatus(38.5, 'Bird'),
        TemperatureStatus.unknown,
      );
      expect(
        HealthAlerts.temperatureStatus(38.5, 'Small pet'),
        TemperatureStatus.unknown,
      );
      expect(
        HealthAlerts.temperatureStatus(38.5, ''),
        TemperatureStatus.unknown,
      );
      expect(
        HealthAlerts.temperatureStatus(double.nan, 'dog'),
        TemperatureStatus.unknown,
      );
      expect(
        HealthAlerts.temperatureStatus(double.infinity, 'cat'),
        TemperatureStatus.unknown,
      );
    });
  });

  group('HealthValidators', () {
    test('validateTemperature allows blank and 30..45 inclusive', () {
      expect(HealthValidators.validateTemperature(null), isNull);
      expect(HealthValidators.validateTemperature(''), isNull);
      expect(HealthValidators.validateTemperature('   '), isNull);
      expect(HealthValidators.validateTemperature('30'), isNull);
      expect(HealthValidators.validateTemperature('38.6'), isNull);
      expect(HealthValidators.validateTemperature('45.0'), isNull);
    });

    test('validateTemperature rejects invalid or out-of-range values', () {
      expect(HealthValidators.validateTemperature('abc'), isNotNull);
      expect(HealthValidators.validateTemperature('NaN'), isNotNull);
      expect(HealthValidators.validateTemperature('Infinity'), isNotNull);
      expect(HealthValidators.validateTemperature('29.9'), isNotNull);
      expect(HealthValidators.validateTemperature('45.1'), isNotNull);
    });

    test('validateNotes allows blank and up to 1000 characters', () {
      expect(HealthValidators.validateNotes(null), isNull);
      expect(HealthValidators.validateNotes('   '), isNull);
      expect(HealthValidators.validateNotes('a' * 1000), isNull);
      expect(HealthValidators.validateNotes('a' * 1001), isNotNull);
    });

    test('validateObservedAt allows past, today, and +1 calendar day only', () {
      expect(
        HealthValidators.validateObservedAt(DateTime(2026, 6, 10), now),
        isNull,
      );
      expect(
        HealthValidators.validateObservedAt(DateTime(2026, 6, 15, 23, 59), now),
        isNull,
      );
      expect(
        HealthValidators.validateObservedAt(DateTime(2026, 6, 16, 23, 59), now),
        isNull,
      );
      expect(
        HealthValidators.validateObservedAt(DateTime(2026, 6, 17, 0, 0), now),
        isNotNull,
      );
    });
  });
}
