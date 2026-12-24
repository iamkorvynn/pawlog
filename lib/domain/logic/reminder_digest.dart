import '../models/care_type.dart';
import '../models/due_status.dart';
import '../models/pet_records.dart';
import '../models/reminder_preferences.dart';
import 'date_utils.dart';
import 'quiet_hours.dart';

/// Immutable daily care digest snapshot aggregated from scheduled tasks.
class DigestSummary {
  const DigestSummary({
    required this.date,
    required this.overdueCount,
    required this.dueTodayCount,
    required this.upcomingCount,
    required this.petNames,
    required this.headline,
    required this.bodyLines,
  });

  final DateTime date;
  final int overdueCount;
  final int dueTodayCount;
  final int upcomingCount;
  final List<String> petNames;
  final String headline;
  final List<String> bodyLines;

  /// Whether at least one task is overdue or due today.
  bool get hasActionable => overdueCount > 0 || dueTodayCount > 0;

  /// Whether there are no overdue, due-today, or upcoming tasks.
  bool get isEmpty =>
      overdueCount == 0 && dueTodayCount == 0 && upcomingCount == 0;
}

/// Pure helpers for building daily reminder digests and scheduling delivery.
abstract final class ReminderDigest {
  static const int digestPriority = 1;
  static const int overduePriority = 2;

  /// Aggregates [tasks] for the calendar day of [date] into a [DigestSummary].
  ///
  /// Ignores archived pets, disabled schedules, and [DueStatus.none] tasks.
  static DigestSummary buildDigest({
    required List<ScheduledTask> tasks,
    required DateTime date,
  }) {
    final day = PawDateUtils.dateOnly(date);
    final overdueTasks = <ScheduledTask>[];
    final dueTodayTasks = <ScheduledTask>[];
    var upcomingCount = 0;
    final petNamesByKey = <String, String>{};

    for (final task in tasks) {
      if (task.pet.isArchived || !task.schedule.isEnabled) continue;
      if (task.status == DueStatus.none) continue;

      final trimmedName = task.pet.name.trim();
      if (trimmedName.isNotEmpty) {
        petNamesByKey.putIfAbsent(trimmedName.toLowerCase(), () => trimmedName);
      }

      switch (task.status) {
        case DueStatus.overdue:
          overdueTasks.add(task);
        case DueStatus.dueToday:
          dueTodayTasks.add(task);
        case DueStatus.upcoming:
          upcomingCount += 1;
        case DueStatus.none:
          break;
      }
    }

    overdueTasks.sort(_compareTasks);
    dueTodayTasks.sort(_compareTasks);

    final petNames = petNamesByKey.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    final overdueCount = overdueTasks.length;
    final dueTodayCount = dueTodayTasks.length;
    final headline = _buildHeadline(
      overdueCount: overdueCount,
      dueTodayCount: dueTodayCount,
      upcomingCount: upcomingCount,
    );

    final bodyLines = <String>[
      for (final task in overdueTasks)
        '${task.pet.name}: ${task.schedule.displayTitle} (${PawDateUtils.formatRelativeDue(task.daysDelta)})',
      for (final task in dueTodayTasks)
        '${task.pet.name}: ${task.schedule.displayTitle} (Due today)',
    ];

    if (bodyLines.isEmpty && upcomingCount > 0) {
      bodyLines.add(
        upcomingCount == 1
            ? '1 upcoming task scheduled.'
            : '$upcomingCount upcoming tasks scheduled.',
      );
    }

    return DigestSummary(
      date: day,
      overdueCount: overdueCount,
      dueTodayCount: dueTodayCount,
      upcomingCount: upcomingCount,
      petNames: petNames,
      headline: headline,
      bodyLines: bodyLines,
    );
  }

  /// Builds the daily digest item (if enabled and actionable) plus individual
  /// overdue reminder items respecting [prefs] flags and quiet hours.
  ///
  /// The digest item respects quiet hours. Overdue items are treated as urgent
  /// and bypass quiet hours. `prefs.documentAlertsEnabled` applies to document
  /// expiry reminders outside [ScheduledTask].
  static List<ReminderItem> digestItems({
    required List<ScheduledTask> tasks,
    required ReminderPreferences prefs,
    required DateTime date,
  }) {
    final items = <ReminderItem>[];
    final desired = _atTime(date, prefs.digestHour, prefs.digestMinute);

    if (prefs.digestEnabled) {
      final summary = buildDigest(tasks: tasks, date: date);
      if (summary.hasActionable) {
        final scheduledFor = QuietHours.adjustReminderTime(
          prefs: prefs,
          desired: desired,
        );
        final body = summary.bodyLines.isEmpty
            ? summary.headline
            : '${summary.headline}\n${summary.bodyLines.join('\n')}';
        items.add(
          ReminderItem(
            kind: ReminderKind.digest,
            petId: null,
            title: 'Daily care digest',
            body: body,
            scheduledFor: scheduledFor,
            priority: digestPriority,
          ),
        );
      }
    }

    if (prefs.overdueAlertsEnabled) {
      final overdueTasks = <ScheduledTask>[];
      for (final task in tasks) {
        if (task.pet.isArchived || !task.schedule.isEnabled) continue;
        if (task.status != DueStatus.overdue) continue;
        if (!prefs.vaccineAlertsEnabled &&
            task.schedule.careType == CareType.vaccine) {
          continue;
        }
        overdueTasks.add(task);
      }

      overdueTasks.sort(_compareTasks);

      final overdueScheduledFor = QuietHours.adjustReminderTime(
        prefs: prefs,
        desired: desired,
        isUrgent: true,
      );

      for (final task in overdueTasks) {
        items.add(
          ReminderItem(
            kind: ReminderKind.overdue,
            petId: task.pet.id,
            title: '${task.pet.name}: ${task.schedule.displayTitle}',
            body: PawDateUtils.formatRelativeDue(task.daysDelta),
            scheduledFor: overdueScheduledFor,
            priority: overduePriority,
          ),
        );
      }
    }

    return items;
  }

  /// Returns the next quiet-hours-adjusted digest timestamp strictly after [now].
  static DateTime nextDigestTime({
    required ReminderPreferences prefs,
    required DateTime now,
  }) {
    final todayCandidate = _atTime(now, prefs.digestHour, prefs.digestMinute);
    final todayAdjusted = QuietHours.adjustReminderTime(
      prefs: prefs,
      desired: todayCandidate,
    );
    if (todayAdjusted.isAfter(now)) {
      return todayAdjusted;
    }

    final tomorrowCandidate = _atTime(
      now,
      prefs.digestHour,
      prefs.digestMinute,
      dayOffset: 1,
    );
    return QuietHours.adjustReminderTime(
      prefs: prefs,
      desired: tomorrowCandidate,
    );
  }

  /// Returns whether a digest notification should be sent at [now].
  ///
  /// Requires digests to be enabled, at least one overdue or due-today task,
  /// no digest already sent on or after [now]'s calendar day, [now] outside
  /// quiet hours, and the effective scheduled digest time (including a digest
  /// deferred from the previous evening's quiet hours) to have been reached.
  static bool shouldSendDigest({
    required ReminderPreferences prefs,
    required List<ScheduledTask> tasks,
    required DateTime now,
    DateTime? lastSentAt,
  }) {
    if (!prefs.digestEnabled) return false;

    final summary = buildDigest(tasks: tasks, date: now);
    if (!summary.hasActionable) return false;

    if (lastSentAt != null) {
      final today = PawDateUtils.dateOnly(now);
      final lastDay = PawDateUtils.dateOnly(lastSentAt);
      if (!lastDay.isBefore(today)) return false;
    }

    if (QuietHours.isQuietTime(prefs: prefs, time: now)) return false;

    final yesterdayAdjusted = QuietHours.adjustReminderTime(
      prefs: prefs,
      desired: _atTime(now, prefs.digestHour, prefs.digestMinute, dayOffset: -1),
    );
    if (PawDateUtils.isSameDay(yesterdayAdjusted, now) &&
        !now.isBefore(yesterdayAdjusted)) {
      return true;
    }

    final todayAdjusted = QuietHours.adjustReminderTime(
      prefs: prefs,
      desired: _atTime(now, prefs.digestHour, prefs.digestMinute),
    );
    return !now.isBefore(todayAdjusted);
  }

  static String _buildHeadline({
    required int overdueCount,
    required int dueTodayCount,
    required int upcomingCount,
  }) {
    if (overdueCount == 0 && dueTodayCount == 0) {
      if (upcomingCount == 0) {
        return 'All caught up — no tasks scheduled.';
      }
      return 'All caught up today ($upcomingCount upcoming).';
    }

    final parts = <String>[];
    if (overdueCount > 0) parts.add('$overdueCount overdue');
    if (dueTodayCount > 0) parts.add('$dueTodayCount due today');
    return parts.join(', ');
  }

  static int _compareTasks(ScheduledTask a, ScheduledTask b) {
    final deltaCmp = a.daysDelta.compareTo(b.daysDelta);
    if (deltaCmp != 0) return deltaCmp;
    final petCmp =
        a.pet.name.toLowerCase().compareTo(b.pet.name.toLowerCase());
    if (petCmp != 0) return petCmp;
    final titleCmp = a.schedule.displayTitle
        .toLowerCase()
        .compareTo(b.schedule.displayTitle.toLowerCase());
    if (titleCmp != 0) return titleCmp;
    return a.schedule.id.compareTo(b.schedule.id);
  }

  static DateTime _atTime(
    DateTime base,
    int hour,
    int minute, {
    int dayOffset = 0,
  }) {
    return base.isUtc
        ? DateTime.utc(base.year, base.month, base.day + dayOffset, hour, minute)
        : DateTime(base.year, base.month, base.day + dayOffset, hour, minute);
  }
}
