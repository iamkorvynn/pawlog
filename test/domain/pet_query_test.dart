import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/pet_query.dart';
import 'package:pawlog/domain/logic/schedule_calculator.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/species.dart';

void main() {
  final today = DateTime(2026, 12, 25);

  List<PetWithSummary> buildFixtures() {
    final pets = [
      PetRecord(
        id: 1,
        name: 'Charlie',
        species: PetSpecies.dog,
        breed: 'Beagle',
        microchip: 'CHIP-111',
        createdAt: DateTime(2026, 1, 10),
        updatedAt: DateTime(2026, 1, 10),
      ),
      PetRecord(
        id: 2,
        name: 'Apricot',
        species: PetSpecies.cat,
        breed: 'Tabby',
        notes: 'Indoor only',
        createdAt: DateTime(2026, 3, 5),
        updatedAt: DateTime(2026, 3, 5),
      ),
      PetRecord(
        id: 3,
        name: 'Pip',
        species: PetSpecies.bird,
        breed: 'Cockatiel',
        createdAt: DateTime(2026, 5, 1),
        updatedAt: DateTime(2026, 5, 1),
      ),
      PetRecord(
        id: 4,
        name: 'Old Timer',
        species: PetSpecies.dog,
        isArchived: true,
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      ),
    ];

    final schedules = [
      CareScheduleRecord(
        id: 1,
        petId: 1,
        careType: CareType.walk,
        intervalDays: 1,
        startDate: today,
        nextDueAt: DateTime(2026, 12, 28),
      ),
      CareScheduleRecord(
        id: 2,
        petId: 2,
        careType: CareType.medication,
        intervalDays: 1,
        startDate: today,
        nextDueAt: DateTime(2026, 12, 24),
      ),
    ];

    return pets
        .map((p) => ScheduleCalculator.summarizePet(p, schedules, const [], now: today))
        .toList();
  }

  test('default filter hides archived and sorts by name A-Z', () {
    final res = PetQueryEngine.apply(buildFixtures(), const PetFilter());
    expect(res.map((r) => r.pet.name).toList(), ['Apricot', 'Charlie', 'Pip']);
  });

  test('showArchived returns only archived pets', () {
    final res = PetQueryEngine.apply(
      buildFixtures(),
      const PetFilter(showArchived: true),
    );
    expect(res.map((r) => r.pet.name).toList(), ['Old Timer']);
  });

  test('species filter narrows results', () {
    final res = PetQueryEngine.apply(
      buildFixtures(),
      const PetFilter(species: PetSpecies.bird),
    );
    expect(res.map((r) => r.pet.name).toList(), ['Pip']);
  });

  test('query matches name, breed, microchip, notes, and species label', () {
    final fixtures = buildFixtures();
    expect(
      PetQueryEngine.apply(fixtures, const PetFilter(query: 'beagle'))
          .single
          .pet
          .name,
      'Charlie',
    );
    expect(
      PetQueryEngine.apply(fixtures, const PetFilter(query: 'chip-111'))
          .single
          .pet
          .name,
      'Charlie',
    );
    expect(
      PetQueryEngine.apply(fixtures, const PetFilter(query: 'indoor'))
          .single
          .pet
          .name,
      'Apricot',
    );
    expect(
      PetQueryEngine.apply(fixtures, const PetFilter(query: 'bird'))
          .single
          .pet
          .name,
      'Pip',
    );
  });

  test('sort by nextDue puts soonest due first and unscheduled last', () {
    final res = PetQueryEngine.apply(
      buildFixtures(),
      const PetFilter(sort: PetSortOption.nextDue),
    );
    expect(res.map((r) => r.pet.name).toList(), ['Apricot', 'Charlie', 'Pip']);
  });

  test('sort by recentlyAdded puts newest createdAt first', () {
    final res = PetQueryEngine.apply(
      buildFixtures(),
      const PetFilter(sort: PetSortOption.recentlyAdded),
    );
    expect(res.map((r) => r.pet.name).toList(), ['Pip', 'Apricot', 'Charlie']);
  });

  test('countBySpecies counts active pets and optionally includes archived', () {
    final pets = buildFixtures().map((s) => s.pet).toList();
    final activeCounts = PetQueryEngine.countBySpecies(pets);
    expect(activeCounts[PetSpecies.dog], 1);
    expect(activeCounts[PetSpecies.cat], 1);
    expect(activeCounts[PetSpecies.bird], 1);

    final allCounts = PetQueryEngine.countBySpecies(pets, includeArchived: true);
    expect(allCounts[PetSpecies.dog], 2);
  });
}
