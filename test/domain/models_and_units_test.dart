import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/models/app_preferences.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/due_status.dart';
import 'package:pawlog/domain/models/pet_sex.dart';
import 'package:pawlog/domain/models/species.dart';

void main() {
  group('PetSpecies', () {
    test('storage keys round-trip cleanly for all species', () {
      for (final s in PetSpecies.values) {
        expect(PetSpecies.fromStorageKey(s.storageKey), s);
        expect(PetSpecies.tryParseStrict(s.storageKey), s);
        expect(s.label, isNotEmpty);
      }
    });

    test('fromStorageKey accepts smallPet alias and defaults unknown to other', () {
      expect(PetSpecies.fromStorageKey('smallPet'), PetSpecies.smallPet);
      expect(PetSpecies.fromStorageKey('small_pet'), PetSpecies.smallPet);
      expect(PetSpecies.fromStorageKey('dragon'), PetSpecies.other);
      expect(PetSpecies.fromStorageKey(null), PetSpecies.other);
    });

    test('tryParseStrict rejects unknown and non-string values', () {
      expect(PetSpecies.tryParseStrict('dragon'), isNull);
      expect(PetSpecies.tryParseStrict('smallPet'), isNull);
      expect(PetSpecies.tryParseStrict(123), isNull);
      expect(PetSpecies.tryParseStrict(null), isNull);
    });
  });

  group('PetSex', () {
    test('storage keys round-trip cleanly', () {
      for (final sex in PetSex.values) {
        expect(PetSex.fromStorageKey(sex.storageKey), sex);
        expect(PetSex.tryParseStrict(sex.storageKey), sex);
        expect(sex.label, isNotEmpty);
      }
    });

    test('fromStorageKey defaults unknown to unknown; strict rejects it', () {
      expect(PetSex.fromStorageKey('invalid'), PetSex.unknown);
      expect(PetSex.fromStorageKey(null), PetSex.unknown);
      expect(PetSex.tryParseStrict('invalid'), isNull);
      expect(PetSex.tryParseStrict(true), isNull);
    });
  });

  group('CareType', () {
    test('all 7 care types round-trip and expose labels and defaults', () {
      expect(CareType.values.length, 7);
      for (final type in CareType.values) {
        expect(CareType.fromStorageKey(type.storageKey), type);
        expect(CareType.tryParseStrict(type.storageKey), type);
        expect(type.label, isNotEmpty);
        expect(type.shortLabel, isNotEmpty);
        expect(type.completedVerb, isNotEmpty);
        expect(type.defaultIntervalDays, greaterThanOrEqualTo(1));
      }
    });

    test('fromStorageKey supports fleaTick camel alias and strict rejects it', () {
      expect(CareType.fromStorageKey('fleaTick'), CareType.fleaTick);
      expect(CareType.fromStorageKey('flea_tick'), CareType.fleaTick);
      expect(CareType.tryParseStrict('fleaTick'), isNull);
      expect(CareType.tryParseStrict('bath'), isNull);
    });
  });

  group('DueStatus', () {
    test('sortRank orders overdue < dueToday < upcoming < none', () {
      expect(DueStatus.overdue.sortRank, lessThan(DueStatus.dueToday.sortRank));
      expect(DueStatus.dueToday.sortRank, lessThan(DueStatus.upcoming.sortRank));
      expect(DueStatus.upcoming.sortRank, lessThan(DueStatus.none.sortRank));
    });

    test('isActionable is true only for overdue and dueToday', () {
      expect(DueStatus.overdue.isActionable, isTrue);
      expect(DueStatus.dueToday.isActionable, isTrue);
      expect(DueStatus.upcoming.isActionable, isFalse);
      expect(DueStatus.none.isActionable, isFalse);
    });
  });

  group('AppThemeChoice', () {
    test('storage keys round-trip and strict parser rejects invalid', () {
      for (final m in AppThemeChoice.values) {
        expect(AppThemeChoice.fromStorageKey(m.storageKey), m);
        expect(AppThemeChoice.tryParseStrict(m.storageKey), m);
      }
      expect(AppThemeChoice.fromStorageKey('sepia'), AppThemeChoice.system);
      expect(AppThemeChoice.tryParseStrict('sepia'), isNull);
    });
  });

  group('WeightUnit conversions and formatting', () {
    test('kg <-> lb conversions are accurate and reversible', () {
      expect(WeightUnit.kgToLb(1.0), closeTo(2.20462262, 1e-6));
      expect(WeightUnit.lbToKg(1.0), closeTo(0.45359237, 1e-8));
      for (final kg in [0.05, 0.5, 2.3, 4.8, 12.5, 28.4, 65.0]) {
        final lb = WeightUnit.kgToLb(kg);
        expect(WeightUnit.lbToKg(lb), closeTo(kg, 1e-9));
        expect(WeightUnit.lb.toKg(WeightUnit.lb.fromKg(kg)), closeTo(kg, 1e-9));
        expect(WeightUnit.kg.toKg(WeightUnit.kg.fromKg(kg)), closeTo(kg, 1e-9));
      }
    });

    test('format trims trailing zeros and respects includeUnit', () {
      expect(WeightUnit.kg.format(10.0), '10 kg');
      expect(WeightUnit.kg.format(10.5), '10.5 kg');
      expect(WeightUnit.kg.format(10.25, decimals: 2), '10.25 kg');
      expect(WeightUnit.kg.format(10.5, includeUnit: false), '10.5');
      expect(WeightUnit.lb.format(10.0), '22 lb');
      expect(WeightUnit.lb.format(4.5359237), '10 lb');
    });

    test('formatDelta prints signed deltas and zero cleanly', () {
      expect(WeightUnit.kg.formatDelta(0.0), '0 kg');
      expect(WeightUnit.kg.formatDelta(0.001), '0 kg');
      expect(WeightUnit.kg.formatDelta(1.25), '+1.25 kg');
      expect(WeightUnit.kg.formatDelta(-0.5), '-0.5 kg');
      expect(WeightUnit.lb.formatDelta(0.45359237), '+1 lb');
      expect(WeightUnit.lb.formatDelta(-0.90718474), '-2 lb');
    });

    test('strict parser accepts only kg and lb', () {
      expect(WeightUnit.tryParseStrict('kg'), WeightUnit.kg);
      expect(WeightUnit.tryParseStrict('lb'), WeightUnit.lb);
      expect(WeightUnit.tryParseStrict('oz'), isNull);
      expect(WeightUnit.tryParseStrict(null), isNull);
    });
  });
}
