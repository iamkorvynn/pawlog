import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/pet_query.dart';
import 'package:pawlog/domain/logic/photo_timeline.dart';
import 'package:pawlog/domain/logic/saved_filter_logic.dart';
import 'package:pawlog/domain/models/saved_filter.dart';
import 'package:pawlog/domain/models/species.dart';

void main() {
  final fixedCreated = DateTime(2026, 1, 10, 9, 0);
  final fixedUpdated = DateTime(2026, 6, 15, 14, 30);

  SavedFilterRecord makeFilter({
    int id = 1,
    String name = 'Default',
    String query = '',
    PetSpecies? species,
    String sortKey = 'name',
    bool onlyOverdue = false,
    bool includeArchived = false,
  }) {
    return SavedFilterRecord(
      id: id,
      name: name,
      query: query,
      species: species,
      sortKey: sortKey,
      onlyOverdue: onlyOverdue,
      includeArchived: includeArchived,
      createdAt: fixedCreated,
      updatedAt: fixedUpdated,
    );
  }

  PhotoEntryRecord makePhoto({
    required int id,
    required DateTime takenAt,
    int petId = 1,
    String photoPath = '/photos/sample.jpg',
    String? caption,
    String? milestone,
  }) {
    return PhotoEntryRecord(
      id: id,
      petId: petId,
      photoPath: photoPath,
      takenAt: takenAt,
      caption: caption,
      milestone: milestone,
    );
  }

  group('SavedFilterRecord and PhotoEntryRecord', () {
    test('hasCriteria is false for default saved filter', () {
      expect(makeFilter().hasCriteria, isFalse);
    });

    test('hasCriteria is false for whitespace-only query', () {
      expect(makeFilter(query: '   ').hasCriteria, isFalse);
    });

    test('hasCriteria is true when query is non-empty', () {
      expect(makeFilter(query: 'beagle').hasCriteria, isTrue);
    });

    test('hasCriteria is true for species, onlyOverdue, or includeArchived', () {
      expect(makeFilter(species: PetSpecies.cat).hasCriteria, isTrue);
      expect(makeFilter(onlyOverdue: true).hasCriteria, isTrue);
      expect(makeFilter(includeArchived: true).hasCriteria, isTrue);
    });

    test('PhotoEntryRecord.hasMilestone checks trimmed non-empty milestone', () {
      expect(makePhoto(id: 1, takenAt: fixedCreated).hasMilestone, isFalse);
      expect(makePhoto(id: 2, takenAt: fixedCreated, milestone: '').hasMilestone, isFalse);
      expect(makePhoto(id: 3, takenAt: fixedCreated, milestone: '   ').hasMilestone, isFalse);
      expect(makePhoto(id: 4, takenAt: fixedCreated, milestone: 'First walk').hasMilestone, isTrue);
    });
  });

  group('PhotoTimeline.groupByMonth', () {
    test('returns empty map for empty photo list', () {
      expect(PhotoTimeline.groupByMonth(const []), isEmpty);
    });

    test('formats YYYY-MM keys with zero-padded single-digit months', () {
      final grouped = PhotoTimeline.groupByMonth([
        makePhoto(id: 1, takenAt: DateTime(2026, 3, 5, 10, 0)),
        makePhoto(id: 2, takenAt: DateTime(2026, 11, 20, 12, 0)),
      ]);
      expect(grouped.keys.toList(), ['2026-11', '2026-03']);
    });

    test('sorts month keys descending across year boundaries', () {
      final grouped = PhotoTimeline.groupByMonth([
        makePhoto(id: 1, takenAt: DateTime(2025, 12, 31, 23, 0)),
        makePhoto(id: 2, takenAt: DateTime(2027, 1, 2, 8, 0)),
        makePhoto(id: 3, takenAt: DateTime(2026, 6, 15, 12, 0)),
      ]);
      expect(grouped.keys.toList(), ['2027-01', '2026-06', '2025-12']);
    });

    test('sorts photos inside each month newest-first then by descending id', () {
      final grouped = PhotoTimeline.groupByMonth([
        makePhoto(id: 1, takenAt: DateTime(2026, 12, 5, 9, 0)),
        makePhoto(id: 2, takenAt: DateTime(2026, 12, 20, 14, 0)),
        makePhoto(id: 5, takenAt: DateTime(2026, 12, 20, 14, 0)),
        makePhoto(id: 3, takenAt: DateTime(2026, 12, 12, 18, 0)),
      ]);
      expect(grouped['2026-12']!.map((p) => p.id).toList(), [5, 2, 3, 1]);
    });
  });

  group('PhotoTimeline.milestones', () {
    test('returns empty list when input is empty', () {
      expect(PhotoTimeline.milestones(const []), isEmpty);
    });

    test('excludes null, empty, and whitespace-only milestones', () {
      final photos = [
        makePhoto(id: 1, takenAt: DateTime(2026, 1, 1)),
        makePhoto(id: 2, takenAt: DateTime(2026, 1, 2), milestone: ''),
        makePhoto(id: 3, takenAt: DateTime(2026, 1, 3), milestone: '   '),
        makePhoto(id: 4, takenAt: DateTime(2026, 1, 4), milestone: 'Gotcha day'),
      ];
      final result = PhotoTimeline.milestones(photos);
      expect(result.map((p) => p.id).toList(), [4]);
    });

    test('orders milestones chronologically ascending then by ascending id', () {
      final photos = [
        makePhoto(id: 3, takenAt: DateTime(2026, 8, 10, 9, 0), milestone: 'First swim'),
        makePhoto(id: 2, takenAt: DateTime(2026, 2, 1, 9, 0), milestone: 'First walk'),
        makePhoto(id: 1, takenAt: DateTime(2026, 2, 1, 9, 0), milestone: 'Home'),
      ];
      final result = PhotoTimeline.milestones(photos);
      expect(result.map((p) => p.id).toList(), [1, 2, 3]);
    });
  });

  group('PhotoTimeline.ageAtPhoto', () {
    test('returns empty string when dateOfBirth is null', () {
      expect(
        PhotoTimeline.ageAtPhoto(
          dateOfBirth: null,
          takenAt: DateTime(2026, 12, 26),
        ),
        '',
      );
    });

    test('returns empty string when photo predates dateOfBirth', () {
      expect(
        PhotoTimeline.ageAtPhoto(
          dateOfBirth: DateTime(2026, 5, 10),
          takenAt: DateTime(2026, 5, 9),
        ),
        '',
      );
    });

    test('returns 0d on the exact date of birth', () {
      expect(
        PhotoTimeline.ageAtPhoto(
          dateOfBirth: DateTime(2026, 5, 10, 6, 0),
          takenAt: DateTime(2026, 5, 10, 22, 0),
        ),
        '0d',
      );
    });

    test('formats ages under one month in days', () {
      expect(
        PhotoTimeline.ageAtPhoto(
          dateOfBirth: DateTime(2026, 5, 1),
          takenAt: DateTime(2026, 5, 13),
        ),
        '12d',
      );
    });

    test('formats ages under one year in months', () {
      expect(
        PhotoTimeline.ageAtPhoto(
          dateOfBirth: DateTime(2026, 2, 10),
          takenAt: DateTime(2026, 7, 15),
        ),
        '5m',
      );
    });

    test('formats exact year anniversaries without trailing zero months', () {
      expect(
        PhotoTimeline.ageAtPhoto(
          dateOfBirth: DateTime(2024, 6, 15),
          takenAt: DateTime(2026, 6, 15),
        ),
        '2y',
      );
    });

    test('formats years and months concisely', () {
      expect(
        PhotoTimeline.ageAtPhoto(
          dateOfBirth: DateTime(2024, 3, 10),
          takenAt: DateTime(2026, 6, 20),
        ),
        '2y 3m',
      );
    });

    test('borrows leap-year February days accurately', () {
      expect(
        PhotoTimeline.ageAtPhoto(
          dateOfBirth: DateTime(2024, 2, 29),
          takenAt: DateTime(2024, 3, 1),
        ),
        '1d',
      );
      expect(
        PhotoTimeline.ageAtPhoto(
          dateOfBirth: DateTime(2026, 1, 31),
          takenAt: DateTime(2026, 3, 15),
        ),
        '1m',
      );
    });
  });

  group('PhotoTimeline.spanDays', () {
    test('returns 0 for empty or single photo list', () {
      expect(PhotoTimeline.spanDays(const []), 0);
      expect(
        PhotoTimeline.spanDays([makePhoto(id: 1, takenAt: DateTime(2026, 5, 1))]),
        0,
      );
    });

    test('returns 0 when all photos share the same calendar day', () {
      final photos = [
        makePhoto(id: 1, takenAt: DateTime(2026, 5, 1, 7, 0)),
        makePhoto(id: 2, takenAt: DateTime(2026, 5, 1, 21, 0)),
      ];
      expect(PhotoTimeline.spanDays(photos), 0);
    });

    test('computes span regardless of input order including leap day', () {
      final photos = [
        makePhoto(id: 1, takenAt: DateTime(2024, 3, 1, 12, 0)),
        makePhoto(id: 2, takenAt: DateTime(2024, 2, 28, 8, 0)),
        makePhoto(id: 3, takenAt: DateTime(2024, 2, 29, 15, 0)),
      ];
      expect(PhotoTimeline.spanDays(photos), 2);
    });
  });

  group('PhotoTimeline.searchCaptions', () {
    test('returns copy of all photos when query is blank', () {
      final photos = [
        makePhoto(id: 1, takenAt: fixedCreated, caption: 'Morning nap'),
        makePhoto(id: 2, takenAt: fixedUpdated),
      ];
      final result = PhotoTimeline.searchCaptions(photos, '   ');
      expect(result.length, 2);
      expect(identical(result, photos), isFalse);
    });

    test('matches captions case-insensitively with trimmed query', () {
      final photos = [
        makePhoto(id: 1, takenAt: fixedCreated, caption: 'Snowy Park Walk'),
        makePhoto(id: 2, takenAt: fixedUpdated, caption: 'Couch nap'),
      ];
      final result = PhotoTimeline.searchCaptions(photos, '  park  ');
      expect(result.map((p) => p.id).toList(), [1]);
    });

    test('ignores null captions and non-matching milestones', () {
      final photos = [
        makePhoto(id: 1, takenAt: fixedCreated, caption: null, milestone: 'Park day'),
        makePhoto(id: 2, takenAt: fixedUpdated, caption: 'Beach run'),
      ];
      expect(PhotoTimeline.searchCaptions(photos, 'park'), isEmpty);
    });
  });

  group('SavedFilterLogic', () {
    test('toPetFilter maps known camelCase and snake_case sort keys', () {
      final nextDue = SavedFilterLogic.toPetFilter(
        makeFilter(
          query: 'luna',
          species: PetSpecies.dog,
          sortKey: 'next_due',
          includeArchived: true,
        ),
      );
      expect(nextDue.query, 'luna');
      expect(nextDue.species, PetSpecies.dog);
      expect(nextDue.showArchived, isTrue);
      expect(nextDue.sort, PetSortOption.nextDue);

      expect(
        SavedFilterLogic.toPetFilter(makeFilter(sortKey: 'nextDue')).sort,
        PetSortOption.nextDue,
      );
      expect(
        SavedFilterLogic.toPetFilter(makeFilter(sortKey: 'recentlyAdded')).sort,
        PetSortOption.recentlyAdded,
      );
      expect(
        SavedFilterLogic.toPetFilter(makeFilter(sortKey: 'recently_added')).sort,
        PetSortOption.recentlyAdded,
      );
    });

    test('toPetFilter defaults unknown or empty sortKey to PetSortOption.name', () {
      expect(
        SavedFilterLogic.toPetFilter(makeFilter(sortKey: 'unknown_key')).sort,
        PetSortOption.name,
      );
      expect(
        SavedFilterLogic.toPetFilter(makeFilter(sortKey: '  ')).sort,
        PetSortOption.name,
      );
    });

    test('describe returns All pets for default filter', () {
      expect(SavedFilterLogic.describe(makeFilter()), 'All pets');
      expect(
        SavedFilterLogic.describe(makeFilter(sortKey: 'recentlyAdded')),
        'All pets · Recently added',
      );
    });

    test('describe summarizes all active filter flags and non-default sort', () {
      final summary = SavedFilterLogic.describe(
        makeFilter(
          query: ' tabby ',
          species: PetSpecies.cat,
          onlyOverdue: true,
          includeArchived: true,
          sortKey: 'nextDue',
        ),
      );
      expect(
        summary,
        '"tabby" · Cat · Overdue only · Include archived · Next care due',
      );
    });

    test('validateName enforces required trimmed name up to 40 chars', () {
      expect(SavedFilterLogic.validateName(null), isNotNull);
      expect(SavedFilterLogic.validateName(''), isNotNull);
      expect(SavedFilterLogic.validateName('   '), isNotNull);
      expect(SavedFilterLogic.validateName('a' * 41), isNotNull);
      expect(SavedFilterLogic.validateName('a' * 40), isNull);
      expect(SavedFilterLogic.validateName('  Overdue dogs  '), isNull);
    });

    test('isNameTaken detects case-insensitive duplicates and honors excludeId', () {
      final existing = [
        makeFilter(id: 1, name: 'Overdue Dogs'),
        makeFilter(id: 2, name: 'Senior Cats'),
      ];
      expect(SavedFilterLogic.isNameTaken('overdue dogs', existing), isTrue);
      expect(SavedFilterLogic.isNameTaken('  OVERDUE DOGS  ', existing), isTrue);
      expect(
        SavedFilterLogic.isNameTaken('overdue dogs', existing, excludeId: 1),
        isFalse,
      );
      expect(
        SavedFilterLogic.isNameTaken('overdue dogs', existing, excludeId: 2),
        isTrue,
      );
      expect(SavedFilterLogic.isNameTaken('Birds', existing), isFalse);
      expect(SavedFilterLogic.isNameTaken('   ', existing), isFalse);
    });
  });
}
