import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/training_stats.dart';
import 'package:pawlog/domain/models/training.dart';

void main() {
  TrainingEntryRecord makeEntry({
    required int id,
    required DateTime trainedAt,
    String skill = 'Sit',
    TrainingCategory category = TrainingCategory.obedience,
    int durationMinutes = 10,
    double successRate = 0.8,
    bool isMilestone = false,
    String? notes,
  }) {
    return TrainingEntryRecord(
      id: id,
      petId: 1,
      trainedAt: trainedAt,
      skill: skill,
      category: category,
      durationMinutes: durationMinutes,
      successRate: successRate,
      isMilestone: isMilestone,
      notes: notes,
    );
  }

  group('TrainingStats.summarize', () {
    test('returns zeroed summary for empty entries', () {
      final summary = TrainingStats.summarize(const [], DateTime(2026, 12, 26));
      expect(summary.totalSessions, 0);
      expect(summary.totalMinutes, 0);
      expect(summary.averageSuccessRate, 0.0);
      expect(summary.milestoneCount, 0);
      expect(summary.sessionsThisWeek, 0);
      expect(summary.currentStreakDays, 0);
      expect(summary.byCategory, isEmpty);
    });

    test('summarizes a single entry on today', () {
      final now = DateTime(2026, 12, 26, 18, 0);
      final summary = TrainingStats.summarize(
        [
          makeEntry(
            id: 1,
            trainedAt: DateTime(2026, 12, 26, 9, 30),
            category: TrainingCategory.recall,
            durationMinutes: 15,
            successRate: 0.9,
            isMilestone: true,
          ),
        ],
        now,
      );
      expect(summary.totalSessions, 1);
      expect(summary.totalMinutes, 15);
      expect(summary.averageSuccessRate, closeTo(0.9, 1e-9));
      expect(summary.milestoneCount, 1);
      expect(summary.sessionsThisWeek, 1);
      expect(summary.currentStreakDays, 1);
      expect(summary.byCategory, {TrainingCategory.recall: 1});
    });

    test('aggregates totals, milestones, and byCategory across multiple categories', () {
      final now = DateTime(2026, 12, 26, 12, 0);
      final summary = TrainingStats.summarize(
        [
          makeEntry(
            id: 1,
            trainedAt: DateTime(2026, 12, 24),
            category: TrainingCategory.obedience,
            durationMinutes: 10,
            successRate: 0.6,
            isMilestone: false,
          ),
          makeEntry(
            id: 2,
            trainedAt: DateTime(2026, 12, 25),
            category: TrainingCategory.tricks,
            durationMinutes: 12,
            successRate: 0.8,
            isMilestone: true,
          ),
          makeEntry(
            id: 3,
            trainedAt: DateTime(2026, 12, 26),
            category: TrainingCategory.obedience,
            durationMinutes: 18,
            successRate: 1.0,
            isMilestone: true,
          ),
        ],
        now,
      );
      expect(summary.totalSessions, 3);
      expect(summary.totalMinutes, 40);
      expect(summary.averageSuccessRate, closeTo(0.8, 1e-9));
      expect(summary.milestoneCount, 2);
      expect(summary.sessionsThisWeek, 3);
      expect(summary.currentStreakDays, 3);
      expect(summary.byCategory, {
        TrainingCategory.obedience: 2,
        TrainingCategory.tricks: 1,
      });
    });

    test('counts sessionsThisWeek strictly within Monday-Sunday window', () {
      // 2026-12-23 is Wednesday -> week is Mon 2026-12-21..Sun 2026-12-27.
      final now = DateTime(2026, 12, 23, 12, 0);
      final summary = TrainingStats.summarize(
        [
          makeEntry(id: 1, trainedAt: DateTime(2026, 12, 20, 23, 59)),
          makeEntry(id: 2, trainedAt: DateTime(2026, 12, 21, 0, 1)),
          makeEntry(id: 3, trainedAt: DateTime(2026, 12, 23, 9, 0)),
          makeEntry(id: 4, trainedAt: DateTime(2026, 12, 27, 23, 59)),
          makeEntry(id: 5, trainedAt: DateTime(2026, 12, 28, 0, 1)),
        ],
        now,
      );
      expect(summary.totalSessions, 5);
      expect(summary.sessionsThisWeek, 3);
    });

    test('counts sessionsThisWeek accurately when now is Sunday', () {
      // 2026-12-27 is Sunday -> week is Mon 2026-12-21..Sun 2026-12-27.
      final now = DateTime(2026, 12, 27, 20, 0);
      final summary = TrainingStats.summarize(
        [
          makeEntry(id: 1, trainedAt: DateTime(2026, 12, 20, 22, 0)),
          makeEntry(id: 2, trainedAt: DateTime(2026, 12, 21, 7, 0)),
          makeEntry(id: 3, trainedAt: DateTime(2026, 12, 27, 19, 0)),
          makeEntry(id: 4, trainedAt: DateTime(2026, 12, 28, 7, 0)),
        ],
        now,
      );
      expect(summary.sessionsThisWeek, 2);
    });

    test('computes currentStreakDays ending today across gaps', () {
      final now = DateTime(2026, 12, 26, 15, 0);
      final summary = TrainingStats.summarize(
        [
          makeEntry(id: 1, trainedAt: DateTime(2026, 12, 20)),
          makeEntry(id: 2, trainedAt: DateTime(2026, 12, 22)),
          makeEntry(id: 3, trainedAt: DateTime(2026, 12, 24)),
          makeEntry(id: 4, trainedAt: DateTime(2026, 12, 25)),
          makeEntry(id: 5, trainedAt: DateTime(2026, 12, 26)),
        ],
        now,
      );
      expect(summary.currentStreakDays, 3);
    });

    test('computes currentStreakDays ending yesterday when nothing logged today', () {
      final now = DateTime(2026, 12, 26, 10, 0);
      final summary = TrainingStats.summarize(
        [
          makeEntry(id: 1, trainedAt: DateTime(2026, 12, 23)),
          makeEntry(id: 2, trainedAt: DateTime(2026, 12, 24)),
          makeEntry(id: 3, trainedAt: DateTime(2026, 12, 25)),
        ],
        now,
      );
      expect(summary.currentStreakDays, 3);
    });

    test('returns 0 streak when most recent session was two or more days ago', () {
      final now = DateTime(2026, 12, 26, 10, 0);
      final summary = TrainingStats.summarize(
        [
          makeEntry(id: 1, trainedAt: DateTime(2026, 12, 22)),
          makeEntry(id: 2, trainedAt: DateTime(2026, 12, 23)),
          makeEntry(id: 3, trainedAt: DateTime(2026, 12, 24)),
        ],
        now,
      );
      expect(summary.currentStreakDays, 0);
    });

    test('deduplicates multiple sessions on the same calendar day for streaks', () {
      final now = DateTime(2026, 12, 26, 20, 0);
      final summary = TrainingStats.summarize(
        [
          makeEntry(id: 1, trainedAt: DateTime(2026, 12, 25, 8, 0)),
          makeEntry(id: 2, trainedAt: DateTime(2026, 12, 25, 19, 0)),
          makeEntry(id: 3, trainedAt: DateTime(2026, 12, 26, 7, 0)),
          makeEntry(id: 4, trainedAt: DateTime(2026, 12, 26, 18, 0)),
        ],
        now,
      );
      expect(summary.totalSessions, 4);
      expect(summary.currentStreakDays, 2);
    });

    test('returns unmodifiable byCategory map', () {
      final summary = TrainingStats.summarize(
        [makeEntry(id: 1, trainedAt: DateTime(2026, 12, 26))],
        DateTime(2026, 12, 26),
      );
      expect(
        () => summary.byCategory[TrainingCategory.enrichment] = 5,
        throwsUnsupportedError,
      );
    });

    test('skips non-finite successRate values when averaging', () {
      final summary = TrainingStats.summarize(
        [
          makeEntry(id: 1, trainedAt: DateTime(2026, 12, 24), successRate: 0.7),
          makeEntry(id: 2, trainedAt: DateTime(2026, 12, 25), successRate: double.nan),
          makeEntry(id: 3, trainedAt: DateTime(2026, 12, 26), successRate: double.infinity),
        ],
        DateTime(2026, 12, 26),
      );
      expect(summary.totalSessions, 3);
      expect(summary.averageSuccessRate, closeTo(0.7, 1e-9));
    });
  });

  group('TrainingStats.skillProgress', () {
    test('returns zeroed beginner progress for empty entries', () {
      final progress = TrainingStats.skillProgress(const [], 'Recall');
      expect(progress.skill, 'Recall');
      expect(progress.sessions, 0);
      expect(progress.averageSuccessRate, 0.0);
      expect(progress.bestSuccessRate, 0.0);
      expect(progress.lastTrainedAt, isNull);
      expect(progress.suggestedLevel, SkillLevel.beginner);
    });

    test('returns zeroed progress with trimmed name when skill has no matches', () {
      final progress = TrainingStats.skillProgress(
        [makeEntry(id: 1, trainedAt: DateTime(2026, 12, 20), skill: 'Sit')],
        '  Heel  ',
      );
      expect(progress.skill, 'Heel');
      expect(progress.sessions, 0);
      expect(progress.lastTrainedAt, isNull);
      expect(progress.suggestedLevel, SkillLevel.beginner);
    });

    test('returns zeroed progress for blank query skill', () {
      final progress = TrainingStats.skillProgress(
        [makeEntry(id: 1, trainedAt: DateTime(2026, 12, 20), skill: '   ')],
        '   ',
      );
      expect(progress.skill, '');
      expect(progress.sessions, 0);
      expect(progress.suggestedLevel, SkillLevel.beginner);
    });

    test('matches skills case-insensitively and ignores outer whitespace', () {
      final latest = DateTime(2026, 12, 26, 16, 0);
      final entries = [
        makeEntry(id: 1, trainedAt: DateTime(2026, 12, 20), skill: 'leave it', successRate: 0.6),
        makeEntry(id: 2, trainedAt: latest, skill: '  Leave It ', successRate: 0.8),
        makeEntry(id: 3, trainedAt: DateTime(2026, 12, 22), skill: 'Sit', successRate: 1.0),
      ];
      final progress = TrainingStats.skillProgress(entries, 'LEAVE IT');
      expect(progress.skill, 'LEAVE IT');
      expect(progress.sessions, 2);
      expect(progress.averageSuccessRate, closeTo(0.7, 1e-9));
      expect(progress.bestSuccessRate, closeTo(0.8, 1e-9));
      expect(progress.lastTrainedAt, latest);
    });

    test('finds latest lastTrainedAt regardless of entry order', () {
      final latest = DateTime(2026, 12, 26, 18, 45);
      final entries = [
        makeEntry(id: 1, trainedAt: DateTime(2026, 12, 26, 8, 0), skill: 'Stay', successRate: 0.5),
        makeEntry(id: 2, trainedAt: latest, skill: 'Stay', successRate: 0.7),
        makeEntry(id: 3, trainedAt: DateTime(2026, 12, 24, 21, 0), skill: 'Stay', successRate: 0.9),
      ];
      final progress = TrainingStats.skillProgress(entries, 'Stay');
      expect(progress.lastTrainedAt, latest);
      expect(progress.bestSuccessRate, closeTo(0.9, 1e-9));
      expect(progress.averageSuccessRate, closeTo(0.7, 1e-9));
    });

    test('skips non-finite rates and returns 0.0 when all rates are non-finite', () {
      final entries = [
        makeEntry(id: 1, trainedAt: DateTime(2026, 12, 20), skill: 'Spin', successRate: double.nan),
        makeEntry(id: 2, trainedAt: DateTime(2026, 12, 21), skill: 'Spin', successRate: double.negativeInfinity),
      ];
      final progress = TrainingStats.skillProgress(entries, 'Spin');
      expect(progress.sessions, 2);
      expect(progress.averageSuccessRate, 0.0);
      expect(progress.bestSuccessRate, 0.0);
      expect(progress.suggestedLevel, SkillLevel.beginner);
    });

    test('suggests beginner for single perfect session or low average accuracy', () {
      final single = TrainingStats.skillProgress(
        [makeEntry(id: 1, trainedAt: DateTime(2026, 12, 26), skill: 'Bow', successRate: 1.0)],
        'Bow',
      );
      expect(single.suggestedLevel, SkillLevel.beginner);

      final lowAvg = TrainingStats.skillProgress(
        [
          for (var i = 0; i < 6; i++)
            makeEntry(
              id: i + 1,
              trainedAt: DateTime(2026, 12, 10 + i),
              skill: 'Bow',
              successRate: 0.4,
            ),
        ],
        'Bow',
      );
      expect(lowAvg.suggestedLevel, SkillLevel.beginner);
    });

    test('suggests learning for 2+ sessions >=0.45 and 4 sessions with high accuracy', () {
      final twoSessions = TrainingStats.skillProgress(
        [
          makeEntry(id: 1, trainedAt: DateTime(2026, 12, 20), skill: 'Paw', successRate: 0.45),
          makeEntry(id: 2, trainedAt: DateTime(2026, 12, 21), skill: 'Paw', successRate: 0.45),
        ],
        'Paw',
      );
      expect(twoSessions.suggestedLevel, SkillLevel.learning);

      final fourHigh = TrainingStats.skillProgress(
        [
          for (var i = 0; i < 4; i++)
            makeEntry(
              id: i + 1,
              trainedAt: DateTime(2026, 12, 20 + i),
              skill: 'Paw',
              successRate: 0.95,
            ),
        ],
        'Paw',
      );
      expect(fourHigh.suggestedLevel, SkillLevel.learning);
    });

    test('suggests reliable for 5+ sessions >=0.75 until mastery threshold', () {
      final fiveAt075 = TrainingStats.skillProgress(
        [
          for (var i = 0; i < 5; i++)
            makeEntry(
              id: i + 1,
              trainedAt: DateTime(2026, 12, 15 + i),
              skill: 'Stay',
              successRate: 0.75,
            ),
        ],
        'Stay',
      );
      expect(fiveAt075.suggestedLevel, SkillLevel.reliable);

      final fiveAt095 = TrainingStats.skillProgress(
        [
          for (var i = 0; i < 5; i++)
            makeEntry(
              id: i + 1,
              trainedAt: DateTime(2026, 12, 15 + i),
              skill: 'Stay',
              successRate: 0.95,
            ),
        ],
        'Stay',
      );
      expect(fiveAt095.suggestedLevel, SkillLevel.reliable);

      final tenAt089 = TrainingStats.skillProgress(
        [
          for (var i = 0; i < 10; i++)
            makeEntry(
              id: i + 1,
              trainedAt: DateTime(2026, 12, 10 + i),
              skill: 'Stay',
              successRate: 0.89,
            ),
        ],
        'Stay',
      );
      expect(tenAt089.suggestedLevel, SkillLevel.reliable);
    });

    test('suggests mastered for 10+ sessions with average success >=0.90', () {
      final mastered = TrainingStats.skillProgress(
        [
          for (var i = 0; i < 10; i++)
            makeEntry(
              id: i + 1,
              trainedAt: DateTime(2026, 12, 10 + i),
              skill: 'Recall',
              successRate: 0.9,
            ),
        ],
        'Recall',
      );
      expect(mastered.sessions, 10);
      expect(mastered.suggestedLevel, SkillLevel.mastered);
    });
  });

  group('TrainingStats.milestones', () {
    test('returns empty list for empty input', () {
      expect(TrainingStats.milestones(const []), isEmpty);
    });

    test('filters only milestone entries', () {
      final entries = [
        makeEntry(id: 1, trainedAt: DateTime(2026, 12, 20), isMilestone: false),
        makeEntry(id: 2, trainedAt: DateTime(2026, 12, 21), isMilestone: true),
        makeEntry(id: 3, trainedAt: DateTime(2026, 12, 22), isMilestone: false),
      ];
      final result = TrainingStats.milestones(entries);
      expect(result.map((e) => e.id).toList(), [2]);
    });

    test('sorts milestones descending by trainedAt then descending by id', () {
      final sameTime = DateTime(2026, 12, 22, 10, 0);
      final entries = [
        makeEntry(id: 1, trainedAt: DateTime(2026, 12, 20), isMilestone: true),
        makeEntry(id: 2, trainedAt: sameTime, isMilestone: true),
        makeEntry(id: 5, trainedAt: sameTime, isMilestone: true),
        makeEntry(id: 3, trainedAt: DateTime(2026, 12, 25), isMilestone: true),
        makeEntry(id: 4, trainedAt: DateTime(2026, 12, 26), isMilestone: false),
      ];
      final result = TrainingStats.milestones(entries);
      expect(result.map((e) => e.id).toList(), [3, 5, 2, 1]);
    });

    test('does not mutate the input list order', () {
      final entries = [
        makeEntry(id: 1, trainedAt: DateTime(2026, 12, 20), isMilestone: true),
        makeEntry(id: 2, trainedAt: DateTime(2026, 12, 25), isMilestone: true),
      ];
      final result = TrainingStats.milestones(entries);
      expect(result.first.id, 2);
      expect(entries.first.id, 1);
    });
  });

  group('TrainingStats.minutesInRange', () {
    test('returns 0 for empty entries', () {
      expect(
        TrainingStats.minutesInRange(
          const [],
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 31),
        ),
        0,
      );
    });

    test('sums minutes inclusively ignoring time-of-day components', () {
      final entries = [
        makeEntry(id: 1, trainedAt: DateTime(2026, 11, 30, 23, 59), durationMinutes: 30),
        makeEntry(id: 2, trainedAt: DateTime(2026, 12, 1, 0, 1), durationMinutes: 10),
        makeEntry(id: 3, trainedAt: DateTime(2026, 12, 15, 12, 0), durationMinutes: 15),
        makeEntry(id: 4, trainedAt: DateTime(2026, 12, 31, 23, 59), durationMinutes: 20),
        makeEntry(id: 5, trainedAt: DateTime(2027, 1, 1, 0, 1), durationMinutes: 40),
      ];
      expect(
        TrainingStats.minutesInRange(
          entries,
          DateTime(2026, 12, 1, 18, 0),
          DateTime(2026, 12, 31, 6, 0),
        ),
        45,
      );
    });

    test('returns 0 when end date precedes start date', () {
      final entries = [
        makeEntry(id: 1, trainedAt: DateTime(2026, 12, 10), durationMinutes: 25),
      ];
      expect(
        TrainingStats.minutesInRange(
          entries,
          DateTime(2026, 12, 20),
          DateTime(2026, 12, 5),
        ),
        0,
      );
    });

    test('handles single-day range and year-boundary span', () {
      final entries = [
        makeEntry(id: 1, trainedAt: DateTime(2026, 12, 31, 8, 0), durationMinutes: 12),
        makeEntry(id: 2, trainedAt: DateTime(2027, 1, 1, 9, 0), durationMinutes: 18),
      ];
      expect(
        TrainingStats.minutesInRange(
          entries,
          DateTime(2026, 12, 31),
          DateTime(2026, 12, 31),
        ),
        12,
      );
      expect(
        TrainingStats.minutesInRange(
          entries,
          DateTime(2026, 12, 31),
          DateTime(2027, 1, 1),
        ),
        30,
      );
    });

    test('returns 0 when no entries fall within the range', () {
      final entries = [
        makeEntry(id: 1, trainedAt: DateTime(2026, 11, 1), durationMinutes: 15),
        makeEntry(id: 2, trainedAt: DateTime(2027, 1, 10), durationMinutes: 20),
      ];
      expect(
        TrainingStats.minutesInRange(
          entries,
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 31),
        ),
        0,
      );
    });
  });

  group('TrainingStats.mostPractisedSkill', () {
    test('returns null for empty list', () {
      expect(TrainingStats.mostPractisedSkill(const []), isNull);
    });

    test('returns null when all entries have blank skill names', () {
      expect(
        TrainingStats.mostPractisedSkill([
          makeEntry(id: 1, trainedAt: DateTime(2026, 12, 25), skill: ''),
          makeEntry(id: 2, trainedAt: DateTime(2026, 12, 26), skill: '   '),
        ]),
        isNull,
      );
    });

    test('aggregates case-insensitively and returns the highest-count skill', () {
      final entries = [
        makeEntry(id: 1, trainedAt: DateTime(2026, 12, 20), skill: 'Sit'),
        makeEntry(id: 2, trainedAt: DateTime(2026, 12, 21), skill: 'Recall'),
        makeEntry(id: 3, trainedAt: DateTime(2026, 12, 22), skill: 'recall'),
        makeEntry(id: 4, trainedAt: DateTime(2026, 12, 23), skill: '  RECALL  '),
      ];
      expect(TrainingStats.mostPractisedSkill(entries), 'Recall');
    });

    test('breaks ties deterministically alphabetically by normalized name', () {
      final entries = [
        makeEntry(id: 1, trainedAt: DateTime(2026, 12, 20), skill: 'Stay'),
        makeEntry(id: 2, trainedAt: DateTime(2026, 12, 21), skill: 'Drop it'),
        makeEntry(id: 3, trainedAt: DateTime(2026, 12, 22), skill: 'stay'),
        makeEntry(id: 4, trainedAt: DateTime(2026, 12, 23), skill: 'drop it'),
      ];
      expect(TrainingStats.mostPractisedSkill(entries), 'Drop it');
    });
  });
}
