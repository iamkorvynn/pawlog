import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/walk_calculator.dart';
import 'package:pawlog/domain/models/walk.dart';

void main() {
  group('WalkIntensity', () {
    test('exposes expected storage keys, labels, and kcal factors', () {
      expect(WalkIntensity.gentle.storageKey, 'gentle');
      expect(WalkIntensity.moderate.storageKey, 'moderate');
      expect(WalkIntensity.brisk.storageKey, 'brisk');
      expect(WalkIntensity.play.storageKey, 'play');

      expect(WalkIntensity.gentle.label, 'Gentle');
      expect(WalkIntensity.moderate.label, 'Moderate');
      expect(WalkIntensity.brisk.label, 'Brisk');
      expect(WalkIntensity.play.label, 'Play');

      expect(WalkIntensity.gentle.kcalPerKgPerKm, 0.8);
      expect(WalkIntensity.moderate.kcalPerKgPerKm, 1.0);
      expect(WalkIntensity.brisk.kcalPerKgPerKm, 1.2);
      expect(WalkIntensity.play.kcalPerKgPerKm, 1.1);
    });

    test('fromStorageKey parses known values and falls back to moderate', () {
      expect(WalkIntensity.fromStorageKey('gentle'), WalkIntensity.gentle);
      expect(WalkIntensity.fromStorageKey('moderate'), WalkIntensity.moderate);
      expect(WalkIntensity.fromStorageKey('brisk'), WalkIntensity.brisk);
      expect(WalkIntensity.fromStorageKey('play'), WalkIntensity.play);
      expect(WalkIntensity.fromStorageKey(null), WalkIntensity.moderate);
      expect(WalkIntensity.fromStorageKey('BRISK'), WalkIntensity.moderate);
      expect(WalkIntensity.fromStorageKey('unknown'), WalkIntensity.moderate);
    });

    test('tryParseStrict accepts exact storage keys only', () {
      for (final intensity in WalkIntensity.values) {
        expect(WalkIntensity.tryParseStrict(intensity.storageKey), intensity);
      }
      expect(WalkIntensity.tryParseStrict('Gentle'), isNull);
      expect(WalkIntensity.tryParseStrict(' brisk '), isNull);
      expect(WalkIntensity.tryParseStrict(null), isNull);
      expect(WalkIntensity.tryParseStrict(123), isNull);
    });
  });

  group('Walk models', () {
    test('WalkLogRecord computes paceMinPerKm, speedKmh, and endedAt', () {
      final walk = WalkLogRecord(
        id: 1,
        petId: 7,
        startedAt: DateTime(2026, 12, 20, 7, 30),
        durationMinutes: 45,
        distanceKm: 3.0,
        intensity: WalkIntensity.moderate,
        routeNotes: 'River loop',
        notes: 'Good focus',
      );
      expect(walk.paceMinPerKm, closeTo(15.0, 1e-9));
      expect(walk.speedKmh, closeTo(4.0, 1e-9));
      expect(walk.endedAt, DateTime(2026, 12, 20, 8, 15));
    });

    test('WalkLogRecord.paceMinPerKm is null for zero or negative distance', () {
      final zeroDist = WalkLogRecord(
        id: 1,
        petId: 1,
        startedAt: DateTime(2026, 12, 20, 10, 0),
        durationMinutes: 30,
        distanceKm: 0.0,
        intensity: WalkIntensity.play,
      );
      final negDist = WalkLogRecord(
        id: 2,
        petId: 1,
        startedAt: DateTime(2026, 12, 20, 10, 0),
        durationMinutes: 30,
        distanceKm: -1.5,
      );
      expect(zeroDist.paceMinPerKm, isNull);
      expect(zeroDist.speedKmh, 0.0);
      expect(negDist.paceMinPerKm, isNull);
      expect(negDist.speedKmh, isNull);
    });

    test('WalkLogRecord returns null pace and speed for zero duration or NaN', () {
      final zeroDur = WalkLogRecord(
        id: 1,
        petId: 1,
        startedAt: DateTime(2026, 12, 20, 23, 50),
        durationMinutes: 0,
        distanceKm: 2.0,
      );
      final nanDist = WalkLogRecord(
        id: 2,
        petId: 1,
        startedAt: DateTime(2026, 12, 20, 23, 50),
        durationMinutes: 20,
        distanceKm: double.nan,
      );
      expect(zeroDur.paceMinPerKm, isNull);
      expect(zeroDur.speedKmh, isNull);
      expect(zeroDur.endedAt, DateTime(2026, 12, 20, 23, 50));
      expect(nanDist.paceMinPerKm, isNull);
      expect(nanDist.speedKmh, isNull);
    });

    test('WalkLogRecord.endedAt rolls cleanly across midnight', () {
      final walk = WalkLogRecord(
        id: 1,
        petId: 1,
        startedAt: DateTime(2026, 12, 20, 23, 45),
        durationMinutes: 30,
        distanceKm: 2.0,
      );
      expect(walk.endedAt, DateTime(2026, 12, 21, 0, 15));
    });

    test('WalkGoalRecord defaults isActive to true', () {
      final created = DateTime(2026, 12, 1, 9, 0);
      final goal = WalkGoalRecord(
        id: 3,
        petId: 1,
        weeklyDistanceKm: 25.0,
        weeklyMinutes: 300,
        dailyWalks: 2,
        createdAt: created,
        updatedAt: created,
      );
      expect(goal.isActive, isTrue);
      expect(goal.weeklyDistanceKm, 25.0);
      expect(goal.weeklyMinutes, 300);
      expect(goal.dailyWalks, 2);
    });
  });

  group('WalkCalculator.estimatedKcal', () {
    test('scales calories by each intensity multiplier', () {
      const expected = <WalkIntensity, double>{
        WalkIntensity.gentle: 48.0,
        WalkIntensity.moderate: 60.0,
        WalkIntensity.brisk: 72.0,
        WalkIntensity.play: 66.0,
      };
      for (final entry in expected.entries) {
        final kcal = WalkCalculator.estimatedKcal(
          weightKg: 20.0,
          distanceKm: 3.0,
          intensity: entry.key,
        );
        expect(kcal, closeTo(entry.value, 1e-9), reason: entry.key.name);
      }
    });

    test('returns 0.0 for zero distance', () {
      expect(
        WalkCalculator.estimatedKcal(
          weightKg: 15.0,
          distanceKm: 0.0,
          intensity: WalkIntensity.moderate,
        ),
        0.0,
      );
    });

    test('increases monotonically with body weight', () {
      final small = WalkCalculator.estimatedKcal(
        weightKg: 5.0,
        distanceKm: 2.0,
        intensity: WalkIntensity.brisk,
      );
      final large = WalkCalculator.estimatedKcal(
        weightKg: 30.0,
        distanceKm: 2.0,
        intensity: WalkIntensity.brisk,
      );
      expect(large, greaterThan(small));
    });

    test('throws ArgumentError on invalid weight or distance', () {
      expect(
        () => WalkCalculator.estimatedKcal(
          weightKg: 0,
          distanceKm: 2.0,
          intensity: WalkIntensity.moderate,
        ),
        throwsArgumentError,
      );
      expect(
        () => WalkCalculator.estimatedKcal(
          weightKg: -5.0,
          distanceKm: 2.0,
          intensity: WalkIntensity.moderate,
        ),
        throwsArgumentError,
      );
      expect(
        () => WalkCalculator.estimatedKcal(
          weightKg: 10.0,
          distanceKm: -1.0,
          intensity: WalkIntensity.moderate,
        ),
        throwsArgumentError,
      );
      expect(
        () => WalkCalculator.estimatedKcal(
          weightKg: double.nan,
          distanceKm: 2.0,
          intensity: WalkIntensity.moderate,
        ),
        throwsArgumentError,
      );
      expect(
        () => WalkCalculator.estimatedKcal(
          weightKg: 10.0,
          distanceKm: double.infinity,
          intensity: WalkIntensity.moderate,
        ),
        throwsArgumentError,
      );
    });
  });

  group('WalkCalculator pace and distance helpers', () {
    test('distanceFromPace computes distance from duration and pace', () {
      expect(
        WalkCalculator.distanceFromPace(durationMinutes: 45, paceMinPerKm: 15.0),
        closeTo(3.0, 1e-9),
      );
      expect(
        WalkCalculator.distanceFromPace(durationMinutes: 30, paceMinPerKm: 12.0),
        closeTo(2.5, 1e-9),
      );
    });

    test('distanceFromPace returns 0.0 for zero duration', () {
      expect(
        WalkCalculator.distanceFromPace(durationMinutes: 0, paceMinPerKm: 10.0),
        0.0,
      );
    });

    test('distanceFromPace throws on negative duration or invalid pace', () {
      expect(
        () => WalkCalculator.distanceFromPace(
          durationMinutes: -10,
          paceMinPerKm: 12.0,
        ),
        throwsArgumentError,
      );
      expect(
        () => WalkCalculator.distanceFromPace(
          durationMinutes: 30,
          paceMinPerKm: 0.0,
        ),
        throwsArgumentError,
      );
      expect(
        () => WalkCalculator.distanceFromPace(
          durationMinutes: 30,
          paceMinPerKm: double.nan,
        ),
        throwsArgumentError,
      );
    });

    test('durationForDistance computes minutes from distance and pace', () {
      expect(
        WalkCalculator.durationForDistance(distanceKm: 5.0, paceMinPerKm: 12.5),
        closeTo(62.5, 1e-9),
      );
      expect(
        WalkCalculator.durationForDistance(distanceKm: 0.0, paceMinPerKm: 10.0),
        0.0,
      );
    });

    test('durationForDistance throws on negative distance or invalid pace', () {
      expect(
        () => WalkCalculator.durationForDistance(
          distanceKm: -0.5,
          paceMinPerKm: 12.0,
        ),
        throwsArgumentError,
      );
      expect(
        () => WalkCalculator.durationForDistance(
          distanceKm: 3.0,
          paceMinPerKm: -5.0,
        ),
        throwsArgumentError,
      );
      expect(
        () => WalkCalculator.durationForDistance(
          distanceKm: 3.0,
          paceMinPerKm: double.infinity,
        ),
        throwsArgumentError,
      );
    });

    test('distanceFromPace and durationForDistance are inverses', () {
      const distance = 4.2;
      const pace = 12.5;
      final duration = WalkCalculator.durationForDistance(
        distanceKm: distance,
        paceMinPerKm: pace,
      );
      expect(duration, closeTo(52.5, 1e-9));
      final recovered = WalkCalculator.distanceFromPace(
        durationMinutes: duration.round(),
        paceMinPerKm: pace,
      );
      expect(recovered, closeTo(4.24, 1e-9));
    });
  });

  group('WalkCalculator unit conversions and formatting', () {
    test('kmToMiles and milesToKm use exact 1.609344 factor', () {
      expect(WalkCalculator.kmPerMile, 1.609344);
      expect(WalkCalculator.milesToKm(1.0), 1.609344);
      expect(WalkCalculator.milesToKm(5.0), closeTo(8.04672, 1e-9));
      expect(WalkCalculator.kmToMiles(1.609344), closeTo(1.0, 1e-12));
      expect(WalkCalculator.kmToMiles(0.0), 0.0);
    });

    test('kmToMiles and milesToKm round-trip accurately', () {
      const km = 10.0;
      final backToKm = WalkCalculator.milesToKm(WalkCalculator.kmToMiles(km));
      expect(backToKm, closeTo(km, 1e-12));
    });

    test('kmToMiles and milesToKm throw on non-finite values', () {
      expect(() => WalkCalculator.kmToMiles(double.nan), throwsArgumentError);
      expect(
        () => WalkCalculator.milesToKm(double.infinity),
        throwsArgumentError,
      );
    });

    test('formatDistance trims trailing zero and formats km cleanly', () {
      expect(WalkCalculator.formatDistance(0.0), '0 km');
      expect(WalkCalculator.formatDistance(5.0), '5 km');
      expect(WalkCalculator.formatDistance(3.24), '3.2 km');
      expect(WalkCalculator.formatDistance(3.26), '3.3 km');
      expect(WalkCalculator.formatDistance(-0.01), '0 km');
    });

    test('formatDistance converts to miles when useMiles is true', () {
      expect(
        WalkCalculator.formatDistance(1.609344, useMiles: true),
        '1 mi',
      );
      expect(
        WalkCalculator.formatDistance(5.0, useMiles: true),
        '3.1 mi',
      );
      expect(
        WalkCalculator.formatDistance(0.0, useMiles: true),
        '0 mi',
      );
    });

    test('formatDistance throws on non-finite input', () {
      expect(
        () => WalkCalculator.formatDistance(double.infinity),
        throwsArgumentError,
      );
    });

    test('formatDuration handles zero, minutes, exact hours, and padded mins', () {
      expect(WalkCalculator.formatDuration(-5), '0m');
      expect(WalkCalculator.formatDuration(0), '0m');
      expect(WalkCalculator.formatDuration(5), '5m');
      expect(WalkCalculator.formatDuration(45), '45m');
      expect(WalkCalculator.formatDuration(60), '1h 00m');
      expect(WalkCalculator.formatDuration(65), '1h 05m');
      expect(WalkCalculator.formatDuration(150), '2h 30m');
    });
  });

  group('WalkCalculator.recommendedDailyMinutes', () {
    test('returns dog recommendations for adult, puppy, and senior', () {
      expect(WalkCalculator.recommendedDailyMinutes(speciesLabel: 'Dog'), 60);
      expect(
        WalkCalculator.recommendedDailyMinutes(
          speciesLabel: 'dog',
          ageYears: 0.4,
        ),
        30,
      );
      expect(
        WalkCalculator.recommendedDailyMinutes(
          speciesLabel: 'Dog',
          ageYears: 9.0,
        ),
        40,
      );
    });

    test('returns cat recommendations for adult, kitten, and senior', () {
      expect(WalkCalculator.recommendedDailyMinutes(speciesLabel: 'Cat'), 20);
      expect(
        WalkCalculator.recommendedDailyMinutes(
          speciesLabel: 'Cat',
          ageYears: 0.5,
        ),
        15,
      );
      expect(
        WalkCalculator.recommendedDailyMinutes(
          speciesLabel: 'Cat',
          ageYears: 12.0,
        ),
        12,
      );
    });

    test('handles bird, small pet, fish, and other/unknown labels', () {
      expect(WalkCalculator.recommendedDailyMinutes(speciesLabel: 'Bird'), 30);
      expect(
        WalkCalculator.recommendedDailyMinutes(
          speciesLabel: 'Bird',
          ageYears: 0.5,
        ),
        20,
      );
      expect(
        WalkCalculator.recommendedDailyMinutes(speciesLabel: 'Small pet'),
        20,
      );
      expect(
        WalkCalculator.recommendedDailyMinutes(
          speciesLabel: 'small_pet',
          ageYears: 0.3,
        ),
        10,
      );
      expect(
        WalkCalculator.recommendedDailyMinutes(
          speciesLabel: 'small_pet',
          ageYears: 4.0,
        ),
        12,
      );
      expect(WalkCalculator.recommendedDailyMinutes(speciesLabel: 'Fish'), 0);
      expect(
        WalkCalculator.recommendedDailyMinutes(speciesLabel: '  Other  '),
        30,
      );
      expect(
        WalkCalculator.recommendedDailyMinutes(
          speciesLabel: 'Rabbit',
          ageYears: 10.0,
        ),
        20,
      );
    });

    test('ignores invalid ageYears and uses adult baseline', () {
      expect(
        WalkCalculator.recommendedDailyMinutes(
          speciesLabel: 'Dog',
          ageYears: -1.0,
        ),
        60,
      );
      expect(
        WalkCalculator.recommendedDailyMinutes(
          speciesLabel: 'Dog',
          ageYears: double.nan,
        ),
        60,
      );
    });
  });

  group('WalkCalculator.intensityWarnings', () {
    test('returns empty list for typical adult walk', () {
      final warnings = WalkCalculator.intensityWarnings(
        durationMinutes: 40,
        distanceKm: 3.0,
        ageYears: 4.0,
      );
      expect(warnings, isEmpty);
    });

    test('warns on long walk for puppy under 1 year', () {
      final warnings = WalkCalculator.intensityWarnings(
        durationMinutes: 60,
        distanceKm: 4.0,
        ageYears: 0.5,
      );
      expect(warnings, hasLength(1));
      expect(warnings.single.toLowerCase(), contains('young pet'));
      expect(warnings.single.toLowerCase(), contains('check with your vet'));
    });

    test('warns on extended walk for senior pet aged 8 or older', () {
      final warnings = WalkCalculator.intensityWarnings(
        durationMinutes: 75,
        distanceKm: 4.0,
        ageYears: 10.0,
      );
      expect(warnings, hasLength(1));
      expect(warnings.single.toLowerCase(), contains('senior pet'));
      expect(warnings.single.toLowerCase(), contains('check with your vet'));
    });

    test('warns on very long duration over 3 hours', () {
      final warnings = WalkCalculator.intensityWarnings(
        durationMinutes: 200,
        distanceKm: 10.0,
      );
      expect(warnings, hasLength(1));
      expect(warnings.single.toLowerCase(), contains('3 hours'));
    });

    test('warns on very long distance over 20 km', () {
      final warnings = WalkCalculator.intensityWarnings(
        durationMinutes: 150,
        distanceKm: 22.0,
      );
      expect(warnings, hasLength(1));
      expect(warnings.single.toLowerCase(), contains('20 km'));
    });

    test('warns on unusually fast average pace above 12 km/h', () {
      final warnings = WalkCalculator.intensityWarnings(
        durationMinutes: 20,
        distanceKm: 5.0,
      );
      expect(warnings, hasLength(1));
      expect(warnings.single.toLowerCase(), contains('fast average pace'));
    });

    test('warns on invalid non-positive duration and negative distance', () {
      final warnings = WalkCalculator.intensityWarnings(
        durationMinutes: 0,
        distanceKm: -2.0,
      );
      expect(warnings, hasLength(2));
    });
  });
}
