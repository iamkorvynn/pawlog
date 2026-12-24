import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/reminder_digest.dart';
import 'package:pawlog/domain/logic/reminder_validators.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/due_status.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/reminder_preferences.dart';
import 'package:pawlog/domain/models/species.dart';

void main() {
  final createdAt = DateTime(2026, 1, 1, 9, 0);
  final anchorDate = DateTime(2026, 12, 26, 10, 0);

  PetRecord makePet({
    required int id,
    required String name,
    bool isArchived = false,
  }) {
    return PetRecord(
      id: id,
      name: name,
      species: PetSpecies.dog,
      isArchived: isArchived,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }

  ScheduledTask makeTask({
    required int id,
    required PetRecord pet,
    required CareType careType,
    required DueStatus status,
    int? daysDelta,
    String? label,
    bool isEnabled = true,
  }) {
    final resolvedDelta = daysDelta ??
        (status == DueStatus.overdue
            ? -2
            : (status == DueStatus.dueToday ? 0 : 3));
    final due = DateTime(
      anchorDate.year,
      anchorDate.month,
      anchorDate.day + resolvedDelta,
    );
    final schedule = CareScheduleRecord(
      id: id,
      petId: pet.id,
      careType: careType,
      label: label,
      intervalDays: 7,
      startDate: createdAt,
      nextDueAt: due,
      isEnabled: isEnabled,
    );
    return ScheduledTask(
      pet: pet,
      schedule: schedule,
      status: status,
      daysDelta: resolvedDelta,
      effectiveDueDate: due,
      isSnoozed: false,
    );
  }

  final milo = makePet(id: 1, name: 'Milo');
  final luna = makePet(id: 2, name: 'Luna');
  final archived = makePet(id: 3, name: 'Ghost', isArchived: true);

  group('ReminderKind', () {
    test('exposes expected storage keys and labels', () {
      expect(ReminderKind.digest.storageKey, 'digest');
      expect(ReminderKind.overdue.storageKey, 'overdue');
      expect(ReminderKind.dueToday.storageKey, 'due_today');
      expect(ReminderKind.vaccine.storageKey, 'vaccine');
      expect(ReminderKind.document.storageKey, 'document');
      expect(ReminderKind.medication.storageKey, 'medication');

      expect(ReminderKind.digest.label, 'Daily digest');
      expect(ReminderKind.dueToday.label, 'Due today');
      expect(ReminderKind.medication.label, 'Medication');
    });

    test('tryParseStrict accepts exact storage keys only', () {
      expect(ReminderKind.tryParseStrict('digest'), ReminderKind.digest);
      expect(ReminderKind.tryParseStrict('overdue'), ReminderKind.overdue);
      expect(ReminderKind.tryParseStrict('due_today'), ReminderKind.dueToday);
      expect(ReminderKind.tryParseStrict('vaccine'), ReminderKind.vaccine);
      expect(ReminderKind.tryParseStrict('document'), ReminderKind.document);
      expect(
        ReminderKind.tryParseStrict('medication'),
        ReminderKind.medication,
      );

      expect(ReminderKind.tryParseStrict('dueToday'), isNull);
      expect(ReminderKind.tryParseStrict('DIGEST'), isNull);
      expect(ReminderKind.tryParseStrict(' overdue '), isNull);
      expect(ReminderKind.tryParseStrict('unknown'), isNull);
      expect(ReminderKind.tryParseStrict(null), isNull);
      expect(ReminderKind.tryParseStrict(123), isNull);
    });

    test('fromStorageKey parses tolerantly with digest fallback', () {
      expect(ReminderKind.fromStorageKey('due_today'), ReminderKind.dueToday);
      expect(ReminderKind.fromStorageKey('dueToday'), ReminderKind.dueToday);
      expect(ReminderKind.fromStorageKey('vaccine'), ReminderKind.vaccine);
      expect(ReminderKind.fromStorageKey('unknown'), ReminderKind.digest);
      expect(ReminderKind.fromStorageKey(null), ReminderKind.digest);
    });
  });

  group('ReminderPreferences', () {
    test('defaults to 08:00 digest, 22-7 quiet hours, and all alerts on', () {
      const prefs = ReminderPreferences();
      expect(prefs.digestEnabled, isTrue);
      expect(prefs.digestHour, 8);
      expect(prefs.digestMinute, 0);
      expect(prefs.quietHoursEnabled, isTrue);
      expect(prefs.quietStartHour, 22);
      expect(prefs.quietEndHour, 7);
      expect(prefs.overdueAlertsEnabled, isTrue);
      expect(prefs.vaccineAlertsEnabled, isTrue);
      expect(prefs.documentAlertsEnabled, isTrue);
      expect(prefs, ReminderPreferences.defaults);
    });

    test('copyWith updates only requested fields', () {
      const base = ReminderPreferences();
      final updated = base.copyWith(
        digestHour: 9,
        digestMinute: 30,
        quietHoursEnabled: false,
        vaccineAlertsEnabled: false,
      );
      expect(updated.digestHour, 9);
      expect(updated.digestMinute, 30);
      expect(updated.quietHoursEnabled, isFalse);
      expect(updated.vaccineAlertsEnabled, isFalse);
      expect(updated.digestEnabled, isTrue);
      expect(updated.quietStartHour, 22);
      expect(updated.quietEndHour, 7);
      expect(updated.overdueAlertsEnabled, isTrue);
      expect(updated.documentAlertsEnabled, isTrue);
    });

    test('toMap and fromMap round-trip custom preferences cleanly', () {
      const original = ReminderPreferences(
        digestEnabled: false,
        digestHour: 19,
        digestMinute: 45,
        quietHoursEnabled: false,
        quietStartHour: 23,
        quietEndHour: 6,
        overdueAlertsEnabled: false,
        vaccineAlertsEnabled: true,
        documentAlertsEnabled: false,
      );
      final decoded = ReminderPreferences.fromMap(original.toMap());
      expect(decoded, original);
      expect(decoded.hashCode, original.hashCode);
    });

    test('fromMap returns defaults for null or empty map', () {
      expect(ReminderPreferences.fromMap(null), ReminderPreferences.defaults);
      expect(
        ReminderPreferences.fromMap(const {}),
        ReminderPreferences.defaults,
      );
    });

    test('fromMap tolerates string and numeric encodings', () {
      final decoded = ReminderPreferences.fromMap({
        'digestEnabled': 'false',
        'digestHour': '7',
        'digestMinute': 15.0,
        'quietHoursEnabled': 0,
        'quietStartHour': '21',
        'quietEndHour': 6.0,
        'overdueAlertsEnabled': '1',
        'vaccineAlertsEnabled': 1,
        'documentAlertsEnabled': 'FALSE',
      });
      expect(decoded.digestEnabled, isFalse);
      expect(decoded.digestHour, 7);
      expect(decoded.digestMinute, 15);
      expect(decoded.quietHoursEnabled, isFalse);
      expect(decoded.quietStartHour, 21);
      expect(decoded.quietEndHour, 6);
      expect(decoded.overdueAlertsEnabled, isTrue);
      expect(decoded.vaccineAlertsEnabled, isTrue);
      expect(decoded.documentAlertsEnabled, isFalse);
    });

    test('fromMap falls back to defaults for out-of-range or bad values', () {
      final decoded = ReminderPreferences.fromMap({
        'digestEnabled': 'maybe',
        'digestHour': 24,
        'digestMinute': -1,
        'quietHoursEnabled': 2,
        'quietStartHour': 'noon',
        'quietEndHour': 9.5,
        'overdueAlertsEnabled': <String>[],
      });
      expect(decoded, ReminderPreferences.defaults);
    });
  });

  group('ReminderItem', () {
    test('stores immutable fields with default priority 0', () {
      final item = ReminderItem(
        kind: ReminderKind.document,
        petId: 7,
        title: 'Rabies Cert',
        body: 'Expires in 7 days.',
        scheduledFor: DateTime(2026, 12, 26, 8, 0),
      );
      expect(item.kind, ReminderKind.document);
      expect(item.petId, 7);
      expect(item.title, 'Rabies Cert');
      expect(item.body, 'Expires in 7 days.');
      expect(item.scheduledFor, DateTime(2026, 12, 26, 8, 0));
      expect(item.priority, 0);
    });

    test('supports value equality and hashCode', () {
      final a = ReminderItem(
        kind: ReminderKind.digest,
        title: 'Digest',
        body: '1 due today',
        scheduledFor: DateTime(2026, 12, 26, 8, 0),
        priority: 1,
      );
      final b = ReminderItem(
        kind: ReminderKind.digest,
        title: 'Digest',
        body: '1 due today',
        scheduledFor: DateTime(2026, 12, 26, 8, 0),
        priority: 1,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });

  group('ReminderValidators', () {
    test('validateHour accepts 0..23', () {
      expect(ReminderValidators.validateHour(0), isNull);
      expect(ReminderValidators.validateHour(12), isNull);
      expect(ReminderValidators.validateHour(23), isNull);
    });

    test('validateHour rejects null and out-of-range values', () {
      expect(ReminderValidators.validateHour(null), isNotNull);
      expect(ReminderValidators.validateHour(-1), isNotNull);
      expect(ReminderValidators.validateHour(24), isNotNull);
    });

    test('validateMinute accepts 0..59', () {
      expect(ReminderValidators.validateMinute(0), isNull);
      expect(ReminderValidators.validateMinute(30), isNull);
      expect(ReminderValidators.validateMinute(59), isNull);
    });

    test('validateMinute rejects null and out-of-range values', () {
      expect(ReminderValidators.validateMinute(null), isNotNull);
      expect(ReminderValidators.validateMinute(-1), isNotNull);
      expect(ReminderValidators.validateMinute(60), isNotNull);
    });

    test('validateQuietWindow accepts overnight and same-day windows', () {
      expect(ReminderValidators.validateQuietWindow(22, 7), isNull);
      expect(ReminderValidators.validateQuietWindow(13, 15), isNull);
      expect(ReminderValidators.validateQuietWindow(22, 0), isNull);
    });

    test('validateQuietWindow rejects equal or invalid hours', () {
      expect(ReminderValidators.validateQuietWindow(8, 8), isNotNull);
      expect(ReminderValidators.validateQuietWindow(0, 0), isNotNull);
      expect(ReminderValidators.validateQuietWindow(null, 7), isNotNull);
      expect(ReminderValidators.validateQuietWindow(22, null), isNotNull);
      expect(ReminderValidators.validateQuietWindow(-1, 7), isNotNull);
      expect(ReminderValidators.validateQuietWindow(22, 24), isNotNull);
    });
  });

  group('ReminderDigest.buildDigest', () {
    test('handles empty task list', () {
      final summary = ReminderDigest.buildDigest(
        tasks: const [],
        date: anchorDate,
      );
      expect(summary.date, DateTime(2026, 12, 26));
      expect(summary.overdueCount, 0);
      expect(summary.dueTodayCount, 0);
      expect(summary.upcomingCount, 0);
      expect(summary.petNames, isEmpty);
      expect(summary.bodyLines, isEmpty);
      expect(summary.isEmpty, isTrue);
      expect(summary.hasActionable, isFalse);
      expect(summary.headline, 'All caught up — no tasks scheduled.');
    });

    test('ignores archived pets, disabled schedules, and unscheduled tasks', () {
      final summary = ReminderDigest.buildDigest(
        tasks: [
          makeTask(
            id: 1,
            pet: archived,
            careType: CareType.feeding,
            status: DueStatus.overdue,
          ),
          makeTask(
            id: 2,
            pet: milo,
            careType: CareType.walk,
            status: DueStatus.dueToday,
            isEnabled: false,
          ),
          makeTask(
            id: 3,
            pet: luna,
            careType: CareType.grooming,
            status: DueStatus.none,
          ),
        ],
        date: anchorDate,
      );
      expect(summary.isEmpty, isTrue);
      expect(summary.petNames, isEmpty);
    });

    test('counts statuses and sorts unique pet names', () {
      final summary = ReminderDigest.buildDigest(
        tasks: [
          makeTask(
            id: 1,
            pet: milo,
            careType: CareType.walk,
            status: DueStatus.overdue,
            daysDelta: -1,
          ),
          makeTask(
            id: 2,
            pet: luna,
            careType: CareType.vaccine,
            status: DueStatus.overdue,
            daysDelta: -4,
          ),
          makeTask(
            id: 3,
            pet: milo,
            careType: CareType.feeding,
            status: DueStatus.dueToday,
          ),
          makeTask(
            id: 4,
            pet: luna,
            careType: CareType.grooming,
            status: DueStatus.upcoming,
            daysDelta: 5,
          ),
        ],
        date: anchorDate,
      );
      expect(summary.overdueCount, 2);
      expect(summary.dueTodayCount, 1);
      expect(summary.upcomingCount, 1);
      expect(summary.petNames, ['Luna', 'Milo']);
      expect(summary.headline, '2 overdue, 1 due today');
      expect(summary.hasActionable, isTrue);
    });

    test('orders bodyLines with most overdue first then due today', () {
      final summary = ReminderDigest.buildDigest(
        tasks: [
          makeTask(
            id: 1,
            pet: milo,
            careType: CareType.feeding,
            status: DueStatus.dueToday,
            label: 'Breakfast',
          ),
          makeTask(
            id: 2,
            pet: milo,
            careType: CareType.walk,
            status: DueStatus.overdue,
            daysDelta: -1,
          ),
          makeTask(
            id: 3,
            pet: luna,
            careType: CareType.vaccine,
            status: DueStatus.overdue,
            daysDelta: -5,
            label: 'Rabies booster',
          ),
        ],
        date: anchorDate,
      );
      expect(summary.bodyLines, [
        'Luna: Rabies booster (5 days overdue)',
        'Milo: Walk (1 day overdue)',
        'Milo: Breakfast (Due today)',
      ]);
    });

    test('formats upcoming-only digest summary', () {
      final summary = ReminderDigest.buildDigest(
        tasks: [
          makeTask(
            id: 1,
            pet: milo,
            careType: CareType.grooming,
            status: DueStatus.upcoming,
            daysDelta: 4,
          ),
        ],
        date: anchorDate,
      );
      expect(summary.headline, 'All caught up today (1 upcoming).');
      expect(summary.bodyLines, ['1 upcoming task scheduled.']);
      expect(summary.hasActionable, isFalse);
    });

    test('formats plural upcoming-only digest summary', () {
      final summary = ReminderDigest.buildDigest(
        tasks: [
          makeTask(
            id: 1,
            pet: milo,
            careType: CareType.grooming,
            status: DueStatus.upcoming,
          ),
          makeTask(
            id: 2,
            pet: luna,
            careType: CareType.vet,
            status: DueStatus.upcoming,
          ),
        ],
        date: anchorDate,
      );
      expect(summary.headline, 'All caught up today (2 upcoming).');
      expect(summary.bodyLines, ['2 upcoming tasks scheduled.']);
    });
  });

  group('ReminderDigest.digestItems', () {
    test('returns empty list when there are no tasks', () {
      expect(
        ReminderDigest.digestItems(
          tasks: const [],
          prefs: const ReminderPreferences(),
          date: anchorDate,
        ),
        isEmpty,
      );
    });

    test('emits one digest item plus sorted overdue items', () {
      final items = ReminderDigest.digestItems(
        tasks: [
          makeTask(
            id: 1,
            pet: milo,
            careType: CareType.walk,
            status: DueStatus.overdue,
            daysDelta: -1,
          ),
          makeTask(
            id: 2,
            pet: luna,
            careType: CareType.medication,
            status: DueStatus.overdue,
            daysDelta: -3,
            label: 'Heartworm',
          ),
          makeTask(
            id: 3,
            pet: milo,
            careType: CareType.feeding,
            status: DueStatus.dueToday,
          ),
        ],
        prefs: const ReminderPreferences(),
        date: anchorDate,
      );

      expect(items.length, 3);
      expect(items[0].kind, ReminderKind.digest);
      expect(items[0].petId, isNull);
      expect(items[0].priority, ReminderDigest.digestPriority);
      expect(items[0].scheduledFor, DateTime(2026, 12, 26, 8, 0));

      expect(items[1].kind, ReminderKind.overdue);
      expect(items[1].petId, luna.id);
      expect(items[1].title, 'Luna: Heartworm');
      expect(items[1].body, '3 days overdue');
      expect(items[1].priority, ReminderDigest.overduePriority);

      expect(items[2].kind, ReminderKind.overdue);
      expect(items[2].petId, milo.id);
      expect(items[2].title, 'Milo: Walk');
      expect(items[2].body, '1 day overdue');
    });

    test('omits digest item when digestEnabled is false', () {
      final items = ReminderDigest.digestItems(
        tasks: [
          makeTask(
            id: 1,
            pet: milo,
            careType: CareType.walk,
            status: DueStatus.overdue,
          ),
        ],
        prefs: const ReminderPreferences(digestEnabled: false),
        date: anchorDate,
      );
      expect(items.length, 1);
      expect(items.single.kind, ReminderKind.overdue);
    });

    test('omits overdue items when overdueAlertsEnabled is false', () {
      final items = ReminderDigest.digestItems(
        tasks: [
          makeTask(
            id: 1,
            pet: milo,
            careType: CareType.walk,
            status: DueStatus.overdue,
          ),
        ],
        prefs: const ReminderPreferences(overdueAlertsEnabled: false),
        date: anchorDate,
      );
      expect(items.length, 1);
      expect(items.single.kind, ReminderKind.digest);
    });

    test('suppresses overdue vaccine items when vaccineAlertsEnabled is false',
        () {
      final items = ReminderDigest.digestItems(
        tasks: [
          makeTask(
            id: 1,
            pet: luna,
            careType: CareType.vaccine,
            status: DueStatus.overdue,
          ),
          makeTask(
            id: 2,
            pet: milo,
            careType: CareType.walk,
            status: DueStatus.overdue,
          ),
        ],
        prefs: const ReminderPreferences(vaccineAlertsEnabled: false),
        date: anchorDate,
      );
      expect(items.length, 2);
      expect(items[0].kind, ReminderKind.digest);
      expect(items[1].kind, ReminderKind.overdue);
      expect(items[1].petId, milo.id);
    });

    test('delays digest out of quiet hours while overdue bypasses quiet hours',
        () {
      const prefs = ReminderPreferences(
        digestHour: 23,
        digestMinute: 0,
        quietHoursEnabled: true,
        quietStartHour: 22,
        quietEndHour: 7,
      );
      final items = ReminderDigest.digestItems(
        tasks: [
          makeTask(
            id: 1,
            pet: milo,
            careType: CareType.walk,
            status: DueStatus.overdue,
          ),
        ],
        prefs: prefs,
        date: anchorDate,
      );
      expect(items.length, 2);
      expect(items[0].kind, ReminderKind.digest);
      expect(items[0].scheduledFor, DateTime(2026, 12, 27, 7, 0));
      expect(items[1].kind, ReminderKind.overdue);
      expect(items[1].scheduledFor, DateTime(2026, 12, 26, 23, 0));
    });
  });

  group('ReminderDigest.nextDigestTime', () {
    test('returns today digest time when still in the future', () {
      expect(
        ReminderDigest.nextDigestTime(
          prefs: const ReminderPreferences(),
          now: DateTime(2026, 12, 26, 7, 30),
        ),
        DateTime(2026, 12, 26, 8, 0),
      );
    });

    test('rolls to tomorrow when now equals digest time', () {
      expect(
        ReminderDigest.nextDigestTime(
          prefs: const ReminderPreferences(),
          now: DateTime(2026, 12, 26, 8, 0),
        ),
        DateTime(2026, 12, 27, 8, 0),
      );
    });

    test('rolls to tomorrow across year boundary', () {
      expect(
        ReminderDigest.nextDigestTime(
          prefs: const ReminderPreferences(),
          now: DateTime(2026, 12, 31, 15, 0),
        ),
        DateTime(2027, 1, 1, 8, 0),
      );
    });

    test('pushes morning quiet digest to quiet end on same day', () {
      const prefs = ReminderPreferences(
        digestHour: 6,
        digestMinute: 30,
        quietStartHour: 22,
        quietEndHour: 7,
      );
      expect(
        ReminderDigest.nextDigestTime(
          prefs: prefs,
          now: DateTime(2026, 12, 26, 6, 45),
        ),
        DateTime(2026, 12, 26, 7, 0),
      );
    });

    test('pushes evening quiet digest to quiet end next morning', () {
      const prefs = ReminderPreferences(
        digestHour: 23,
        digestMinute: 0,
        quietStartHour: 22,
        quietEndHour: 7,
      );
      expect(
        ReminderDigest.nextDigestTime(
          prefs: prefs,
          now: DateTime(2026, 12, 26, 12, 0),
        ),
        DateTime(2026, 12, 27, 7, 0),
      );
    });

    test('preserves UTC timezone flag', () {
      final next = ReminderDigest.nextDigestTime(
        prefs: const ReminderPreferences(),
        now: DateTime.utc(2026, 12, 26, 6, 0),
      );
      expect(next.isUtc, isTrue);
      expect(next, DateTime.utc(2026, 12, 26, 8, 0));
    });
  });

  group('ReminderDigest.shouldSendDigest', () {
    final actionableTasks = [
      makeTask(
        id: 1,
        pet: milo,
        careType: CareType.feeding,
        status: DueStatus.dueToday,
      ),
    ];

    test('returns false when digestEnabled is false', () {
      expect(
        ReminderDigest.shouldSendDigest(
          prefs: const ReminderPreferences(digestEnabled: false),
          tasks: actionableTasks,
          now: DateTime(2026, 12, 26, 9, 0),
        ),
        isFalse,
      );
    });

    test('returns false when no tasks are actionable', () {
      expect(
        ReminderDigest.shouldSendDigest(
          prefs: const ReminderPreferences(),
          tasks: [
            makeTask(
              id: 1,
              pet: milo,
              careType: CareType.grooming,
              status: DueStatus.upcoming,
            ),
          ],
          now: DateTime(2026, 12, 26, 9, 0),
        ),
        isFalse,
      );
    });

    test('returns false when already sent today', () {
      expect(
        ReminderDigest.shouldSendDigest(
          prefs: const ReminderPreferences(),
          tasks: actionableTasks,
          now: DateTime(2026, 12, 26, 12, 0),
          lastSentAt: DateTime(2026, 12, 26, 8, 1),
        ),
        isFalse,
      );
    });

    test('returns false during quiet hours', () {
      expect(
        ReminderDigest.shouldSendDigest(
          prefs: const ReminderPreferences(digestHour: 23, digestMinute: 0),
          tasks: actionableTasks,
          now: DateTime(2026, 12, 26, 23, 30),
        ),
        isFalse,
      );
    });

    test('returns false before digest time and true at digest time', () {
      expect(
        ReminderDigest.shouldSendDigest(
          prefs: const ReminderPreferences(),
          tasks: actionableTasks,
          now: DateTime(2026, 12, 26, 7, 59),
          lastSentAt: DateTime(2026, 12, 25, 8, 0),
        ),
        isFalse,
      );
      expect(
        ReminderDigest.shouldSendDigest(
          prefs: const ReminderPreferences(),
          tasks: actionableTasks,
          now: DateTime(2026, 12, 26, 8, 0),
          lastSentAt: DateTime(2026, 12, 25, 8, 0),
        ),
        isTrue,
      );
    });

    test('triggers deferred evening digest once quiet hours end next morning',
        () {
      const prefs = ReminderPreferences(
        digestHour: 23,
        digestMinute: 0,
        quietStartHour: 22,
        quietEndHour: 7,
      );
      expect(
        ReminderDigest.shouldSendDigest(
          prefs: prefs,
          tasks: actionableTasks,
          now: DateTime(2026, 12, 27, 7, 0),
          lastSentAt: DateTime(2026, 12, 26, 7, 0),
        ),
        isTrue,
      );
    });
  });
}
