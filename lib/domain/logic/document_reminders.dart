import '../models/pet_document.dart';
import 'date_utils.dart';

/// Pure expiry reminder scheduling and messaging helpers for pet documents.
abstract final class DocumentReminders {
  /// Lead times (in calendar days before expiry) in chronological order.
  static const List<int> reminderLeadDays = [60, 30, 7];

  /// Returns calendar dates 60, 30, and 7 days before [doc]'s expiry date in
  /// chronological order, or an empty list if [doc] has no expiry date.
  static List<DateTime> reminderDates(PetDocumentRecord doc) {
    final expiry = doc.expiresAt;
    if (expiry == null) return const [];
    return [
      for (final days in reminderLeadDays) PawDateUtils.addDays(expiry, -days),
    ];
  }

  /// Returns the earliest reminder date on or after the calendar day of [now],
  /// or `null` if [doc] has no expiry date or all reminder dates have passed.
  static DateTime? nextReminder(PetDocumentRecord doc, DateTime now) {
    final today = PawDateUtils.dateOnly(now);
    for (final date in reminderDates(doc)) {
      if (!date.isBefore(today)) return date;
    }
    return null;
  }

  /// Returns whether a renewal reminder should be surfaced on [now] given an
  /// optional [lastRemindedAt] timestamp.
  ///
  /// Triggers once per crossed milestone (`60`, `30`, and `7` days prior to
  /// expiry) and once after expiry if not already reminded on or after the
  /// expiry date. Never reminds more than once on the same calendar day.
  static bool shouldRemind(
    PetDocumentRecord doc,
    DateTime now, {
    DateTime? lastRemindedAt,
  }) {
    final expiry = doc.expiresAt;
    if (expiry == null) return false;

    final today = PawDateUtils.dateOnly(now);
    final lastDay =
        lastRemindedAt != null ? PawDateUtils.dateOnly(lastRemindedAt) : null;
    if (lastDay != null && !lastDay.isBefore(today)) return false;

    final days = doc.daysUntilExpiry(now)!;
    if (days < 0) {
      final expiryDay = PawDateUtils.dateOnly(expiry);
      return lastDay == null || lastDay.isBefore(expiryDay);
    }

    DateTime? latestDue;
    for (final date in reminderDates(doc)) {
      if (!date.isAfter(today)) {
        latestDue = date;
      }
    }
    if (latestDue == null) return false;
    return lastDay == null || lastDay.isBefore(latestDue);
  }

  /// Formats a concise owner-facing renewal status message for [doc] on [now].
  static String renewalMessage(PetDocumentRecord doc, DateTime now) {
    final trimmed = doc.title.trim();
    final name = trimmed.isEmpty ? doc.category.label : trimmed;
    final days = doc.daysUntilExpiry(now);
    if (days == null) return '$name has no expiry date.';
    if (days < -1) return '$name expired ${-days} days ago.';
    if (days == -1) return '$name expired yesterday.';
    if (days == 0) return '$name expires today.';
    if (days == 1) return '$name expires tomorrow.';
    if (days <= reminderLeadDays.first) return '$name expires in $days days.';
    return '$name is valid for $days more days.';
  }
}
