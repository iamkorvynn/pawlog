import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/document_vault.dart';
import 'package:pawlog/domain/models/pet_document.dart';

void main() {
  final fixedStamp = DateTime(2026, 1, 10, 9, 0);
  final today = DateTime(2026, 5, 1, 12, 0);

  PetDocumentRecord makeDoc({
    required int id,
    int petId = 1,
    required String title,
    DocumentCategory category = DocumentCategory.other,
    DateTime? issuedAt,
    DateTime? expiresAt,
    String? referenceNumber,
    String? issuer,
    String? filePath,
    String? notes,
  }) {
    return PetDocumentRecord(
      id: id,
      petId: petId,
      title: title,
      category: category,
      issuedAt: issuedAt,
      expiresAt: expiresAt,
      referenceNumber: referenceNumber,
      issuer: issuer,
      filePath: filePath,
      notes: notes,
      createdAt: fixedStamp,
      updatedAt: fixedStamp,
    );
  }

  group('DocumentCategory enum', () {
    test('contains all 9 document categories', () {
      expect(DocumentCategory.values.length, 9);
      expect(
        DocumentCategory.values,
        containsAll([
          DocumentCategory.vaccinationCertificate,
          DocumentCategory.microchip,
          DocumentCategory.insurance,
          DocumentCategory.registration,
          DocumentCategory.pedigree,
          DocumentCategory.adoption,
          DocumentCategory.medicalReport,
          DocumentCategory.travelPermit,
          DocumentCategory.other,
        ]),
      );
    });

    test('exposes unique storageKeys and non-empty labels', () {
      final keys = <String>{};
      for (final category in DocumentCategory.values) {
        expect(category.label, isNotEmpty);
        expect(category.storageKey, isNotEmpty);
        expect(keys.add(category.storageKey), isTrue);
      }
      expect(keys.length, 9);
    });

    test('marks typically expiring categories accurately', () {
      expect(DocumentCategory.vaccinationCertificate.typicallyExpires, isTrue);
      expect(DocumentCategory.insurance.typicallyExpires, isTrue);
      expect(DocumentCategory.registration.typicallyExpires, isTrue);
      expect(DocumentCategory.travelPermit.typicallyExpires, isTrue);
      expect(DocumentCategory.microchip.typicallyExpires, isFalse);
      expect(DocumentCategory.pedigree.typicallyExpires, isFalse);
      expect(DocumentCategory.adoption.typicallyExpires, isFalse);
      expect(DocumentCategory.medicalReport.typicallyExpires, isFalse);
      expect(DocumentCategory.other.typicallyExpires, isFalse);
    });

    test('fromStorageKey round-trips all values and falls back to other', () {
      for (final category in DocumentCategory.values) {
        expect(DocumentCategory.fromStorageKey(category.storageKey), category);
      }
      expect(DocumentCategory.fromStorageKey(null), DocumentCategory.other);
      expect(DocumentCategory.fromStorageKey(''), DocumentCategory.other);
      expect(DocumentCategory.fromStorageKey('unknown'), DocumentCategory.other);
    });

    test('tryParseStrict matches exact storage keys only', () {
      for (final category in DocumentCategory.values) {
        expect(DocumentCategory.tryParseStrict(category.storageKey), category);
      }
      expect(
        DocumentCategory.tryParseStrict('vaccinationCertificate'),
        isNull,
      );
      expect(DocumentCategory.tryParseStrict('INSURANCE'), isNull);
      expect(DocumentCategory.tryParseStrict('travelPermit'), isNull);
      expect(DocumentCategory.tryParseStrict(null), isNull);
      expect(DocumentCategory.tryParseStrict(123), isNull);
    });
  });

  group('PetDocumentRecord expiry helpers', () {
    test('returns false and null when expiresAt is absent', () {
      final doc = makeDoc(id: 1, title: 'Adoption contract');
      expect(doc.isExpiredOn(today), isFalse);
      expect(doc.daysUntilExpiry(today), isNull);
    });

    test('remains valid on expiry day regardless of time of day', () {
      final doc = makeDoc(
        id: 1,
        title: 'Rabies cert',
        expiresAt: DateTime(2026, 5, 1, 0, 5),
      );
      expect(doc.isExpiredOn(DateTime(2026, 5, 1, 23, 59)), isFalse);
      expect(doc.daysUntilExpiry(DateTime(2026, 5, 1, 23, 59)), 0);
    });

    test('reports expired strictly after expiry calendar day', () {
      final doc = makeDoc(
        id: 1,
        title: 'Rabies cert',
        expiresAt: DateTime(2026, 5, 1, 23, 59),
      );
      expect(doc.isExpiredOn(DateTime(2026, 5, 2, 0, 1)), isTrue);
      expect(doc.daysUntilExpiry(DateTime(2026, 5, 2, 0, 1)), -1);
    });

    test('computes positive future days accurately across month boundaries', () {
      final doc = makeDoc(
        id: 1,
        title: 'Travel permit',
        expiresAt: DateTime(2026, 7, 1, 8, 0),
      );
      expect(doc.daysUntilExpiry(DateTime(2026, 5, 1, 22, 0)), 61);
      expect(doc.daysUntilExpiry(DateTime(2026, 5, 2, 6, 0)), 60);
      expect(doc.daysUntilExpiry(DateTime(2026, 6, 1, 18, 0)), 30);
    });

    test('stores optional metadata fields faithfully', () {
      final issued = DateTime(2025, 5, 1);
      final expires = DateTime(2026, 5, 1);
      final doc = makeDoc(
        id: 7,
        petId: 3,
        title: 'Policy A',
        category: DocumentCategory.insurance,
        issuedAt: issued,
        expiresAt: expires,
        referenceNumber: 'POL-2025-99',
        issuer: 'Pawsure',
        filePath: '/vault/policy_a.pdf',
        notes: 'Annual renewal',
      );
      expect(doc.id, 7);
      expect(doc.petId, 3);
      expect(doc.issuedAt, issued);
      expect(doc.expiresAt, expires);
      expect(doc.referenceNumber, 'POL-2025-99');
      expect(doc.issuer, 'Pawsure');
      expect(doc.filePath, '/vault/policy_a.pdf');
      expect(doc.notes, 'Annual renewal');
    });
  });

  group('RenewalStatus enum', () {
    test('exposes clear non-empty labels for every status', () {
      expect(RenewalStatus.values.length, 4);
      expect(RenewalStatus.valid.label, 'Valid');
      expect(RenewalStatus.expiringSoon.label, 'Expiring soon');
      expect(RenewalStatus.expired.label, 'Expired');
      expect(RenewalStatus.noExpiry.label, 'No expiry');
    });
  });

  group('DocumentVault.renewalStatus', () {
    test('returns noExpiry when expiresAt is null', () {
      final doc = makeDoc(id: 1, title: 'Pedigree');
      expect(DocumentVault.renewalStatus(doc, today), RenewalStatus.noExpiry);
    });

    test('returns expired when expiry date is before today', () {
      final doc = makeDoc(
        id: 1,
        title: 'License',
        expiresAt: DateTime(2026, 4, 30),
      );
      expect(DocumentVault.renewalStatus(doc, today), RenewalStatus.expired);
    });

    test('returns expiringSoon for 0 and 60 days remaining', () {
      final dueToday = makeDoc(
        id: 1,
        title: 'Due today',
        expiresAt: DateTime(2026, 5, 1),
      );
      final dueIn60 = makeDoc(
        id: 2,
        title: 'Due in 60',
        expiresAt: DateTime(2026, 6, 30),
      );
      expect(
        DocumentVault.renewalStatus(dueToday, today),
        RenewalStatus.expiringSoon,
      );
      expect(
        DocumentVault.renewalStatus(dueIn60, today),
        RenewalStatus.expiringSoon,
      );
    });

    test('returns valid when expiry is beyond 60 days', () {
      final doc = makeDoc(
        id: 1,
        title: 'Due in 61',
        expiresAt: DateTime(2026, 7, 1),
      );
      expect(DocumentVault.renewalStatus(doc, today), RenewalStatus.valid);
    });

    test('respects custom withinDays threshold and rejects negative values', () {
      final doc = makeDoc(
        id: 1,
        title: 'Insurance',
        expiresAt: DateTime(2026, 5, 16),
      );
      expect(
        DocumentVault.renewalStatus(doc, today, withinDays: 14),
        RenewalStatus.valid,
      );
      expect(
        DocumentVault.renewalStatus(doc, today, withinDays: 15),
        RenewalStatus.expiringSoon,
      );
      expect(
        () => DocumentVault.renewalStatus(doc, today, withinDays: -1),
        throwsArgumentError,
      );
    });
  });

  group('DocumentVault.expiringSoon', () {
    test('returns empty list for empty vault', () {
      expect(DocumentVault.expiringSoon(const [], today), isEmpty);
    });

    test('filters to 0..withinDays and excludes expired, far future, and null expiry', () {
      final docs = [
        makeDoc(id: 1, title: 'Expired', expiresAt: DateTime(2026, 4, 30)),
        makeDoc(id: 2, title: 'Today', expiresAt: DateTime(2026, 5, 1)),
        makeDoc(id: 3, title: 'Day 60', expiresAt: DateTime(2026, 6, 30)),
        makeDoc(id: 4, title: 'Day 61', expiresAt: DateTime(2026, 7, 1)),
        makeDoc(id: 5, title: 'No expiry'),
      ];
      final result = DocumentVault.expiringSoon(docs, today);
      expect(result.map((d) => d.id), [2, 3]);
    });

    test('sorts soonest first and breaks ties by case-insensitive title then id', () {
      final docs = [
        makeDoc(id: 1, title: 'Zeta', expiresAt: DateTime(2026, 5, 10)),
        makeDoc(id: 2, title: 'beta', expiresAt: DateTime(2026, 5, 5)),
        makeDoc(id: 3, title: 'Alpha', expiresAt: DateTime(2026, 5, 5)),
        makeDoc(id: 4, title: 'alpha', expiresAt: DateTime(2026, 5, 5)),
      ];
      final result = DocumentVault.expiringSoon(docs, today);
      expect(result.map((d) => d.id), [3, 4, 2, 1]);
    });

    test('supports custom withinDays including zero', () {
      final docs = [
        makeDoc(id: 1, title: 'Today', expiresAt: DateTime(2026, 5, 1)),
        makeDoc(id: 2, title: 'Tomorrow', expiresAt: DateTime(2026, 5, 2)),
      ];
      expect(
        DocumentVault.expiringSoon(docs, today, withinDays: 0).map((d) => d.id),
        [1],
      );
      expect(
        () => DocumentVault.expiringSoon(docs, today, withinDays: -5),
        throwsArgumentError,
      );
    });
  });

  group('DocumentVault.expired', () {
    test('returns empty list when no documents are expired', () {
      final docs = [
        makeDoc(id: 1, title: 'Today', expiresAt: DateTime(2026, 5, 1)),
        makeDoc(id: 2, title: 'No expiry'),
      ];
      expect(DocumentVault.expired(docs, today), isEmpty);
    });

    test('returns only expired documents sorted most overdue first', () {
      final docs = [
        makeDoc(id: 1, title: 'Yesterday', expiresAt: DateTime(2026, 4, 30)),
        makeDoc(id: 2, title: 'Long ago', expiresAt: DateTime(2026, 1, 1)),
        makeDoc(id: 3, title: 'Last week', expiresAt: DateTime(2026, 4, 24)),
        makeDoc(id: 4, title: 'Future', expiresAt: DateTime(2026, 6, 1)),
      ];
      final result = DocumentVault.expired(docs, today);
      expect(result.map((d) => d.id), [2, 3, 1]);
    });
  });

  group('DocumentVault.byCategory', () {
    test('returns empty map for empty input', () {
      expect(DocumentVault.byCategory(const []), isEmpty);
    });

    test('groups documents preserving input order and returns unmodifiable lists', () {
      final docs = [
        makeDoc(id: 1, title: 'Rabies', category: DocumentCategory.vaccinationCertificate),
        makeDoc(id: 2, title: 'Policy', category: DocumentCategory.insurance),
        makeDoc(id: 3, title: 'DHPP', category: DocumentCategory.vaccinationCertificate),
      ];
      final grouped = DocumentVault.byCategory(docs);
      expect(
        grouped.keys,
        unorderedEquals([
          DocumentCategory.vaccinationCertificate,
          DocumentCategory.insurance,
        ]),
      );
      expect(
        grouped[DocumentCategory.vaccinationCertificate]!.map((d) => d.id),
        [1, 3],
      );
      expect(grouped[DocumentCategory.insurance]!.map((d) => d.id), [2]);
      expect(
        () => grouped[DocumentCategory.insurance]!.add(docs.first),
        throwsUnsupportedError,
      );
    });
  });

  group('DocumentVault.search', () {
    final docs = [
      makeDoc(
        id: 1,
        title: 'Annual Rabies Shot',
        category: DocumentCategory.vaccinationCertificate,
        referenceNumber: 'VAC-9942',
        issuer: 'Oakwood Vet Clinic',
      ),
      makeDoc(
        id: 2,
        title: 'HomeAway Plan',
        category: DocumentCategory.insurance,
        referenceNumber: 'INS-770',
        issuer: 'PawShield',
      ),
      makeDoc(
        id: 3,
        title: 'EU Passport',
        category: DocumentCategory.travelPermit,
      ),
    ];

    test('returns shallow copy when query is empty or whitespace', () {
      final result = DocumentVault.search(docs, '   ');
      expect(result.map((d) => d.id), [1, 2, 3]);
      expect(identical(result, docs), isFalse);
    });

    test('matches title case-insensitively', () {
      final result = DocumentVault.search(docs, 'rabies');
      expect(result.map((d) => d.id), [1]);
    });

    test('matches reference number case-insensitively', () {
      final result = DocumentVault.search(docs, 'ins-77');
      expect(result.map((d) => d.id), [2]);
    });

    test('matches issuer case-insensitively', () {
      final result = DocumentVault.search(docs, 'oakwood');
      expect(result.map((d) => d.id), [1]);
    });

    test('matches category label case-insensitively', () {
      final result = DocumentVault.search(docs, 'TRAVEL PERMIT');
      expect(result.map((d) => d.id), [3]);
    });

    test('returns empty list when no field matches', () {
      expect(DocumentVault.search(docs, 'pedigree'), isEmpty);
    });

    test('handles null referenceNumber and issuer safely', () {
      final result = DocumentVault.search(docs, 'passport');
      expect(result.map((d) => d.id), [3]);
    });
  });

  group('DocumentVault.completeness', () {
    test('reports 0.0 ratio when vault is empty and pet has no microchip', () {
      final result = DocumentVault.completeness(
        docs: const [],
        hasMicrochip: false,
      );
      expect(result.presentCategories, isEmpty);
      expect(result.missingCategories, DocumentVault.coreCategories);
      expect(result.ratio, 0.0);
    });

    test('counts hasMicrochip flag toward microchip core category', () {
      final result = DocumentVault.completeness(
        docs: const [],
        hasMicrochip: true,
      );
      expect(result.presentCategories, [DocumentCategory.microchip]);
      expect(result.missingCategories, [
        DocumentCategory.vaccinationCertificate,
        DocumentCategory.registration,
        DocumentCategory.insurance,
      ]);
      expect(result.ratio, 0.25);
    });

    test('ignores non-core categories and deduplicates multiple docs in one category', () {
      final docs = [
        makeDoc(id: 1, title: 'Rabies', category: DocumentCategory.vaccinationCertificate),
        makeDoc(id: 2, title: 'Bordetella', category: DocumentCategory.vaccinationCertificate),
        makeDoc(id: 3, title: 'Pedigree', category: DocumentCategory.pedigree),
        makeDoc(id: 4, title: 'Adoption', category: DocumentCategory.adoption),
      ];
      final result = DocumentVault.completeness(
        docs: docs,
        hasMicrochip: false,
      );
      expect(
        result.presentCategories,
        [DocumentCategory.vaccinationCertificate],
      );
      expect(result.missingCategories, [
        DocumentCategory.microchip,
        DocumentCategory.registration,
        DocumentCategory.insurance,
      ]);
      expect(result.ratio, 0.25);
    });

    test('reports 1.0 ratio when all core categories are covered', () {
      final docs = [
        makeDoc(id: 1, title: 'Vacc', category: DocumentCategory.vaccinationCertificate),
        makeDoc(id: 2, title: 'Reg', category: DocumentCategory.registration),
        makeDoc(id: 3, title: 'Ins', category: DocumentCategory.insurance),
      ];
      final result = DocumentVault.completeness(
        docs: docs,
        hasMicrochip: true,
      );
      expect(result.presentCategories, DocumentVault.coreCategories);
      expect(result.missingCategories, isEmpty);
      expect(result.ratio, 1.0);
    });

    test('returns unmodifiable present and missing lists', () {
      final result = DocumentVault.completeness(
        docs: const [],
        hasMicrochip: false,
      );
      expect(
        () => result.presentCategories.add(DocumentCategory.insurance),
        throwsUnsupportedError,
      );
      expect(
        () => result.missingCategories.clear(),
        throwsUnsupportedError,
      );
    });
  });

  group('DocumentVault.sortForDisplay', () {
    test('orders expired first, then expiring soon, then rest alphabetically by title', () {
      final docs = [
        makeDoc(id: 1, title: 'Zebra No Expiry'),
        makeDoc(id: 2, title: 'Valid Alpha', expiresAt: DateTime(2026, 9, 1)),
        makeDoc(id: 3, title: 'Expiring Late', expiresAt: DateTime(2026, 6, 20)),
        makeDoc(id: 4, title: 'Expired Recent', expiresAt: DateTime(2026, 4, 29)),
        makeDoc(id: 5, title: 'Expiring Early', expiresAt: DateTime(2026, 5, 3)),
        makeDoc(id: 6, title: 'Expired Old', expiresAt: DateTime(2026, 3, 1)),
        makeDoc(id: 7, title: 'beta No Expiry'),
      ];
      final sorted = DocumentVault.sortForDisplay(docs, today);
      expect(sorted.map((d) => d.id), [6, 4, 5, 3, 7, 2, 1]);
    });

    test('does not mutate the input list', () {
      final docs = [
        makeDoc(id: 1, title: 'Valid', expiresAt: DateTime(2026, 9, 1)),
        makeDoc(id: 2, title: 'Expired', expiresAt: DateTime(2026, 4, 1)),
      ];
      final sorted = DocumentVault.sortForDisplay(docs, today);
      expect(docs.map((d) => d.id), [1, 2]);
      expect(sorted.map((d) => d.id), [2, 1]);
    });
  });
}
