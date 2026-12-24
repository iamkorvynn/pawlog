import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/health_diary_stats.dart';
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

  group('HealthDiaryStats.summarize', () {
    test('returns zeroed summary for empty entries', () {
      final summary = HealthDiaryStats.summarize(const [], now);

      expect(summary.totalEntries, 0);
      expect(summary.last7Days, 0);
      expect(summary.last30Days, 0);
      expect(summary.mostCommonSymptom, isNull);
      expect(summary.averageSeverity, 0.0);
      expect(summary.vetContactedCount, 0);
      expect(summary.currentStreakDaysWithoutSymptoms, 0);
    });

    test('summarizes a single entry logged today', () {
      final summary = HealthDiaryStats.summarize([
        _entry(
          observedAt: DateTime(2026, 6, 15, 8, 0),
          symptom: SymptomType.coughing,
          severity: Severity.moderate,
          vetContacted: true,
        ),
      ], now);

      expect(summary.totalEntries, 1);
      expect(summary.last7Days, 1);
      expect(summary.last30Days, 1);
      expect(summary.mostCommonSymptom, SymptomType.coughing);
      expect(summary.averageSeverity, 2.0);
      expect(summary.vetContactedCount, 1);
      expect(summary.currentStreakDaysWithoutSymptoms, 0);
    });

    test('counts last7Days inclusively across 7 calendar days', () {
      final entries = [
        _entry(id: 1, observedAt: DateTime(2026, 6, 15, 23, 59)),
        _entry(id: 2, observedAt: DateTime(2026, 6, 9, 0, 1)),
        _entry(id: 3, observedAt: DateTime(2026, 6, 8, 23, 59)),
      ];

      final summary = HealthDiaryStats.summarize(entries, now);

      expect(summary.totalEntries, 3);
      expect(summary.last7Days, 2);
    });

    test('counts last30Days inclusively across 30 calendar days', () {
      final entries = [
        _entry(id: 1, observedAt: DateTime(2026, 6, 15, 9, 0)),
        _entry(id: 2, observedAt: DateTime(2026, 5, 17, 0, 0)),
        _entry(id: 3, observedAt: DateTime(2026, 5, 16, 23, 59)),
      ];

      final summary = HealthDiaryStats.summarize(entries, now);

      expect(summary.totalEntries, 3);
      expect(summary.last30Days, 2);
    });

    test('excludes future entries from last7Days and last30Days', () {
      final entries = [
        _entry(id: 1, observedAt: DateTime(2026, 6, 16, 0, 0)),
        _entry(id: 2, observedAt: DateTime(2026, 6, 14, 12, 0)),
      ];

      final summary = HealthDiaryStats.summarize(entries, now);

      expect(summary.totalEntries, 2);
      expect(summary.last7Days, 1);
      expect(summary.last30Days, 1);
    });

    test('computes averageSeverity across all severity levels', () {
      final entries = [
        _entry(id: 1, observedAt: now, severity: Severity.mild),
        _entry(id: 2, observedAt: now, severity: Severity.moderate),
        _entry(id: 3, observedAt: now, severity: Severity.severe),
        _entry(id: 4, observedAt: now, severity: Severity.critical),
      ];

      final summary = HealthDiaryStats.summarize(entries, now);

      expect(summary.averageSeverity, 2.5);
    });

    test('counts vetContactedCount accurately', () {
      final entries = [
        _entry(id: 1, observedAt: now, vetContacted: true),
        _entry(id: 2, observedAt: now, vetContacted: false),
        _entry(id: 3, observedAt: now, vetContacted: true),
      ];

      final summary = HealthDiaryStats.summarize(entries, now);

      expect(summary.vetContactedCount, 2);
    });

    test('selects the most common symptom', () {
      final entries = [
        _entry(id: 1, observedAt: now, symptom: SymptomType.sneezing),
        _entry(id: 2, observedAt: now, symptom: SymptomType.itching),
        _entry(id: 3, observedAt: now, symptom: SymptomType.itching),
        _entry(id: 4, observedAt: now, symptom: SymptomType.limping),
      ];

      final summary = HealthDiaryStats.summarize(entries, now);

      expect(summary.mostCommonSymptom, SymptomType.itching);
    });

    test('breaks mostCommonSymptom tie by enum index', () {
      final entries = [
        _entry(id: 1, observedAt: now, symptom: SymptomType.limping),
        _entry(id: 2, observedAt: now, symptom: SymptomType.diarrhea),
      ];

      final summary = HealthDiaryStats.summarize(entries, now);

      expect(summary.mostCommonSymptom, SymptomType.diarrhea);
    });

    test('streak without symptoms is 0 when entry occurred today', () {
      final summary = HealthDiaryStats.summarize([
        _entry(id: 1, observedAt: DateTime(2026, 6, 15, 0, 1)),
        _entry(id: 2, observedAt: DateTime(2026, 6, 1, 12, 0)),
      ], now);

      expect(summary.currentStreakDaysWithoutSymptoms, 0);
    });

    test('streak without symptoms is 1 when latest entry was yesterday', () {
      final summary = HealthDiaryStats.summarize([
        _entry(id: 1, observedAt: DateTime(2026, 6, 14, 23, 59)),
      ], now);

      expect(summary.currentStreakDaysWithoutSymptoms, 1);
    });

    test('streak without symptoms counts days from latest past entry', () {
      final summary = HealthDiaryStats.summarize([
        _entry(id: 1, observedAt: DateTime(2026, 5, 20, 9, 0)),
        _entry(id: 2, observedAt: DateTime(2026, 6, 3, 20, 0)),
      ], now);

      expect(summary.currentStreakDaysWithoutSymptoms, 12);
    });

    test('streak without symptoms ignores future entries', () {
      final summary = HealthDiaryStats.summarize([
        _entry(id: 1, observedAt: DateTime(2026, 6, 16, 10, 0)),
        _entry(id: 2, observedAt: DateTime(2026, 6, 10, 10, 0)),
      ], now);

      expect(summary.currentStreakDaysWithoutSymptoms, 5);
    });

    test('streak without symptoms is 0 when only future entries exist', () {
      final summary = HealthDiaryStats.summarize([
        _entry(id: 1, observedAt: DateTime(2026, 6, 16, 10, 0)),
      ], now);

      expect(summary.currentStreakDaysWithoutSymptoms, 0);
    });
  });

  group('HealthDiaryStats.entriesInRange', () {
    test('returns empty list for empty input', () {
      final result = HealthDiaryStats.entriesInRange(
        const [],
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 15),
      );

      expect(result, isEmpty);
    });

    test('returns empty list when end precedes start', () {
      final entries = [_entry(observedAt: DateTime(2026, 6, 10))];

      final result = HealthDiaryStats.entriesInRange(
        entries,
        DateTime(2026, 6, 15),
        DateTime(2026, 6, 1),
      );

      expect(result, isEmpty);
    });

    test('includes start and end calendar days regardless of time of day', () {
      final entries = [
        _entry(id: 1, observedAt: DateTime(2026, 6, 1, 0, 0)),
        _entry(id: 2, observedAt: DateTime(2026, 6, 5, 23, 59)),
      ];

      final result = HealthDiaryStats.entriesInRange(
        entries,
        DateTime(2026, 6, 1, 18, 0),
        DateTime(2026, 6, 5, 6, 0),
      );

      expect(result.map((e) => e.id).toList(), [1, 2]);
    });

    test('excludes entries outside range', () {
      final entries = [
        _entry(id: 1, observedAt: DateTime(2026, 5, 31, 23, 59)),
        _entry(id: 2, observedAt: DateTime(2026, 6, 3, 12, 0)),
        _entry(id: 3, observedAt: DateTime(2026, 6, 6, 0, 0)),
      ];

      final result = HealthDiaryStats.entriesInRange(
        entries,
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 5),
      );

      expect(result.map((e) => e.id).toList(), [2]);
    });

    test('sorts matching entries chronologically and breaks ties by id', () {
      final sameTime = DateTime(2026, 6, 3, 12, 0);
      final entries = [
        _entry(id: 3, observedAt: DateTime(2026, 6, 4, 8, 0)),
        _entry(id: 2, observedAt: sameTime),
        _entry(id: 1, observedAt: sameTime),
      ];

      final result = HealthDiaryStats.entriesInRange(
        entries,
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 5),
      );

      expect(result.map((e) => e.id).toList(), [1, 2, 3]);
    });
  });

  group('HealthDiaryStats.symptomFrequency', () {
    test('returns empty map for empty input', () {
      expect(HealthDiaryStats.symptomFrequency(const []), isEmpty);
    });

    test('counts occurrences per SymptomType', () {
      final entries = [
        _entry(id: 1, observedAt: now, symptom: SymptomType.vomiting),
        _entry(id: 2, observedAt: now, symptom: SymptomType.vomiting),
        _entry(id: 3, observedAt: now, symptom: SymptomType.appetiteLoss),
      ];

      final freq = HealthDiaryStats.symptomFrequency(entries);

      expect(freq, {
        SymptomType.vomiting: 2,
        SymptomType.appetiteLoss: 1,
      });
    });

    test('returns an unmodifiable map', () {
      final freq = HealthDiaryStats.symptomFrequency([
        _entry(observedAt: now, symptom: SymptomType.fever),
      ]);

      expect(
        () => freq[SymptomType.other] = 1,
        throwsA(isA<UnsupportedError>()),
      );
    });
  });

  group('HealthDiaryStats.severityTrend', () {
    test('returns 0.0 for empty entries', () {
      expect(HealthDiaryStats.severityTrend(const [], now), 0.0);
    });

    test('returns positive delta when recent severity increased', () {
      final entries = [
        _entry(
          id: 1,
          observedAt: DateTime(2026, 6, 14),
          severity: Severity.severe,
        ),
        _entry(
          id: 2,
          observedAt: DateTime(2026, 6, 13),
          severity: Severity.critical,
        ),
        _entry(
          id: 3,
          observedAt: DateTime(2026, 6, 6),
          severity: Severity.mild,
        ),
      ];

      expect(HealthDiaryStats.severityTrend(entries, now), 2.5);
    });

    test('returns negative delta when recent severity decreased', () {
      final entries = [
        _entry(
          id: 1,
          observedAt: DateTime(2026, 6, 12),
          severity: Severity.mild,
        ),
        _entry(
          id: 2,
          observedAt: DateTime(2026, 6, 4),
          severity: Severity.severe,
        ),
      ];

      expect(HealthDiaryStats.severityTrend(entries, now), -2.0);
    });

    test('returns 0.0 when both 7-day windows have equal average severity', () {
      final entries = [
        _entry(
          id: 1,
          observedAt: DateTime(2026, 6, 10),
          severity: Severity.moderate,
        ),
        _entry(
          id: 2,
          observedAt: DateTime(2026, 6, 5),
          severity: Severity.mild,
        ),
        _entry(
          id: 3,
          observedAt: DateTime(2026, 6, 4),
          severity: Severity.severe,
        ),
      ];

      expect(HealthDiaryStats.severityTrend(entries, now), 0.0);
    });

    test('respects exact 0..6 and 7..13 day window boundaries', () {
      final entries = [
        _entry(
          id: 1,
          observedAt: DateTime(2026, 6, 16),
          severity: Severity.critical,
        ),
        _entry(
          id: 2,
          observedAt: DateTime(2026, 6, 9),
          severity: Severity.moderate,
        ),
        _entry(
          id: 3,
          observedAt: DateTime(2026, 6, 8),
          severity: Severity.mild,
        ),
        _entry(
          id: 4,
          observedAt: DateTime(2026, 6, 2),
          severity: Severity.mild,
        ),
        _entry(
          id: 5,
          observedAt: DateTime(2026, 6, 1),
          severity: Severity.critical,
        ),
      ];

      // recent: [id 2 -> 2.0], prior: [id 3, id 4 -> 1.0]
      expect(HealthDiaryStats.severityTrend(entries, now), 1.0);
    });

    test('uses 0.0 baseline when prior 7-day window is empty', () {
      final entries = [
        _entry(
          id: 1,
          observedAt: DateTime(2026, 6, 15),
          severity: Severity.severe,
        ),
      ];

      expect(HealthDiaryStats.severityTrend(entries, now), 3.0);
    });

    test('uses 0.0 current average when last 7-day window is empty', () {
      final entries = [
        _entry(
          id: 1,
          observedAt: DateTime(2026, 6, 5),
          severity: Severity.moderate,
        ),
      ];

      expect(HealthDiaryStats.severityTrend(entries, now), -2.0);
    });
  });

  group('HealthDiaryStats.recurringSymptoms', () {
    test('returns empty list for empty entries', () {
      expect(HealthDiaryStats.recurringSymptoms(const []), isEmpty);
    });

    test('defaults minCount to 3', () {
      final entries = [
        _entry(id: 1, observedAt: now, symptom: SymptomType.coughing),
        _entry(id: 2, observedAt: now, symptom: SymptomType.coughing),
        _entry(id: 3, observedAt: now, symptom: SymptomType.coughing),
        _entry(id: 4, observedAt: now, symptom: SymptomType.sneezing),
        _entry(id: 5, observedAt: now, symptom: SymptomType.sneezing),
      ];

      expect(
        HealthDiaryStats.recurringSymptoms(entries),
        [SymptomType.coughing],
      );
    });

    test('respects custom minCount', () {
      final entries = [
        _entry(id: 1, observedAt: now, symptom: SymptomType.sneezing),
        _entry(id: 2, observedAt: now, symptom: SymptomType.sneezing),
        _entry(id: 3, observedAt: now, symptom: SymptomType.fever),
      ];

      expect(
        HealthDiaryStats.recurringSymptoms(entries, minCount: 2),
        [SymptomType.sneezing],
      );
    });

    test('sorts recurring symptoms by frequency desc then enum index', () {
      final entries = [
        _entry(id: 1, observedAt: now, symptom: SymptomType.limping),
        _entry(id: 2, observedAt: now, symptom: SymptomType.limping),
        _entry(id: 3, observedAt: now, symptom: SymptomType.coughing),
        _entry(id: 4, observedAt: now, symptom: SymptomType.coughing),
        _entry(id: 5, observedAt: now, symptom: SymptomType.earScratching),
        _entry(id: 6, observedAt: now, symptom: SymptomType.earScratching),
        _entry(id: 7, observedAt: now, symptom: SymptomType.earScratching),
      ];

      expect(
        HealthDiaryStats.recurringSymptoms(entries, minCount: 2),
        [
          SymptomType.earScratching,
          SymptomType.coughing,
          SymptomType.limping,
        ],
      );
    });

    test('returns empty list when minCount is less than 1', () {
      final entries = [
        _entry(observedAt: now, symptom: SymptomType.itching),
      ];

      expect(
        HealthDiaryStats.recurringSymptoms(entries, minCount: 0),
        isEmpty,
      );
    });
  });

  group('HealthDiaryStats.daysSinceLastEntry', () {
    test('returns null for empty list', () {
      expect(HealthDiaryStats.daysSinceLastEntry(const [], now), isNull);
    });

    test('finds latest unsorted entry and clamps future dates to 0', () {
      final pastEntries = [
        _entry(id: 1, observedAt: DateTime(2026, 6, 1, 9, 0)),
        _entry(id: 2, observedAt: DateTime(2026, 6, 11, 22, 0)),
        _entry(id: 3, observedAt: DateTime(2026, 6, 5, 12, 0)),
      ];
      final futureEntries = [
        _entry(id: 4, observedAt: DateTime(2026, 6, 18, 9, 0)),
      ];
      final todayEntries = [
        _entry(id: 5, observedAt: DateTime(2026, 6, 15, 0, 1)),
      ];

      expect(HealthDiaryStats.daysSinceLastEntry(pastEntries, now), 4);
      expect(HealthDiaryStats.daysSinceLastEntry(futureEntries, now), 0);
      expect(HealthDiaryStats.daysSinceLastEntry(todayEntries, now), 0);
    });
  });
}
