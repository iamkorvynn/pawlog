/// Date, age, and human-friendly formatting helpers for PawLog.
abstract final class PawDateUtils {
  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _shortWeekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _weekdayInitials = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  /// Strips the time-of-day component using local calendar date fields.
  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Calendar-day difference (`to - from`), DST-safe via UTC midnight.
  static int daysBetween(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  /// Adds calendar [days] preserving midnight local time (DST-safe).
  static DateTime addDays(DateTime dt, int days) =>
      DateTime(dt.year, dt.month, dt.day + days);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Returns Monday of the week containing [dt].
  static DateTime startOfWeek(DateTime dt) {
    final d = dateOnly(dt);
    return addDays(d, -(d.weekday - DateTime.monday));
  }

  static String formatShortDate(DateTime dt) {
    return '${_shortMonths[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  static String formatMonthDay(DateTime dt) {
    return '${_shortMonths[dt.month - 1]} ${dt.day}';
  }

  static String formatWeekdayShort(DateTime dt) =>
      _shortWeekdays[dt.weekday - 1];

  static String formatWeekdayInitial(DateTime dt) =>
      _weekdayInitials[dt.weekday - 1];

  static String formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }

  /// Formats a relative due string from calendar day delta (`due - now`).
  static String formatRelativeDue(int daysDelta) {
    if (daysDelta == 0) return 'Due today';
    if (daysDelta == 1) return 'Tomorrow';
    if (daysDelta == -1) return '1 day overdue';
    if (daysDelta < -1) return '${-daysDelta} days overdue';
    if (daysDelta < 14) return 'In $daysDelta days';
    if (daysDelta < 60) {
      final weeks = (daysDelta / 7).round();
      return weeks == 1 ? 'In 1 week' : 'In $weeks weeks';
    }
    final months = (daysDelta / 30).round();
    return months <= 1 ? 'In 1 month' : 'In $months months';
  }

  /// Formats a past date relative to [now] (e.g. "Today", "Yesterday", "3d ago").
  static String formatRelativePast(DateTime dt, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = daysBetween(dt, reference);
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff > 1 && diff < 7) return '${diff}d ago';
    if (diff >= 7 && diff < 30) {
      final weeks = (diff / 7).floor();
      return '${weeks}w ago';
    }
    if (diff < 0) return formatShortDate(dt);
    return formatMonthDay(dt);
  }

  /// Computes a concise human-readable age from [dateOfBirth] to [now].
  static String formatAge(DateTime? dateOfBirth, {DateTime? now}) {
    if (dateOfBirth == null) return '—';
    final reference = dateOnly(now ?? DateTime.now());
    final dob = dateOnly(dateOfBirth);
    if (dob.isAfter(reference)) return '—';

    var years = reference.year - dob.year;
    var months = reference.month - dob.month;
    var days = reference.day - dob.day;

    if (days < 0) {
      months -= 1;
      final prevMonthEnd = DateTime(reference.year, reference.month, 0);
      days += prevMonthEnd.day;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }

    if (years >= 2) {
      return months > 0 ? '${years}y ${months}m' : '$years yrs';
    }
    if (years == 1) {
      return months > 0 ? '1y ${months}m' : '1 yr';
    }
    if (months >= 1) {
      return months == 1 ? '1 mo' : '$months mos';
    }
    if (days >= 14) {
      final weeks = days ~/ 7;
      return '$weeks wks';
    }
    if (days >= 7) {
      return '1 wk';
    }
    return days == 1 ? '1 day' : '$days days';
  }

  /// Greeting label based on local hour of day.
  static String greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// Parses an ISO-8601 date string strictly.
  static DateTime? tryParseIso(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw.trim());
  }
}
