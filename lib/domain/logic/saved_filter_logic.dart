import '../models/saved_filter.dart';
import 'pet_query.dart';

/// Pure conversion, formatting, and validation helpers for saved pet filters.
abstract final class SavedFilterLogic {
  static const int maxNameLength = 40;

  /// Parses a persisted [sortKey] into a [PetSortOption], defaulting to
  /// [PetSortOption.name] for unrecognized keys.
  static PetSortOption parseSortKey(String? sortKey) {
    switch (sortKey?.trim()) {
      case 'nextDue':
      case 'next_due':
        return PetSortOption.nextDue;
      case 'recentlyAdded':
      case 'recently_added':
        return PetSortOption.recentlyAdded;
      case 'name':
      default:
        return PetSortOption.name;
    }
  }

  /// Converts a [SavedFilterRecord] into a [PetFilter] for [PetQueryEngine].
  static PetFilter toPetFilter(SavedFilterRecord record) {
    return PetFilter(
      query: record.query,
      species: record.species,
      showArchived: record.includeArchived,
      sort: parseSortKey(record.sortKey),
    );
  }

  /// Builds a concise human-readable summary of [filter].
  static String describe(SavedFilterRecord filter) {
    final parts = <String>[];

    final trimmedQuery = filter.query.trim();
    if (trimmedQuery.isNotEmpty) {
      parts.add('"$trimmedQuery"');
    }
    if (filter.species != null) {
      parts.add(filter.species!.label);
    }
    if (filter.onlyOverdue) {
      parts.add('Overdue only');
    }
    if (filter.includeArchived) {
      parts.add('Include archived');
    }

    final sort = parseSortKey(filter.sortKey);
    if (parts.isEmpty) {
      if (sort == PetSortOption.name) {
        return 'All pets';
      }
      return 'All pets · ${sort.label}';
    }

    if (sort != PetSortOption.name) {
      parts.add(sort.label);
    }
    return parts.join(' · ');
  }

  /// Validates a saved filter name (`1..40` trimmed characters).
  static String? validateName(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a filter name.';
    }
    if (trimmed.length > maxNameLength) {
      return 'Filter name must be $maxNameLength characters or fewer.';
    }
    return null;
  }

  /// Returns `true` when [name] collides (case-insensitive, trimmed) with any
  /// entry in [existing], optionally skipping the entry matching [excludeId].
  static bool isNameTaken(
    String name,
    List<SavedFilterRecord> existing, {
    int? excludeId,
  }) {
    final needle = name.trim().toLowerCase();
    if (needle.isEmpty) return false;

    for (final filter in existing) {
      if (excludeId != null && filter.id == excludeId) continue;
      if (filter.name.trim().toLowerCase() == needle) {
        return true;
      }
    }
    return false;
  }
}
