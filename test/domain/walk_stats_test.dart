import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/date_utils.dart';
import 'package:pawlog/domain/logic/walk_stats.dart';
import 'package:pawlog/domain/logic/walk_validators.dart';
import 'package:pawlog/domain/models/walk.dart';

void main() {
  WalkLogRecord makeWalk({
    required int id,
    required DateTime startedAt,
    int durationMinutes = 30,
    double distanceKm = 2.0,
    WalkIntensity intensity = WalkIntensity.moderate,
    String? routeNotes,
    String? notes,
  }) {
    return WalkLogRecord(
      id: id,
      petId: 1,
      startedAt: startedAt,
      durationMinutes: durationMinutes,
      distanceKm: distanceKm,
      intensity: intensity,
      routeNotes: routeNotes,
      notes: notes,
    );
  }

  WalkGoalRecord makeGoal({
    double weeklyDistanceKm = 20.0,
    int weeklyMinutes = 240,
    int dailyWalks = 2,
    bool isActive = true,
  }) {
    final stamp = DateTime(2026, 12, 1, 9, 0);
    return WalkGoalRecord(
      id: 1,
      petId: 1,
      weeklyDistanceKm: weeklyDistanceKm,
      weeklyMinutes: weeklyMinutes,
      dailyWalks: dailyWalks,
      isActive: isActive,
      createdAt: stamp,
      updatedAt: stamp,
    );
  }

  group('WalkStats.summarize', () {
    test('returns zeroed summary for empty walk list', () {
      final summary = WalkStats.summarize(const []);
      expect(summary.walkCount, 0);
      expect(summary.totalKm, 0.0);
      expect(summary.totalMinutes, 0);
      expect(summary.averageKm, 0.0);
      expect(summary.averageMinutes, 0.0);
      expect(summary.longestKm, 0.0);
      expect(summary.activeDays, 0);
    });

    test('summarizes a single walk accurately', () {
      final summary = WalkStats.summarize([
        makeWalk(
          id: 1,
          startedAt: DateTime(2026, 12, 14, 8, 0),
          durationMinutes: 45,
          distanceKm: 3.5,
        ),
      ]);
      expect(summary.walkCount, 1);
      expect(summary.totalKm, closeTo(3.5, 1e-9));
      expect(summary.totalMinutes, 45);
      expect(summary.averageKm, closeTo(3.5, 1e-9));
      expect(summary.averageMinutes, closeTo(45.0, 1e-9));
      expect(summary.longestKm, closeTo(3.5, 1e-9));
      expect(summary.activeDays, 1);
    });

    test('aggregates totals, averages, longest walk, and distinct active days', () {
      final walks = [
        makeWalk(
          id: 1,
          startedAt: DateTime(2026, 12, 14, 7, 30),
          durationMinutes: 30,
          distanceKm: 2.0,
        ),
        makeWalk(
          id: 2,
          startedAt: DateTime(2026, 12, 14, 18, 0),
          durationMinutes: 40,
          distanceKm: 3.0,
        ),
        makeWalk(
          id: 3,
          startedAt: DateTime(2026, 12, 16, 8, 15),
          durationMinutes: 50,
          distanceKm: 5.0,
        ),
      ];
      final summary = WalkStats.summarize(walks);
      expect(summary.walkCount, 3);
      expect(summary.totalKm, closeTo(10.0, 1e-9));
      expect(summary.totalMinutes, 120);
      expect(summary.averageKm, closeTo(10.0 / 3.0, 1e-9));
      expect(summary.averageMinutes, closeTo(40.0, 1e-9));
      expect(summary.longestKm, closeTo(5.0, 1e-9));
      expect(summary.activeDays, 2);
    });
  });

  group('WalkStats.summarizeWeek', () {
    test('includes only walks inside inclusive 7-day window', () {
      final weekStart = DateTime(2026, 12, 14); // Monday
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 12, 13, 23, 59), distanceKm: 9.0),
        makeWalk(id: 2, startedAt: DateTime(2026, 12, 14, 0, 0), distanceKm: 2.0),
        makeWalk(id: 3, startedAt: DateTime(2026, 12, 17, 12, 0), distanceKm: 3.0),
        makeWalk(id: 4, startedAt: DateTime(2026, 12, 20, 23, 59), distanceKm: 4.0),
        makeWalk(id: 5, startedAt: DateTime(2026, 12, 21, 0, 0), distanceKm: 8.0),
      ];
      final summary = WalkStats.summarizeWeek(walks, weekStart);
      expect(summary.walkCount, 3);
      expect(summary.totalKm, closeTo(9.0, 1e-9));
      expect(summary.totalMinutes, 90);
      expect(summary.activeDays, 3);
    });

    test('strips time component from weekStart', () {
      final summary = WalkStats.summarizeWeek(
        [
          makeWalk(id: 1, startedAt: DateTime(2026, 12, 14, 6, 30), distanceKm: 2.5),
        ],
        DateTime(2026, 12, 14, 22, 45),
      );
      expect(summary.walkCount, 1);
      expect(summary.totalKm, closeTo(2.5, 1e-9));
    });

    test('handles week spanning a year boundary', () {
      final weekStart = DateTime(2026, 12, 28);
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 12, 31, 9, 0), distanceKm: 3.0),
        makeWalk(id: 2, startedAt: DateTime(2027, 1, 3, 17, 0), distanceKm: 2.0),
        makeWalk(id: 3, startedAt: DateTime(2027, 1, 4, 8, 0), distanceKm: 5.0),
      ];
      final summary = WalkStats.summarizeWeek(walks, weekStart);
      expect(summary.walkCount, 2);
      expect(summary.totalKm, closeTo(5.0, 1e-9));
    });
  });

  group('WalkStats.goalProgress', () {
    test('returns zero progress when no walks logged', () {
      final progress = WalkStats.goalProgress(
        goal: makeGoal(weeklyDistanceKm: 20.0, weeklyMinutes: 200, dailyWalks: 2),
        walks: const [],
        weekStart: DateTime(2026, 12, 14),
        now: DateTime(2026, 12, 15, 12, 0),
      );
      expect(progress.distanceRatio, 0.0);
      expect(progress.minutesRatio, 0.0);
      expect(progress.walksToday, 0);
      expect(progress.dailyGoalMet, isFalse);
      expect(progress.weeklyGoalMet, isFalse);
    });

    test('computes partial weekly ratios and dailyGoalMet for fixed date', () {
      final walks = [
        makeWalk(
          id: 1,
          startedAt: DateTime(2026, 12, 14, 8, 0),
          durationMinutes: 60,
          distanceKm: 5.0,
        ),
        makeWalk(
          id: 2,
          startedAt: DateTime(2026, 12, 15, 7, 30),
          durationMinutes: 30,
          distanceKm: 2.5,
        ),
        makeWalk(
          id: 3,
          startedAt: DateTime(2026, 12, 15, 18, 0),
          durationMinutes: 30,
          distanceKm: 2.5,
        ),
      ];
      final progress = WalkStats.goalProgress(
        goal: makeGoal(weeklyDistanceKm: 20.0, weeklyMinutes: 240, dailyWalks: 2),
        walks: walks,
        weekStart: DateTime(2026, 12, 14),
        now: DateTime(2026, 12, 15, 20, 0),
      );
      expect(progress.distanceRatio, closeTo(0.5, 1e-9));
      expect(progress.minutesRatio, closeTo(0.5, 1e-9));
      expect(progress.walksToday, 2);
      expect(progress.dailyGoalMet, isTrue);
      expect(progress.weeklyGoalMet, isFalse);
    });

    test('keeps ratios uncapped above 1.0 when weekly goal is exceeded', () {
      final walks = [
        makeWalk(
          id: 1,
          startedAt: DateTime(2026, 12, 14, 8, 0),
          durationMinutes: 150,
          distanceKm: 12.0,
        ),
        makeWalk(
          id: 2,
          startedAt: DateTime(2026, 12, 16, 8, 0),
          durationMinutes: 150,
          distanceKm: 13.0,
        ),
      ];
      final progress = WalkStats.goalProgress(
        goal: makeGoal(weeklyDistanceKm: 20.0, weeklyMinutes: 200, dailyWalks: 2),
        walks: walks,
        weekStart: DateTime(2026, 12, 14),
        now: DateTime(2026, 12, 16, 18, 0),
      );
      expect(progress.distanceRatio, closeTo(1.25, 1e-9));
      expect(progress.minutesRatio, closeTo(1.5, 1e-9));
      expect(progress.walksToday, 1);
      expect(progress.dailyGoalMet, isFalse);
      expect(progress.weeklyGoalMet, isTrue);
    });

    test('requires both distance and minutes targets when both are positive', () {
      final walks = [
        makeWalk(
          id: 1,
          startedAt: DateTime(2026, 12, 14, 8, 0),
          durationMinutes: 100,
          distanceKm: 22.0,
        ),
      ];
      final progress = WalkStats.goalProgress(
        goal: makeGoal(weeklyDistanceKm: 20.0, weeklyMinutes: 200, dailyWalks: 1),
        walks: walks,
        weekStart: DateTime(2026, 12, 14),
        now: DateTime(2026, 12, 14, 12, 0),
      );
      expect(progress.distanceRatio, closeTo(1.1, 1e-9));
      expect(progress.minutesRatio, closeTo(0.5, 1e-9));
      expect(progress.weeklyGoalMet, isFalse);
    });

    test('supports distance-only and zero-target goals without NaN', () {
      final walks = [
        makeWalk(
          id: 1,
          startedAt: DateTime(2026, 12, 14, 8, 0),
          durationMinutes: 40,
          distanceKm: 10.0,
        ),
      ];
      final distanceOnly = WalkStats.goalProgress(
        goal: makeGoal(weeklyDistanceKm: 10.0, weeklyMinutes: 0, dailyWalks: 1),
        walks: walks,
        weekStart: DateTime(2026, 12, 14),
        now: DateTime(2026, 12, 14, 12, 0),
      );
      expect(distanceOnly.distanceRatio, closeTo(1.0, 1e-9));
      expect(distanceOnly.minutesRatio, 0.0);
      expect(distanceOnly.weeklyGoalMet, isTrue);

      final allZero = WalkStats.goalProgress(
        goal: makeGoal(weeklyDistanceKm: 0.0, weeklyMinutes: 0, dailyWalks: 0),
        walks: walks,
        weekStart: DateTime(2026, 12, 14),
        now: DateTime(2026, 12, 14, 12, 0),
      );
      expect(allZero.distanceRatio, 0.0);
      expect(allZero.minutesRatio, 0.0);
      expect(allZero.dailyGoalMet, isFalse);
      expect(allZero.weeklyGoalMet, isFalse);
    });
  });

  group('WalkStats.currentStreakDays', () {
    test('returns 0 for empty list', () {
      expect(
        WalkStats.currentStreakDays(const [], DateTime(2026, 12, 20, 12, 0)),
        0,
      );
    });

    test('counts consecutive days ending today and deduplicates same day', () {
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 12, 20, 7, 0)),
        makeWalk(id: 2, startedAt: DateTime(2026, 12, 20, 18, 0)),
        makeWalk(id: 3, startedAt: DateTime(2026, 12, 19, 9, 0)),
        makeWalk(id: 4, startedAt: DateTime(2026, 12, 18, 21, 0)),
        makeWalk(id: 5, startedAt: DateTime(2026, 12, 16, 8, 0)),
      ];
      expect(
        WalkStats.currentStreakDays(walks, DateTime(2026, 12, 20, 22, 0)),
        3,
      );
    });

    test('counts streak ending yesterday when no walk logged today yet', () {
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 12, 19, 17, 0)),
        makeWalk(id: 2, startedAt: DateTime(2026, 12, 18, 8, 0)),
      ];
      expect(
        WalkStats.currentStreakDays(walks, DateTime(2026, 12, 20, 7, 0)),
        2,
      );
    });

    test('returns 0 when most recent walk is two or more days old', () {
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 12, 18, 23, 59)),
      ];
      expect(
        WalkStats.currentStreakDays(walks, DateTime(2026, 12, 20, 0, 1)),
        0,
      );
    });

    test('handles month boundary and ignores future walk dates', () {
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 3, 5, 8, 0)),
        makeWalk(id: 2, startedAt: DateTime(2026, 3, 1, 8, 0)),
        makeWalk(id: 3, startedAt: DateTime(2026, 2, 28, 8, 0)),
        makeWalk(id: 4, startedAt: DateTime(2026, 2, 27, 8, 0)),
      ];
      expect(
        WalkStats.currentStreakDays(walks, DateTime(2026, 3, 1, 15, 0)),
        3,
      );
    });
  });

  group('WalkStats.bestDayKm and walksOnDay', () {
    test('bestDayKm returns 0.0 when empty', () {
      expect(WalkStats.bestDayKm(const []), 0.0);
    });

    test('bestDayKm sums multiple walks on the same day', () {
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 12, 10, 7, 0), distanceKm: 3.0),
        makeWalk(id: 2, startedAt: DateTime(2026, 12, 10, 19, 0), distanceKm: 4.5),
        makeWalk(id: 3, startedAt: DateTime(2026, 12, 11, 8, 0), distanceKm: 6.0),
      ];
      expect(WalkStats.bestDayKm(walks), closeTo(7.5, 1e-9));
    });

    test('walksOnDay filters to requested day and sorts chronologically', () {
      final walks = [
        makeWalk(id: 3, startedAt: DateTime(2026, 12, 15, 18, 0)),
        makeWalk(id: 1, startedAt: DateTime(2026, 12, 14, 23, 59)),
        makeWalk(id: 5, startedAt: DateTime(2026, 12, 15, 7, 30)),
        makeWalk(id: 2, startedAt: DateTime(2026, 12, 15, 7, 30)),
        makeWalk(id: 4, startedAt: DateTime(2026, 12, 16, 0, 1)),
      ];
      final result = WalkStats.walksOnDay(walks, DateTime(2026, 12, 15, 12, 0));
      expect(result.map((w) => w.id).toList(), [2, 5, 3]);
    });

    test('walksOnDay returns empty list when no walks match', () {
      final walks = [
        makeWalk(id: 1, startedAt: DateTime(2026, 12, 14, 8, 0)),
      ];
      expect(WalkStats.walksOnDay(walks, DateTime(2026, 12, 15)), isEmpty);
    });
  });

  group('WalkValidators', () {
    test('validateDistanceKm accepts 0..200 inclusive and rejects invalid values', () {
      expect(WalkValidators.validateDistanceKm('0'), isNull);
      expect(WalkValidators.validateDistanceKm('3.75'), isNull);
      expect(WalkValidators.validateDistanceKm(' 200 '), isNull);
      expect(WalkValidators.validateDistanceKm(null), isNotNull);
      expect(WalkValidators.validateDistanceKm(''), isNotNull);
      expect(WalkValidators.validateDistanceKm('   '), isNotNull);
      expect(WalkValidators.validateDistanceKm('-0.1'), isNotNull);
      expect(WalkValidators.validateDistanceKm('200.1'), isNotNull);
      expect(WalkValidators.validateDistanceKm('NaN'), isNotNull);
      expect(WalkValidators.validateDistanceKm('Infinity'), isNotNull);
      expect(WalkValidators.validateDistanceKm('abc'), isNotNull);
    });

    test('validateDurationMinutes accepts 1..1440 inclusive whole numbers', () {
      expect(WalkValidators.validateDurationMinutes('1'), isNull);
      expect(WalkValidators.validateDurationMinutes('45'), isNull);
      expect(WalkValidators.validateDurationMinutes('1440'), isNull);
      expect(WalkValidators.validateDurationMinutes(null), isNotNull);
      expect(WalkValidators.validateDurationMinutes(''), isNotNull);
      expect(WalkValidators.validateDurationMinutes('0'), isNotNull);
      expect(WalkValidators.validateDurationMinutes('-10'), isNotNull);
      expect(WalkValidators.validateDurationMinutes('1441'), isNotNull);
      expect(WalkValidators.validateDurationMinutes('30.5'), isNotNull);
      expect(WalkValidators.validateDurationMinutes('xyz'), isNotNull);
    });

    test('validateWeeklyGoalKm requires > 0 up to 500 km', () {
      expect(WalkValidators.validateWeeklyGoalKm('0.1'), isNull);
      expect(WalkValidators.validateWeeklyGoalKm('25'), isNull);
      expect(WalkValidators.validateWeeklyGoalKm('500'), isNull);
      expect(WalkValidators.validateWeeklyGoalKm(null), isNotNull);
      expect(WalkValidators.validateWeeklyGoalKm(''), isNotNull);
      expect(WalkValidators.validateWeeklyGoalKm('0'), isNotNull);
      expect(WalkValidators.validateWeeklyGoalKm('-5'), isNotNull);
      expect(WalkValidators.validateWeeklyGoalKm('500.1'), isNotNull);
      expect(WalkValidators.validateWeeklyGoalKm('Infinity'), isNotNull);
      expect(WalkValidators.validateWeeklyGoalKm('bad'), isNotNull);
    });

    test('validateDailyWalks enforces 1..10 inclusive', () {
      expect(WalkValidators.validateDailyWalks(1), isNull);
      expect(WalkValidators.validateDailyWalks(3), isNull);
      expect(WalkValidators.validateDailyWalks(10), isNull);
      expect(WalkValidators.validateDailyWalks(null), isNotNull);
      expect(WalkValidators.validateDailyWalks(0), isNotNull);
      expect(WalkValidators.validateDailyWalks(-1), isNotNull);
      expect(WalkValidators.validateDailyWalks(11), isNotNull);
    });

    test('validateRouteNotes is optional and enforces max 200 characters', () {
      expect(WalkValidators.validateRouteNotes(null), isNull);
      expect(WalkValidators.validateRouteNotes(''), isNull);
      expect(WalkValidators.validateRouteNotes('   '), isNull);
      expect(WalkValidators.validateRouteNotes('Shady park loop'), isNull);
      expect(WalkValidators.validateRouteNotes('a' * 200), isNull);
      expect(WalkValidators.validateRouteNotes('a' * 201), isNotNull);
    });
  });

  group('Fixed-date parsing and intensity round-trip', () {
    test('tryParseIso parses fixed ISO timestamp and rejects invalid strings', () {
      final parsed = PawDateUtils.tryParseIso('2026-12-26T17:39:10Z');
      expect(parsed, DateTime.utc(2026, 12, 26, 17, 39, 10));
      expect(PawDateUtils.tryParseIso(''), isNull);
      expect(PawDateUtils.tryParseIso('not-a-date'), isNull);
      expect(PawDateUtils.tryParseIso(null), isNull);
    });

    test('parses fixed timestamp with WalkIntensity into a WalkLogRecord', () {
      final started = PawDateUtils.tryParseIso('2026-12-26T08:15:00')!;
      final intensity = WalkIntensity.tryParseStrict('brisk')!;
      final walk = WalkLogRecord(
        id: 10,
        petId: 2,
        startedAt: started,
        durationMinutes: 40,
        distanceKm: 4.0,
        intensity: intensity,
      );
      expect(walk.intensity, WalkIntensity.brisk);
      expect(walk.startedAt, DateTime(2026, 12, 26, 8, 15));
      expect(walk.endedAt, DateTime(2026, 12, 26, 8, 55));
      expect(walk.paceMinPerKm, closeTo(10.0, 1e-9));
      expect(walk.speedKmh, closeTo(6.0, 1e-9));
    });
  });
}
