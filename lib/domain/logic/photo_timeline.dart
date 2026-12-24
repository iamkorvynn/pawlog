import '../models/saved_filter.dart';
import 'date_utils.dart';

/// Pure grouping, milestone, age-formatting, and search helpers for pet photos.
abstract final class PhotoTimeline {
  /// Groups [photos] by `YYYY-MM` key sorted descending, with entries inside
  /// each month ordered newest-first (tie-breaking by descending id).
  static Map<String, List<PhotoEntryRecord>> groupByMonth(
    List<PhotoEntryRecord> photos,
  ) {
    if (photos.isEmpty) {
      return <String, List<PhotoEntryRecord>>{};
    }

    final buckets = <String, List<PhotoEntryRecord>>{};
    for (final photo in photos) {
      final key = _monthKey(photo.takenAt);
      buckets.putIfAbsent(key, () => <PhotoEntryRecord>[]).add(photo);
    }

    final sortedKeys = buckets.keys.toList()..sort((a, b) => b.compareTo(a));
    final grouped = <String, List<PhotoEntryRecord>>{};
    for (final key in sortedKeys) {
      final entries = buckets[key]!
        ..sort((a, b) {
          final dateCmp = b.takenAt.compareTo(a.takenAt);
          if (dateCmp != 0) return dateCmp;
          return b.id.compareTo(a.id);
        });
      grouped[key] = entries;
    }
    return grouped;
  }

  /// Returns photos with a non-empty trimmed milestone, sorted chronologically
  /// oldest-first (tie-breaking by ascending id).
  static List<PhotoEntryRecord> milestones(List<PhotoEntryRecord> photos) {
    final matches = [
      for (final photo in photos)
        if (photo.hasMilestone) photo,
    ];
    matches.sort((a, b) {
      final dateCmp = a.takenAt.compareTo(b.takenAt);
      if (dateCmp != 0) return dateCmp;
      return a.id.compareTo(b.id);
    });
    return matches;
  }

  /// Formats the pet's compact age when a photo was taken (e.g. `2y 3m`, `5m`,
  /// `12d`). Returns an empty string when [dateOfBirth] is `null` or after
  /// [takenAt].
  static String ageAtPhoto({
    required DateTime? dateOfBirth,
    required DateTime takenAt,
  }) {
    if (dateOfBirth == null) return '';
    final dob = PawDateUtils.dateOnly(dateOfBirth);
    final taken = PawDateUtils.dateOnly(takenAt);
    if (taken.isBefore(dob)) return '';

    var years = taken.year - dob.year;
    var months = taken.month - dob.month;
    var days = taken.day - dob.day;

    if (days < 0) {
      months -= 1;
      final prevMonthEnd = DateTime(taken.year, taken.month, 0);
      days += prevMonthEnd.day;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }

    if (years > 0 && months > 0) return '${years}y ${months}m';
    if (years > 0) return '${years}y';
    if (months > 0) return '${months}m';
    return '${days}d';
  }

  /// Returns the calendar-day span between the earliest and latest photos in
  /// [photos], or `0` when fewer than two photos exist.
  static int spanDays(List<PhotoEntryRecord> photos) {
    if (photos.length < 2) return 0;

    var earliest = photos.first.takenAt;
    var latest = photos.first.takenAt;
    for (var i = 1; i < photos.length; i++) {
      final current = photos[i].takenAt;
      if (current.isBefore(earliest)) earliest = current;
      if (current.isAfter(latest)) latest = current;
    }
    return PawDateUtils.daysBetween(earliest, latest);
  }

  /// Filters [photos] whose caption contains [query] (case-insensitive).
  /// Returns a shallow copy of all [photos] when [query] is blank.
  static List<PhotoEntryRecord> searchCaptions(
    List<PhotoEntryRecord> photos,
    String query,
  ) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return List<PhotoEntryRecord>.from(photos);
    }
    return [
      for (final photo in photos)
        if (photo.caption != null &&
            photo.caption!.toLowerCase().contains(needle))
          photo,
    ];
  }

  static String _monthKey(DateTime dt) {
    final year = dt.year.toString().padLeft(4, '0');
    final month = dt.month.toString().padLeft(2, '0');
    return '$year-$month';
  }
}
