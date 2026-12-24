import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/date_utils.dart';
import 'package:pawlog/domain/logic/document_reminders.dart';
import 'package:pawlog/domain/logic/document_validators.dart';
import 'package:pawlog/domain/models/pet_document.dart';

void main() {
  final fixedStamp = DateTime(2026, 1, 1, 10, 0);
  // Fixed anchor expiry: July 1, 2026.
  // -60d = May 2, 2026 | -30d = June 1, 2026 | -7d = June 24, 2026.
  final anchorExpiry = DateTime(2026, 7, 1, 14, 30);

  PetDocumentRecord makeDoc({
    int id = 1,
    String title = 'Rabies Certificate',
    DocumentCategory category = DocumentCategory.vaccinationCertificate,
    DateTime? expiresAt,
  }) {
    return PetDocumentRecord(
      id: id,
      petId: 1,
      title: title,
      category: category,
      expiresAt: expiresAt,
      createdAt: fixedStamp,
      updatedAt: fixedStamp,
    );
  }

  group('DocumentReminders.reminderDates', () {
    test('returns empty list when document has no expiry date', () {
      final doc = makeDoc(expiresAt: null);
      expect(DocumentReminders.reminderDates(doc), isEmpty);
    });

    test('returns 60, 30, and 7 day lead dates in chronological order', () {
      final doc = makeDoc(expiresAt: anchorExpiry);
      expect(DocumentReminders.reminderDates(doc), [
        DateTime(2026, 5, 2),
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 24),
      ]);
    });

    test('strips time-of-day components to midnight', () {
      final doc = makeDoc(expiresAt: DateTime(2026, 7, 1, 23, 45));
      for (final date in DocumentReminders.reminderDates(doc)) {
        expect(date.hour, 0);
        expect(date.minute, 0);
        expect(date.second, 0);
      }
    });

    test('handles year boundaries cleanly', () {
      final doc = makeDoc(expiresAt: DateTime(2027, 1, 15));
      expect(DocumentReminders.reminderDates(doc), [
        DateTime(2026, 11, 16),
        DateTime(2026, 12, 16),
        DateTime(2027, 1, 8),
      ]);
    });
  });

  group('DocumentReminders.nextReminder', () {
    final doc = makeDoc(expiresAt: anchorExpiry);

    test('returns null when document has no expiry date', () {
      expect(
        DocumentReminders.nextReminder(makeDoc(expiresAt: null), DateTime(2026, 5, 1)),
        isNull,
      );
    });

    test('returns 60-day reminder before it arrives', () {
      expect(
        DocumentReminders.nextReminder(doc, DateTime(2026, 5, 1, 23, 59)),
        DateTime(2026, 5, 2),
      );
    });

    test('returns 60-day reminder on the exact 60-day date', () {
      expect(
        DocumentReminders.nextReminder(doc, DateTime(2026, 5, 2, 18, 0)),
        DateTime(2026, 5, 2),
      );
    });

    test('advances to 30-day reminder the day after 60-day milestone', () {
      expect(
        DocumentReminders.nextReminder(doc, DateTime(2026, 5, 3)),
        DateTime(2026, 6, 1),
      );
    });

    test('returns 30-day reminder on exact 30-day date and 7-day after', () {
      expect(
        DocumentReminders.nextReminder(doc, DateTime(2026, 6, 1)),
        DateTime(2026, 6, 1),
      );
      expect(
        DocumentReminders.nextReminder(doc, DateTime(2026, 6, 2)),
        DateTime(2026, 6, 24),
      );
    });

    test('returns 7-day reminder on exact 7-day date', () {
      expect(
        DocumentReminders.nextReminder(doc, DateTime(2026, 6, 24, 9, 0)),
        DateTime(2026, 6, 24),
      );
    });

    test('returns null once all reminder dates have passed', () {
      expect(
        DocumentReminders.nextReminder(doc, DateTime(2026, 6, 25)),
        isNull,
      );
      expect(
        DocumentReminders.nextReminder(doc, DateTime(2026, 7, 1)),
        isNull,
      );
      expect(
        DocumentReminders.nextReminder(doc, DateTime(2026, 7, 10)),
        isNull,
      );
    });
  });

  group('DocumentReminders.shouldRemind', () {
    final doc = makeDoc(expiresAt: anchorExpiry);

    test('returns false when document has no expiry date', () {
      expect(
        DocumentReminders.shouldRemind(makeDoc(expiresAt: null), DateTime(2026, 6, 1)),
        isFalse,
      );
    });

    test('returns false before the 60-day threshold', () {
      expect(
        DocumentReminders.shouldRemind(doc, DateTime(2026, 5, 1)),
        isFalse,
      );
    });

    test('reminds once when crossing the 60-day threshold', () {
      expect(
        DocumentReminders.shouldRemind(doc, DateTime(2026, 5, 2)),
        isTrue,
      );
      expect(
        DocumentReminders.shouldRemind(
          doc,
          DateTime(2026, 5, 2, 20, 0),
          lastRemindedAt: DateTime(2026, 5, 2, 8, 0),
        ),
        isFalse,
      );
      expect(
        DocumentReminders.shouldRemind(
          doc,
          DateTime(2026, 5, 20),
          lastRemindedAt: DateTime(2026, 5, 2),
        ),
        isFalse,
      );
    });

    test('reminds again when reaching the 30-day threshold', () {
      expect(
        DocumentReminders.shouldRemind(
          doc,
          DateTime(2026, 6, 1),
          lastRemindedAt: DateTime(2026, 5, 2),
        ),
        isTrue,
      );
      expect(
        DocumentReminders.shouldRemind(
          doc,
          DateTime(2026, 6, 10),
          lastRemindedAt: DateTime(2026, 6, 1),
        ),
        isFalse,
      );
    });

    test('reminds again when reaching the 7-day threshold', () {
      expect(
        DocumentReminders.shouldRemind(
          doc,
          DateTime(2026, 6, 24),
          lastRemindedAt: DateTime(2026, 6, 1),
        ),
        isTrue,
      );
      expect(
        DocumentReminders.shouldRemind(
          doc,
          DateTime(2026, 7, 1),
          lastRemindedAt: DateTime(2026, 6, 24),
        ),
        isFalse,
      );
    });

    test('reminds once after expiry if not reminded on or after expiry date', () {
      expect(
        DocumentReminders.shouldRemind(
          doc,
          DateTime(2026, 7, 2),
          lastRemindedAt: DateTime(2026, 6, 24),
        ),
        isTrue,
      );
      expect(
        DocumentReminders.shouldRemind(
          doc,
          DateTime(2026, 7, 5),
          lastRemindedAt: DateTime(2026, 7, 2),
        ),
        isFalse,
      );
      expect(
        DocumentReminders.shouldRemind(
          doc,
          DateTime(2026, 7, 10),
          lastRemindedAt: DateTime(2026, 7, 1),
        ),
        isFalse,
      );
    });

    test('reminds immediately when overdue and never reminded before', () {
      expect(
        DocumentReminders.shouldRemind(doc, DateTime(2026, 7, 10)),
        isTrue,
      );
    });

    test('does not remind if lastRemindedAt is in the future relative to now', () {
      expect(
        DocumentReminders.shouldRemind(
          doc,
          DateTime(2026, 6, 1),
          lastRemindedAt: DateTime(2026, 6, 5),
        ),
        isFalse,
      );
    });
  });

  group('DocumentReminders.renewalMessage', () {
    final doc = makeDoc(title: 'Rabies Certificate', expiresAt: anchorExpiry);

    test('formats message for document without expiry date', () {
      final noExpiry = makeDoc(title: 'Adoption Papers', expiresAt: null);
      expect(
        DocumentReminders.renewalMessage(noExpiry, DateTime(2026, 5, 1)),
        'Adoption Papers has no expiry date.',
      );
    });

    test('formats valid, expiring soon, tomorrow, today, yesterday, and overdue messages', () {
      expect(
        DocumentReminders.renewalMessage(doc, DateTime(2026, 5, 1)),
        'Rabies Certificate is valid for 61 more days.',
      );
      expect(
        DocumentReminders.renewalMessage(doc, DateTime(2026, 5, 2)),
        'Rabies Certificate expires in 60 days.',
      );
      expect(
        DocumentReminders.renewalMessage(doc, DateTime(2026, 6, 30)),
        'Rabies Certificate expires tomorrow.',
      );
      expect(
        DocumentReminders.renewalMessage(doc, DateTime(2026, 7, 1)),
        'Rabies Certificate expires today.',
      );
      expect(
        DocumentReminders.renewalMessage(doc, DateTime(2026, 7, 2)),
        'Rabies Certificate expired yesterday.',
      );
      expect(
        DocumentReminders.renewalMessage(doc, DateTime(2026, 7, 11)),
        'Rabies Certificate expired 10 days ago.',
      );
    });

    test('falls back to category label when title is blank', () {
      final blank = makeDoc(
        title: '   ',
        category: DocumentCategory.insurance,
        expiresAt: DateTime(2026, 7, 1),
      );
      expect(
        DocumentReminders.renewalMessage(blank, DateTime(2026, 7, 1)),
        'Insurance expires today.',
      );
    });
  });

  group('DocumentValidators', () {
    test('validateTitle rejects null, empty, whitespace, and >100 chars', () {
      expect(DocumentValidators.validateTitle(null), isNotNull);
      expect(DocumentValidators.validateTitle(''), isNotNull);
      expect(DocumentValidators.validateTitle('   '), isNotNull);
      expect(DocumentValidators.validateTitle('A' * 101), isNotNull);
    });

    test('validateTitle accepts valid names up to 100 trimmed chars', () {
      expect(DocumentValidators.validateTitle('Rabies shot'), isNull);
      expect(DocumentValidators.validateTitle('  ${'A' * 100}  '), isNull);
    });

    test('validateReferenceNumber is optional and enforces max 60 chars', () {
      expect(DocumentValidators.validateReferenceNumber(null), isNull);
      expect(DocumentValidators.validateReferenceNumber(''), isNull);
      expect(DocumentValidators.validateReferenceNumber('   '), isNull);
      expect(DocumentValidators.validateReferenceNumber('R' * 60), isNull);
      expect(DocumentValidators.validateReferenceNumber('  ${'R' * 60}  '), isNull);
      expect(DocumentValidators.validateReferenceNumber('R' * 61), isNotNull);
    });

    test('validateIssuer is optional and enforces max 80 chars', () {
      expect(DocumentValidators.validateIssuer(null), isNull);
      expect(DocumentValidators.validateIssuer(''), isNull);
      expect(DocumentValidators.validateIssuer('   '), isNull);
      expect(DocumentValidators.validateIssuer('I' * 80), isNull);
      expect(DocumentValidators.validateIssuer('  ${'I' * 80}  '), isNull);
      expect(DocumentValidators.validateIssuer('I' * 81), isNotNull);
    });

    test('validateDates allows null endpoints and same calendar day', () {
      final d = DateTime(2026, 5, 1, 18, 0);
      expect(DocumentValidators.validateDates(null, null), isNull);
      expect(DocumentValidators.validateDates(d, null), isNull);
      expect(DocumentValidators.validateDates(null, d), isNull);
      expect(
        DocumentValidators.validateDates(
          DateTime(2026, 5, 1, 22, 0),
          DateTime(2026, 5, 1, 6, 0),
        ),
        isNull,
      );
      expect(
        DocumentValidators.validateDates(
          DateTime(2026, 5, 1),
          DateTime(2026, 5, 2),
        ),
        isNull,
      );
    });

    test('validateDates rejects expiry before issue calendar day', () {
      expect(
        DocumentValidators.validateDates(
          DateTime(2026, 5, 2),
          DateTime(2026, 5, 1),
        ),
        isNotNull,
      );
    });
  });

  group('Category and ISO date parsing with fixed dates', () {
    test('parses valid ISO date strings into fixed calendar dates', () {
      final parsed = PawDateUtils.tryParseIso('2026-07-01T14:30:00');
      expect(parsed, DateTime(2026, 7, 1, 14, 30));
      expect(PawDateUtils.tryParseIso('   '), isNull);
      expect(PawDateUtils.tryParseIso('not-a-date'), isNull);
      expect(PawDateUtils.tryParseIso(null), isNull);
    });

    test('round-trips parsed document dates through reminder scheduling', () {
      final issued = PawDateUtils.tryParseIso('2025-07-01');
      final expires = PawDateUtils.tryParseIso('2026-07-01');
      final category = DocumentCategory.tryParseStrict('travel_permit');
      expect(category, DocumentCategory.travelPermit);
      expect(DocumentValidators.validateDates(issued, expires), isNull);

      final doc = makeDoc(
        title: 'EU Travel Permit',
        category: category!,
        expiresAt: expires,
      );
      expect(DocumentReminders.reminderDates(doc), [
        DateTime(2026, 5, 2),
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 24),
      ]);
    });

    test('parses UTC ISO strings accurately for expiry calculations', () {
      final expiresUtc = PawDateUtils.tryParseIso('2026-07-01T00:00:00Z');
      final nowUtc = PawDateUtils.tryParseIso('2026-06-24T23:59:59Z');
      final doc = makeDoc(expiresAt: expiresUtc);
      expect(doc.daysUntilExpiry(nowUtc!), 7);
      expect(DocumentReminders.shouldRemind(doc, nowUtc), isTrue);
    });

    test('rejects invalid category keys strictly while fallback returns other', () {
      expect(DocumentCategory.tryParseStrict('medical_report'), DocumentCategory.medicalReport);
      expect(DocumentCategory.tryParseStrict('medicalReport'), isNull);
      expect(DocumentCategory.fromStorageKey('medicalReport'), DocumentCategory.other);
    });
  });
}
