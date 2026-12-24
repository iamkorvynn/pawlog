import 'date_utils.dart';

/// Pure inline validation functions for pet document vault entries.
abstract final class DocumentValidators {
  static const int maxTitleLength = 100;
  static const int maxReferenceNumberLength = 60;
  static const int maxIssuerLength = 80;

  /// Validates a required document title (max [maxTitleLength] characters).
  static String? validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a document title.';
    }
    if (trimmed.length > maxTitleLength) {
      return 'Document title must be $maxTitleLength characters or fewer.';
    }
    return null;
  }

  /// Validates an optional reference number (max [maxReferenceNumberLength]
  /// characters).
  static String? validateReferenceNumber(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxReferenceNumberLength) {
      return 'Reference number must be $maxReferenceNumberLength characters or fewer.';
    }
    return null;
  }

  /// Validates an optional issuer name (max [maxIssuerLength] characters).
  static String? validateIssuer(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxIssuerLength) {
      return 'Issuer must be $maxIssuerLength characters or fewer.';
    }
    return null;
  }

  /// Validates optional document [issued] and [expires] dates, ensuring
  /// [expires] is not on an earlier calendar day than [issued].
  static String? validateDates(DateTime? issued, DateTime? expires) {
    if (issued == null || expires == null) return null;
    if (PawDateUtils.dateOnly(expires).isBefore(PawDateUtils.dateOnly(issued))) {
      return 'Expiry date cannot be before the issue date.';
    }
    return null;
  }
}
