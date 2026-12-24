import '../models/pet_document.dart';

/// Renewal state of a pet document relative to a reference date.
enum RenewalStatus {
  valid,
  expiringSoon,
  expired,
  noExpiry;

  String get label {
    switch (this) {
      case RenewalStatus.valid:
        return 'Valid';
      case RenewalStatus.expiringSoon:
        return 'Expiring soon';
      case RenewalStatus.expired:
        return 'Expired';
      case RenewalStatus.noExpiry:
        return 'No expiry';
    }
  }
}

/// Summary of core document category coverage for a pet.
class DocumentCompleteness {
  const DocumentCompleteness({
    required this.presentCategories,
    required this.missingCategories,
    required this.ratio,
  });

  final List<DocumentCategory> presentCategories;
  final List<DocumentCategory> missingCategories;
  final double ratio;
}

/// Pure query, grouping, completeness, and sorting helpers for the pet
/// document vault.
abstract final class DocumentVault {
  static const int defaultExpiringSoonDays = 60;

  static const List<DocumentCategory> coreCategories = [
    DocumentCategory.vaccinationCertificate,
    DocumentCategory.microchip,
    DocumentCategory.registration,
    DocumentCategory.insurance,
  ];

  /// Returns documents expiring within `0..withinDays` calendar days of [now],
  /// sorted soonest-expiring first (ties broken by title, then `id`).
  ///
  /// Throws [ArgumentError] when [withinDays] is negative.
  static List<PetDocumentRecord> expiringSoon(
    List<PetDocumentRecord> docs,
    DateTime now, {
    int withinDays = defaultExpiringSoonDays,
  }) {
    _validateWithinDays(withinDays);
    final matches = <PetDocumentRecord>[
      for (final doc in docs)
        if (_isWithinExpiringWindow(doc, now, withinDays)) doc,
    ];
    matches.sort((a, b) => _compareByExpiryThenTitle(a, b, now));
    return matches;
  }

  /// Returns documents already expired on the calendar day of [now], sorted
  /// most-overdue first (ties broken by title, then `id`).
  static List<PetDocumentRecord> expired(
    List<PetDocumentRecord> docs,
    DateTime now,
  ) {
    final matches = <PetDocumentRecord>[
      for (final doc in docs)
        if (doc.isExpiredOn(now)) doc,
    ];
    matches.sort((a, b) => _compareByExpiryThenTitle(a, b, now));
    return matches;
  }

  /// Groups [docs] by [DocumentCategory], preserving input order within each
  /// bucket and omitting empty categories.
  static Map<DocumentCategory, List<PetDocumentRecord>> byCategory(
    List<PetDocumentRecord> docs,
  ) {
    final grouped = <DocumentCategory, List<PetDocumentRecord>>{};
    for (final doc in docs) {
      grouped.putIfAbsent(doc.category, () => <PetDocumentRecord>[]).add(doc);
    }
    return {
      for (final entry in grouped.entries)
        entry.key: List<PetDocumentRecord>.unmodifiable(entry.value),
    };
  }

  /// Case-insensitive substring search over title, reference number, issuer,
  /// and category label.
  ///
  /// Returns a shallow copy of [docs] when [query] is blank.
  static List<PetDocumentRecord> search(
    List<PetDocumentRecord> docs,
    String query,
  ) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return List<PetDocumentRecord>.of(docs);
    }
    return [
      for (final doc in docs)
        if (_matchesQuery(doc, needle)) doc,
    ];
  }

  /// Evaluates coverage of [coreCategories] from [docs] and the pet's
  /// [hasMicrochip] profile flag.
  static DocumentCompleteness completeness({
    required List<PetDocumentRecord> docs,
    required bool hasMicrochip,
  }) {
    final presentSet = <DocumentCategory>{
      for (final doc in docs) doc.category,
      if (hasMicrochip) DocumentCategory.microchip,
    };

    final present = <DocumentCategory>[];
    final missing = <DocumentCategory>[];
    for (final category in coreCategories) {
      if (presentSet.contains(category)) {
        present.add(category);
      } else {
        missing.add(category);
      }
    }

    final ratio = present.length / coreCategories.length;
    return DocumentCompleteness(
      presentCategories: List<DocumentCategory>.unmodifiable(present),
      missingCategories: List<DocumentCategory>.unmodifiable(missing),
      ratio: ratio,
    );
  }

  /// Classifies [doc]'s renewal standing relative to [now].
  ///
  /// Throws [ArgumentError] when [withinDays] is negative.
  static RenewalStatus renewalStatus(
    PetDocumentRecord doc,
    DateTime now, {
    int withinDays = defaultExpiringSoonDays,
  }) {
    _validateWithinDays(withinDays);
    final days = doc.daysUntilExpiry(now);
    if (days == null) return RenewalStatus.noExpiry;
    if (days < 0) return RenewalStatus.expired;
    if (days <= withinDays) return RenewalStatus.expiringSoon;
    return RenewalStatus.valid;
  }

  /// Returns a new list sorted for vault display: expired first (most overdue
  /// first), then expiring soon (soonest first), then remaining documents
  /// alphabetically by title.
  ///
  /// Throws [ArgumentError] when [withinDays] is negative.
  static List<PetDocumentRecord> sortForDisplay(
    List<PetDocumentRecord> docs,
    DateTime now, {
    int withinDays = defaultExpiringSoonDays,
  }) {
    _validateWithinDays(withinDays);
    final copy = List<PetDocumentRecord>.of(docs);
    copy.sort((a, b) {
      final statusA = renewalStatus(a, now, withinDays: withinDays);
      final statusB = renewalStatus(b, now, withinDays: withinDays);
      final bucketA = _displayBucket(statusA);
      final bucketB = _displayBucket(statusB);
      if (bucketA != bucketB) return bucketA.compareTo(bucketB);
      if (bucketA < 2) {
        return _compareByExpiryThenTitle(a, b, now);
      }
      return _compareByTitleThenId(a, b);
    });
    return copy;
  }

  static void _validateWithinDays(int withinDays) {
    if (withinDays < 0) {
      throw ArgumentError.value(
        withinDays,
        'withinDays',
        'Must be non-negative.',
      );
    }
  }

  static bool _isWithinExpiringWindow(
    PetDocumentRecord doc,
    DateTime now,
    int withinDays,
  ) {
    final days = doc.daysUntilExpiry(now);
    return days != null && days >= 0 && days <= withinDays;
  }

  static bool _matchesQuery(PetDocumentRecord doc, String needle) {
    if (doc.title.toLowerCase().contains(needle)) return true;
    final ref = doc.referenceNumber;
    if (ref != null && ref.toLowerCase().contains(needle)) return true;
    final issuer = doc.issuer;
    if (issuer != null && issuer.toLowerCase().contains(needle)) return true;
    if (doc.category.label.toLowerCase().contains(needle)) return true;
    return false;
  }

  static int _displayBucket(RenewalStatus status) {
    switch (status) {
      case RenewalStatus.expired:
        return 0;
      case RenewalStatus.expiringSoon:
        return 1;
      case RenewalStatus.valid:
      case RenewalStatus.noExpiry:
        return 2;
    }
  }

  static int _compareByExpiryThenTitle(
    PetDocumentRecord a,
    PetDocumentRecord b,
    DateTime now,
  ) {
    final daysA = a.daysUntilExpiry(now) ?? 0;
    final daysB = b.daysUntilExpiry(now) ?? 0;
    final byDays = daysA.compareTo(daysB);
    if (byDays != 0) return byDays;
    return _compareByTitleThenId(a, b);
  }

  static int _compareByTitleThenId(PetDocumentRecord a, PetDocumentRecord b) {
    final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
    if (byTitle != 0) return byTitle;
    return a.id.compareTo(b.id);
  }
}
