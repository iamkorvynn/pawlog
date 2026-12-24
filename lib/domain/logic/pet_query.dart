import '../models/pet_records.dart';
import '../models/species.dart';

/// Sort options for the Pets list screen.
enum PetSortOption {
  name,
  nextDue,
  recentlyAdded;

  String get label {
    switch (this) {
      case PetSortOption.name:
        return 'Name (A–Z)';
      case PetSortOption.nextDue:
        return 'Next care due';
      case PetSortOption.recentlyAdded:
        return 'Recently added';
    }
  }
}

/// Filter parameters for searching, filtering, and sorting pets.
class PetFilter {
  const PetFilter({
    this.query = '',
    this.species,
    this.showArchived = false,
    this.sort = PetSortOption.name,
  });

  final String query;
  final PetSpecies? species;
  final bool showArchived;
  final PetSortOption sort;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty || species != null || showArchived;

  PetFilter copyWith({
    String? query,
    PetSpecies? species,
    bool clearSpecies = false,
    bool? showArchived,
    PetSortOption? sort,
  }) {
    return PetFilter(
      query: query ?? this.query,
      species: clearSpecies ? null : (species ?? this.species),
      showArchived: showArchived ?? this.showArchived,
      sort: sort ?? this.sort,
    );
  }
}

/// Pure query engine for filtering and sorting pet summaries.
abstract final class PetQueryEngine {
  static List<PetWithSummary> apply(
    List<PetWithSummary> summaries,
    PetFilter filter,
  ) {
    final normalizedQuery = filter.query.trim().toLowerCase();

    final filtered = summaries.where((summary) {
      final pet = summary.pet;
      if (pet.isArchived != filter.showArchived) return false;
      if (filter.species != null && pet.species != filter.species) return false;
      if (normalizedQuery.isNotEmpty) {
        final haystack = [
          pet.name,
          pet.species.label,
          pet.breed ?? '',
          pet.microchip ?? '',
          pet.notes ?? '',
        ].join(' ').toLowerCase();
        if (!haystack.contains(normalizedQuery)) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      switch (filter.sort) {
        case PetSortOption.name:
          return a.pet.name.toLowerCase().compareTo(b.pet.name.toLowerCase());
        case PetSortOption.nextDue:
          final aTask = a.nextDueTask;
          final bTask = b.nextDueTask;
          if (aTask == null && bTask == null) {
            return a.pet.name.toLowerCase().compareTo(b.pet.name.toLowerCase());
          }
          if (aTask == null) return 1;
          if (bTask == null) return -1;
          final dateCmp =
              aTask.effectiveDueDate.compareTo(bTask.effectiveDueDate);
          if (dateCmp != 0) return dateCmp;
          return a.pet.name.toLowerCase().compareTo(b.pet.name.toLowerCase());
        case PetSortOption.recentlyAdded:
          final createdCmp = b.pet.createdAt.compareTo(a.pet.createdAt);
          if (createdCmp != 0) return createdCmp;
          return b.pet.id.compareTo(a.pet.id);
      }
    });

    return filtered;
  }

  /// Counts non-archived pets per species.
  static Map<PetSpecies, int> countBySpecies(
    List<PetRecord> pets, {
    bool includeArchived = false,
  }) {
    final counts = <PetSpecies, int>{};
    for (final pet in pets) {
      if (!includeArchived && pet.isArchived) continue;
      counts[pet.species] = (counts[pet.species] ?? 0) + 1;
    }
    return counts;
  }
}
