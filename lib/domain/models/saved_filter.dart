import 'species.dart';

/// Immutable saved pet-list filter preset.
class SavedFilterRecord {
  const SavedFilterRecord({
    required this.id,
    required this.name,
    this.query = '',
    this.species,
    this.sortKey = 'name',
    this.onlyOverdue = false,
    this.includeArchived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final String query;
  final PetSpecies? species;
  final String sortKey;
  final bool onlyOverdue;
  final bool includeArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Whether this preset narrows results beyond the default pet list view.
  bool get hasCriteria =>
      query.trim().isNotEmpty ||
      species != null ||
      onlyOverdue ||
      includeArchived;
}

/// Immutable pet photo timeline entry.
class PhotoEntryRecord {
  const PhotoEntryRecord({
    required this.id,
    required this.petId,
    required this.photoPath,
    required this.takenAt,
    this.caption,
    this.milestone,
  });

  final int id;
  final int petId;
  final String photoPath;
  final DateTime takenAt;
  final String? caption;
  final String? milestone;

  bool get hasMilestone => milestone != null && milestone!.trim().isNotEmpty;
}
