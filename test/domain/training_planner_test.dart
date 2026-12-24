import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/date_utils.dart';
import 'package:pawlog/domain/logic/training_planner.dart';
import 'package:pawlog/domain/logic/training_validators.dart';
import 'package:pawlog/domain/models/training.dart';

void main() {
  TrainingGoalRecord makeGoal({
    required SkillLevel currentLevel,
    required SkillLevel targetLevel,
    bool isActive = true,
    DateTime? targetDate,
  }) {
    final stamp = DateTime(2026, 12, 1, 9, 0);
    return TrainingGoalRecord(
      id: 1,
      petId: 1,
      skill: 'Recall',
      category: TrainingCategory.recall,
      targetLevel: targetLevel,
      targetDate: targetDate,
      currentLevel: currentLevel,
      isActive: isActive,
      createdAt: stamp,
      updatedAt: stamp,
    );
  }

  group('TrainingCategory enum', () {
    test('contains all 7 training categories', () {
      expect(TrainingCategory.values.length, 7);
      expect(
        TrainingCategory.values,
        containsAll([
          TrainingCategory.obedience,
          TrainingCategory.tricks,
          TrainingCategory.socialisation,
          TrainingCategory.leashSkills,
          TrainingCategory.recall,
          TrainingCategory.behaviour,
          TrainingCategory.enrichment,
        ]),
      );
    });

    test('exposes unique storageKeys and non-empty labels', () {
      final keys = <String>{};
      for (final category in TrainingCategory.values) {
        expect(category.label, isNotEmpty);
        expect(category.storageKey, isNotEmpty);
        expect(keys.add(category.storageKey), isTrue);
      }
      expect(keys.length, TrainingCategory.values.length);
    });

    test('fromStorageKey round-trips all values and falls back to obedience', () {
      for (final category in TrainingCategory.values) {
        expect(
          TrainingCategory.fromStorageKey(category.storageKey),
          category,
        );
      }
      expect(TrainingCategory.fromStorageKey(null), TrainingCategory.obedience);
      expect(
        TrainingCategory.fromStorageKey('unknown'),
        TrainingCategory.obedience,
      );
      expect(TrainingCategory.fromStorageKey(''), TrainingCategory.obedience);
    });

    test('tryParseStrict matches exact storageKeys and rejects invalid inputs', () {
      for (final category in TrainingCategory.values) {
        expect(
          TrainingCategory.tryParseStrict(category.storageKey),
          category,
        );
      }
      expect(TrainingCategory.tryParseStrict('leashSkills'), isNull);
      expect(TrainingCategory.tryParseStrict('RECALL'), isNull);
      expect(TrainingCategory.tryParseStrict('unknown'), isNull);
      expect(TrainingCategory.tryParseStrict(null), isNull);
      expect(TrainingCategory.tryParseStrict(42), isNull);
    });
  });

  group('SkillLevel enum', () {
    test('orders ranks strictly from beginner to mastered', () {
      expect(SkillLevel.beginner.rank, 1);
      expect(SkillLevel.learning.rank, 2);
      expect(SkillLevel.reliable.rank, 3);
      expect(SkillLevel.mastered.rank, 4);
      expect(SkillLevel.beginner.rank, lessThan(SkillLevel.learning.rank));
      expect(SkillLevel.learning.rank, lessThan(SkillLevel.reliable.rank));
      expect(SkillLevel.reliable.rank, lessThan(SkillLevel.mastered.rank));
    });

    test('exposes unique storageKeys, non-empty labels, and fromStorageKey fallback', () {
      final keys = <String>{};
      for (final level in SkillLevel.values) {
        expect(level.label, isNotEmpty);
        expect(level.storageKey, isNotEmpty);
        expect(keys.add(level.storageKey), isTrue);
        expect(SkillLevel.fromStorageKey(level.storageKey), level);
      }
      expect(keys.length, 4);
      expect(SkillLevel.fromStorageKey(null), SkillLevel.beginner);
      expect(SkillLevel.fromStorageKey('expert'), SkillLevel.beginner);
    });

    test('tryParseStrict accepts exact keys and rejects invalid inputs', () {
      for (final level in SkillLevel.values) {
        expect(SkillLevel.tryParseStrict(level.storageKey), level);
      }
      expect(SkillLevel.tryParseStrict('MASTERED'), isNull);
      expect(SkillLevel.tryParseStrict(''), isNull);
      expect(SkillLevel.tryParseStrict(null), isNull);
      expect(SkillLevel.tryParseStrict(3), isNull);
    });
  });

  group('TrainingGoalRecord.progressRatio', () {
    test('computes rank ratio toward mastered level', () {
      expect(
        makeGoal(
          currentLevel: SkillLevel.beginner,
          targetLevel: SkillLevel.mastered,
        ).progressRatio,
        closeTo(0.25, 1e-9),
      );
      expect(
        makeGoal(
          currentLevel: SkillLevel.learning,
          targetLevel: SkillLevel.mastered,
        ).progressRatio,
        closeTo(0.5, 1e-9),
      );
      expect(
        makeGoal(
          currentLevel: SkillLevel.reliable,
          targetLevel: SkillLevel.mastered,
        ).progressRatio,
        closeTo(0.75, 1e-9),
      );
      expect(
        makeGoal(
          currentLevel: SkillLevel.mastered,
          targetLevel: SkillLevel.mastered,
        ).progressRatio,
        closeTo(1.0, 1e-9),
      );
    });

    test('clamps to 1.0 when currentLevel meets or exceeds targetLevel', () {
      expect(
        makeGoal(
          currentLevel: SkillLevel.beginner,
          targetLevel: SkillLevel.beginner,
        ).progressRatio,
        1.0,
      );
      expect(
        makeGoal(
          currentLevel: SkillLevel.mastered,
          targetLevel: SkillLevel.learning,
        ).progressRatio,
        1.0,
      );
    });

    test('computes intermediate target ratios accurately', () {
      expect(
        makeGoal(
          currentLevel: SkillLevel.beginner,
          targetLevel: SkillLevel.reliable,
        ).progressRatio,
        closeTo(1 / 3, 1e-9),
      );
      expect(
        makeGoal(
          currentLevel: SkillLevel.learning,
          targetLevel: SkillLevel.reliable,
        ).progressRatio,
        closeTo(2 / 3, 1e-9),
      );
    });
  });

  group('TrainingPlanner.curriculumFor', () {
    test('provides a non-empty unique ordered list for every category', () {
      for (final category in TrainingCategory.values) {
        final curriculum = TrainingPlanner.curriculumFor(category);
        expect(curriculum.length, greaterThanOrEqualTo(5));
        final lower = curriculum.map((s) => s.trim().toLowerCase()).toSet();
        expect(lower.length, curriculum.length);
        for (final skill in curriculum) {
          expect(skill.trim(), isNotEmpty);
        }
      }
    });

    test('returns an unmodifiable curriculum list', () {
      final curriculum =
          TrainingPlanner.curriculumFor(TrainingCategory.obedience);
      expect(() => curriculum.add('Roll'), throwsUnsupportedError);
    });
  });

  group('TrainingPlanner.suggestedSessionMinutes', () {
    test('returns baseline minutes when ageMonths is null', () {
      expect(
        TrainingPlanner.suggestedSessionMinutes(
          category: TrainingCategory.tricks,
        ),
        10,
      );
      expect(
        TrainingPlanner.suggestedSessionMinutes(
          category: TrainingCategory.obedience,
        ),
        15,
      );
      expect(
        TrainingPlanner.suggestedSessionMinutes(
          category: TrainingCategory.leashSkills,
        ),
        20,
      );
      expect(
        TrainingPlanner.suggestedSessionMinutes(
          category: TrainingCategory.enrichment,
        ),
        15,
      );
    });

    test('shortens sessions for puppies and adolescents', () {
      expect(
        TrainingPlanner.suggestedSessionMinutes(
          ageMonths: 3,
          category: TrainingCategory.tricks,
        ),
        5,
      );
      expect(
        TrainingPlanner.suggestedSessionMinutes(
          ageMonths: 4,
          category: TrainingCategory.obedience,
        ),
        8,
      );
      expect(
        TrainingPlanner.suggestedSessionMinutes(
          ageMonths: 5,
          category: TrainingCategory.leashSkills,
        ),
        10,
      );
      expect(
        TrainingPlanner.suggestedSessionMinutes(
          ageMonths: 6,
          category: TrainingCategory.obedience,
        ),
        11,
      );
      expect(
        TrainingPlanner.suggestedSessionMinutes(
          ageMonths: 11,
          category: TrainingCategory.leashSkills,
        ),
        15,
      );
    });

    test('uses full duration for adults and moderates for seniors', () {
      expect(
        TrainingPlanner.suggestedSessionMinutes(
          ageMonths: 12,
          category: TrainingCategory.leashSkills,
        ),
        20,
      );
      expect(
        TrainingPlanner.suggestedSessionMinutes(
          ageMonths: 83,
          category: TrainingCategory.obedience,
        ),
        15,
      );
      expect(
        TrainingPlanner.suggestedSessionMinutes(
          ageMonths: 84,
          category: TrainingCategory.obedience,
        ),
        11,
      );
      expect(
        TrainingPlanner.suggestedSessionMinutes(
          ageMonths: 120,
          category: TrainingCategory.tricks,
        ),
        8,
      );
    });

    test('throws ArgumentError when ageMonths is negative', () {
      expect(
        () => TrainingPlanner.suggestedSessionMinutes(
          ageMonths: -1,
          category: TrainingCategory.obedience,
        ),
        throwsArgumentError,
      );
    });
  });

  group('TrainingPlanner.nextSkillSuggestions', () {
    test('returns first 5 skills when nothing is mastered', () {
      final curriculum =
          TrainingPlanner.curriculumFor(TrainingCategory.obedience);
      final suggestions = TrainingPlanner.nextSkillSuggestions(
        masteredSkills: const [],
        category: TrainingCategory.obedience,
      );
      expect(suggestions.length, 5);
      expect(suggestions, curriculum.take(5).toList());
    });

    test('excludes mastered skills case-insensitively and trimmed', () {
      final suggestions = TrainingPlanner.nextSkillSuggestions(
        masteredSkills: const ['  sit ', 'DOWN', 'leave it', '   '],
        category: TrainingCategory.obedience,
      );
      expect(
        suggestions,
        ['Stay', 'Drop it', 'Wait at doors', 'Settle on mat', 'Heel'],
      );
    });

    test('caps results at 5 and ignores skills outside the category', () {
      final suggestions = TrainingPlanner.nextSkillSuggestions(
        masteredSkills: const ['Spin', 'Roll over'],
        category: TrainingCategory.recall,
      );
      expect(suggestions.length, 5);
      expect(
        suggestions,
        TrainingPlanner.curriculumFor(TrainingCategory.recall).take(5).toList(),
      );
    });

    test('returns fewer than 5 or empty when most or all skills are mastered', () {
      final curriculum =
          TrainingPlanner.curriculumFor(TrainingCategory.enrichment);
      final remaining = TrainingPlanner.nextSkillSuggestions(
        masteredSkills: curriculum.take(curriculum.length - 2).toList(),
        category: TrainingCategory.enrichment,
      );
      expect(remaining, curriculum.skip(curriculum.length - 2).toList());

      final none = TrainingPlanner.nextSkillSuggestions(
        masteredSkills: curriculum,
        category: TrainingCategory.enrichment,
      );
      expect(none, isEmpty);
    });
  });

  group('TrainingPlanner.shouldLevelUp', () {
    test('returns true at and above exact thresholds', () {
      expect(
        TrainingPlanner.shouldLevelUp(
          averageSuccessRate: 0.85,
          sessionsAtLevel: 5,
        ),
        isTrue,
      );
      expect(
        TrainingPlanner.shouldLevelUp(
          averageSuccessRate: 0.96,
          sessionsAtLevel: 12,
        ),
        isTrue,
      );
    });

    test('returns false when either threshold is not met', () {
      expect(
        TrainingPlanner.shouldLevelUp(
          averageSuccessRate: 0.849,
          sessionsAtLevel: 5,
        ),
        isFalse,
      );
      expect(
        TrainingPlanner.shouldLevelUp(
          averageSuccessRate: 0.95,
          sessionsAtLevel: 4,
        ),
        isFalse,
      );
      expect(
        TrainingPlanner.shouldLevelUp(
          averageSuccessRate: 0.0,
          sessionsAtLevel: 0,
        ),
        isFalse,
      );
    });

    test('returns false for non-finite success rates', () {
      expect(
        TrainingPlanner.shouldLevelUp(
          averageSuccessRate: double.nan,
          sessionsAtLevel: 10,
        ),
        isFalse,
      );
      expect(
        TrainingPlanner.shouldLevelUp(
          averageSuccessRate: double.infinity,
          sessionsAtLevel: 10,
        ),
        isFalse,
      );
    });
  });

  group('TrainingPlanner.restDayAdvice', () {
    test('returns distinct non-empty advice across all volume tiers', () {
      final idle = TrainingPlanner.restDayAdvice(
        sessionsThisWeek: 0,
        totalMinutesThisWeek: 0,
      );
      final light = TrainingPlanner.restDayAdvice(
        sessionsThisWeek: 1,
        totalMinutesThisWeek: 15,
      );
      final balanced = TrainingPlanner.restDayAdvice(
        sessionsThisWeek: 3,
        totalMinutesThisWeek: 45,
      );
      final solid = TrainingPlanner.restDayAdvice(
        sessionsThisWeek: 6,
        totalMinutesThisWeek: 90,
      );
      final high = TrainingPlanner.restDayAdvice(
        sessionsThisWeek: 10,
        totalMinutesThisWeek: 150,
      );

      for (final message in [idle, light, balanced, solid, high]) {
        expect(message.trim(), isNotEmpty);
      }
      expect({idle, light, balanced, solid, high}.length, 5);
    });

    test('triggers high-volume rest advice on either sessions or minutes', () {
      final bySessions = TrainingPlanner.restDayAdvice(
        sessionsThisWeek: 10,
        totalMinutesThisWeek: 60,
      );
      final byMinutes = TrainingPlanner.restDayAdvice(
        sessionsThisWeek: 4,
        totalMinutesThisWeek: 180,
      );
      expect(bySessions, byMinutes);
      expect(bySessions.toLowerCase(), contains('rest day'));
    });
  });

  group('TrainingValidators', () {
    test('validateSkill requires trimmed non-empty value up to 80 chars', () {
      expect(TrainingValidators.validateSkill(null), isNotNull);
      expect(TrainingValidators.validateSkill(''), isNotNull);
      expect(TrainingValidators.validateSkill('   '), isNotNull);
      expect(TrainingValidators.validateSkill('s' * 81), isNotNull);
      expect(TrainingValidators.validateSkill('Recall'), isNull);
      expect(TrainingValidators.validateSkill('  ${'s' * 80}  '), isNull);
    });

    test('validateDurationMinutes accepts whole minutes 1..240 inclusive', () {
      expect(TrainingValidators.validateDurationMinutes('1'), isNull);
      expect(TrainingValidators.validateDurationMinutes(' 25 '), isNull);
      expect(TrainingValidators.validateDurationMinutes('240'), isNull);
      expect(TrainingValidators.validateDurationMinutes(null), isNotNull);
      expect(TrainingValidators.validateDurationMinutes(''), isNotNull);
      expect(TrainingValidators.validateDurationMinutes('0'), isNotNull);
      expect(TrainingValidators.validateDurationMinutes('-10'), isNotNull);
      expect(TrainingValidators.validateDurationMinutes('241'), isNotNull);
      expect(TrainingValidators.validateDurationMinutes('15.5'), isNotNull);
      expect(TrainingValidators.validateDurationMinutes('ten'), isNotNull);
    });

    test('validateSuccessRate accepts percent inputs 0..100 inclusive', () {
      expect(TrainingValidators.validateSuccessRate('0'), isNull);
      expect(TrainingValidators.validateSuccessRate(' 87.5 '), isNull);
      expect(TrainingValidators.validateSuccessRate('100'), isNull);
      expect(TrainingValidators.validateSuccessRate(null), isNotNull);
      expect(TrainingValidators.validateSuccessRate(''), isNotNull);
      expect(TrainingValidators.validateSuccessRate('-0.1'), isNotNull);
      expect(TrainingValidators.validateSuccessRate('100.1'), isNotNull);
      expect(TrainingValidators.validateSuccessRate('NaN'), isNotNull);
      expect(TrainingValidators.validateSuccessRate('Infinity'), isNotNull);
      expect(TrainingValidators.validateSuccessRate('high'), isNotNull);
    });

    test('validateNotes is optional and enforces max 500 trimmed chars', () {
      expect(TrainingValidators.validateNotes(null), isNull);
      expect(TrainingValidators.validateNotes(''), isNull);
      expect(TrainingValidators.validateNotes('   '), isNull);
      expect(TrainingValidators.validateNotes('Practised in quiet park'), isNull);
      expect(TrainingValidators.validateNotes('  ${'n' * 500}  '), isNull);
      expect(TrainingValidators.validateNotes('n' * 501), isNotNull);
    });
  });

  group('Fixed-date parsing and record integration', () {
    test('constructs TrainingEntryRecord from parsed fixed ISO date and strict category', () {
      final trainedAt = PawDateUtils.tryParseIso('2026-12-26T17:56:12Z')!;
      final category = TrainingCategory.tryParseStrict('leash_skills')!;
      final entry = TrainingEntryRecord(
        id: 12,
        petId: 3,
        trainedAt: trainedAt,
        skill: 'Loose leash indoors',
        category: category,
        durationMinutes: 15,
        successRate: 0.85,
        isMilestone: true,
        notes: 'Stayed relaxed near front door',
      );
      expect(entry.trainedAt, DateTime.utc(2026, 12, 26, 17, 56, 12));
      expect(entry.category, TrainingCategory.leashSkills);
      expect(entry.isMilestone, isTrue);
      expect(entry.durationMinutes, 15);
      expect(entry.successRate, closeTo(0.85, 1e-9));
    });

    test('constructs TrainingGoalRecord from parsed fixed dates and strict enums', () {
      final createdAt = PawDateUtils.tryParseIso('2026-12-01T08:00:00')!;
      final targetDate = PawDateUtils.tryParseIso('2027-01-15T08:00:00')!;
      final category = TrainingCategory.tryParseStrict('behaviour')!;
      final current = SkillLevel.tryParseStrict('learning')!;
      final target = SkillLevel.tryParseStrict('mastered')!;

      final goal = TrainingGoalRecord(
        id: 4,
        petId: 3,
        skill: 'Default settle',
        category: category,
        targetLevel: target,
        targetDate: targetDate,
        currentLevel: current,
        createdAt: createdAt,
        updatedAt: createdAt,
      );
      expect(goal.isActive, isTrue);
      expect(goal.category, TrainingCategory.behaviour);
      expect(goal.targetDate, DateTime(2027, 1, 15, 8, 0));
      expect(goal.progressRatio, closeTo(0.5, 1e-9));
      expect(PawDateUtils.tryParseIso('not-a-date'), isNull);
    });
  });
}
