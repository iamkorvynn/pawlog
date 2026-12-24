/// Category of stored pet document in the vault.
enum DocumentCategory {
  vaccinationCertificate,
  microchip,
  insurance,
  registration,
  pedigree,
  adoption,
  medicalReport,
  travelPermit,
  other;

  String get storageKey {
    switch (this) {
      case DocumentCategory.vaccinationCertificate:
        return 'vaccination_certificate';
      case DocumentCategory.microchip:
        return 'microchip';
      case DocumentCategory.insurance:
        return 'insurance';
      case DocumentCategory.registration:
        return 'registration';
      case DocumentCategory.pedigree:
        return 'pedigree';
      case DocumentCategory.adoption:
        return 'adoption';
      case DocumentCategory.medicalReport:
        return 'medical_report';
      case DocumentCategory.travelPermit:
        return 'travel_permit';
      case DocumentCategory.other:
        return 'other';
    }
  }

  String get label {
    switch (this) {
      case DocumentCategory.vaccinationCertificate:
        return 'Vaccination certificate';
      case DocumentCategory.microchip:
        return 'Microchip';
      case DocumentCategory.insurance:
        return 'Insurance';
      case DocumentCategory.registration:
        return 'Registration';
      case DocumentCategory.pedigree:
        return 'Pedigree';
      case DocumentCategory.adoption:
        return 'Adoption';
      case DocumentCategory.medicalReport:
        return 'Medical report';
      case DocumentCategory.travelPermit:
        return 'Travel permit';
      case DocumentCategory.other:
        return 'Other';
    }
  }

  /// Whether documents in this category normally carry an expiration date.
  bool get typicallyExpires {
    switch (this) {
      case DocumentCategory.vaccinationCertificate:
      case DocumentCategory.insurance:
      case DocumentCategory.registration:
      case DocumentCategory.travelPermit:
        return true;
      case DocumentCategory.microchip:
      case DocumentCategory.pedigree:
      case DocumentCategory.adoption:
      case DocumentCategory.medicalReport:
      case DocumentCategory.other:
        return false;
    }
  }

  static DocumentCategory fromStorageKey(String? raw) {
    switch (raw) {
      case 'vaccination_certificate':
        return DocumentCategory.vaccinationCertificate;
      case 'microchip':
        return DocumentCategory.microchip;
      case 'insurance':
        return DocumentCategory.insurance;
      case 'registration':
        return DocumentCategory.registration;
      case 'pedigree':
        return DocumentCategory.pedigree;
      case 'adoption':
        return DocumentCategory.adoption;
      case 'medical_report':
        return DocumentCategory.medicalReport;
      case 'travel_permit':
        return DocumentCategory.travelPermit;
      case 'other':
        return DocumentCategory.other;
      default:
        return DocumentCategory.other;
    }
  }

  static DocumentCategory? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in DocumentCategory.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Immutable pet document record stored in the document vault.
class PetDocumentRecord {
  const PetDocumentRecord({
    required this.id,
    required this.petId,
    required this.title,
    required this.category,
    this.issuedAt,
    this.expiresAt,
    this.referenceNumber,
    this.issuer,
    this.filePath,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int petId;
  final String title;
  final DocumentCategory category;
  final DateTime? issuedAt;
  final DateTime? expiresAt;
  final String? referenceNumber;
  final String? issuer;
  final String? filePath;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Returns whether this document is expired on the calendar day of [date].
  ///
  /// Documents without [expiresAt] never expire and always return `false`.
  /// A document remains valid through its expiry calendar day and is considered
  /// expired strictly after that date.
  bool isExpiredOn(DateTime date) {
    final expiry = expiresAt;
    if (expiry == null) return false;
    final day = DateTime.utc(date.year, date.month, date.day);
    final expiryDay = DateTime.utc(expiry.year, expiry.month, expiry.day);
    return day.isAfter(expiryDay);
  }

  /// Calendar days remaining until [expiresAt] relative to [now], or `null`
  /// when the document has no expiry date.
  ///
  /// Returns `0` on the expiry day and negative values once expired.
  int? daysUntilExpiry(DateTime now) {
    final expiry = expiresAt;
    if (expiry == null) return null;
    final nowDay = DateTime.utc(now.year, now.month, now.day);
    final expiryDay = DateTime.utc(expiry.year, expiry.month, expiry.day);
    return expiryDay.difference(nowDay).inDays;
  }
}
