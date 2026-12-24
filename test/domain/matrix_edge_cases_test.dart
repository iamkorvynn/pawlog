import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/date_utils.dart';
import 'package:pawlog/domain/logic/pet_query.dart';
import 'package:pawlog/domain/logic/schedule_calculator.dart';
import 'package:pawlog/domain/logic/stats_calculator.dart';
import 'package:pawlog/domain/logic/validators.dart';
import 'package:pawlog/domain/models/app_preferences.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/due_status.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/species.dart';

void main() {
  final baseDay = DateTime(2026, 12, 25);

  group('Due status offset matrix', () {
    for (final offset in [-30, -14, -7, -2, -1, 0, 1, 2, 7, 14, 30, 365]) {
      test('offset $offset days maps to expected DueStatus and label', () {
        final due = PawDateUtils.addDays(baseDay, offset);
        final status = ScheduleCalculator.statusForDate(due, now: baseDay);
        if (offset < 0) {
          expect(status, DueStatus.overdue);
          expect(PawDateUtils.formatRelativeDue(offset), contains('overdue'));
        } else if (offset == 0) {
          expect(status, DueStatus.dueToday);
          expect(PawDateUtils.formatRelativeDue(offset), 'Due today');
        } else {
          expect(status, DueStatus.upcoming);
        }
      });
    }
  });

  group('Care type scheduling matrix', () {
    for (final type in CareType.values) {
      test('${type.storageKey} completes and skips with positive interval', () {
        final nextComplete = ScheduleCalculator.nextDueAfterComplete(
          completedAt: baseDay,
          intervalDays: type.defaultIntervalDays,
        );
        expect(
          PawDateUtils.daysBetween(baseDay, nextComplete),
          type.defaultIntervalDays,
        );

        final nextSkip = ScheduleCalculator.nextDueAfterSkip(
          currentDueAt: PawDateUtils.addDays(baseDay, -2),
          intervalDays: type.defaultIntervalDays,
          now: baseDay,
        );
        expect(
          PawDateUtils.daysBetween(baseDay, nextSkip),
          type.defaultIntervalDays,
        );
      });
    }
  });

  group('Weight validation matrix (kg/lb)', () {
    for (final unit in WeightUnit.values) {
      for (final raw in ['0.1', '1', '4.5', '12.25', '80']) {
        test('${unit.symbol} accepts valid weight "$raw"', () {
          expect(PawValidators.requiredWeight(raw, unit), isNull);
          expect(PawValidators.optionalWeight(raw, unit), isNull);
        });
      }
      for (final raw in ['-1', '0', 'abc', 'Infinity', '']) {
        test('${unit.symbol} rejects invalid required weight "$raw"', () {
          expect(PawValidators.requiredWeight(raw, unit), isNotNull);
        });
      }
    }
  });

  group('Species query isolation matrix', () {
    final allSpeciesPets = [
      for (var i = 0; i < PetSpecies.values.length; i++)
        ScheduleCalculator.summarizePet(
          PetRecord(
            id: i + 1,
            name: 'Pet ${PetSpecies.values[i].label}',
            species: PetSpecies.values[i],
            createdAt: PawDateUtils.addDays(baseDay, -i),
            updatedAt: baseDay,
          ),
          const [],
          const [],
          now: baseDay,
        ),
    ];

    for (final species in PetSpecies.values) {
      test('filtering by ${species.storageKey} returns exactly that pet', () {
        final results = PetQueryEngine.apply(
          allSpeciesPets,
          PetFilter(species: species),
        );
        expect(results.length, 1);
        expect(results.single.pet.species, species);
      });
    }
  });

  group('Streak length matrix', () {
    for (final days in [0, 1, 2, 5, 10, 30]) {
      test('contiguous $days-day history produces streak $days', () {
        final logs = List.generate(
          days,
          (i) => CareLogRecord(
            id: i + 1,
            petId: 1,
            careType: CareType.feeding,
            performedAt: PawDateUtils.addDays(baseDay, -i),
          ),
        );
        expect(ScheduleCalculator.computeStreak(logs, now: baseDay), days);
        expect(StatsCalculator.computeLongestStreak(logs), days);
      });
    }
  });
}
