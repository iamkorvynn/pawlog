import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/data/pawlog_database.dart' hide VetRecord;
import 'package:pawlog/data/pawlog_repository.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/reminder_preferences.dart';
import 'package:pawlog/domain/models/species.dart';
import 'package:pawlog/state/pawlog_controller.dart';

void main() {
  late PawLogDatabase db;
  late PawLogController controller;
  final now = DateTime(2026, 12, 26, 10);

  setUp(() async {
    db = PawLogDatabase.inMemory();
    controller = PawLogController(
      PawLogRepository(db, clock: () => now),
      clock: () => now,
    );
    await controller.initialized;
  });

  tearDown(() async {
    controller.dispose();
    await db.close();
  });

  Future<int> addPetWithSchedule() async {
    final petId = await controller.createPet(
      const PetDraft(name: 'Milo', species: PetSpecies.dog, weightKg: 10),
    );
    await controller.createSchedule(
      CareScheduleDraft(
        petId: petId,
        careType: CareType.feeding,
        intervalDays: 1,
        startDate: now.subtract(const Duration(days: 2)),
        nextDueAt: now.subtract(const Duration(days: 1)),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));
    return petId;
  }

  test('bulk complete advances schedules and reports results', () async {
    await addPetWithSchedule();
    final ids = controller.activeTasks.map((t) => t.schedule.id).toList();
    expect(ids, hasLength(1));
    final result = await controller.bulkCompleteSchedules(ids);
    expect(result.succeeded, ids);
    expect(result.failed, isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(controller.doneTodayCount, 1);
  });

  test('bulk snooze and skip handle unknown ids as failures', () async {
    await addPetWithSchedule();
    final snoozed =
        await controller.bulkSnoozeSchedules([9999], days: 2);
    expect(snoozed.failed, [9999]);
    final skipped = await controller.bulkSkipSchedules([9999]);
    expect(skipped.failed, [9999]);
  });

  test('reminder preferences persist through settings', () async {
    await controller.setReminderPreferences(
      const ReminderPreferences(
        digestEnabled: true,
        digestHour: 7,
        digestMinute: 30,
        quietHoursEnabled: true,
        quietStartHour: 23,
        quietEndHour: 6,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));
    final prefs = controller.reminderPreferences;
    expect(prefs.digestEnabled, isTrue);
    expect(prefs.digestHour, 7);
    expect(prefs.digestMinute, 30);
    expect(prefs.quietStartHour, 23);
    expect(prefs.quietEndHour, 6);
  });

  test('currency, budget, and accessibility preferences persist', () async {
    await controller.setCurrencyCode('USD');
    await controller.setMonthlyBudget(250);
    await controller.setReduceMotion(true);
    await controller.setLargeText(true);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(controller.preferences.currencyCode, 'USD');
    expect(controller.preferences.monthlyBudget, 250);
    expect(controller.preferences.reduceMotion, isTrue);
    expect(controller.preferences.largeText, isTrue);

    await controller.setMonthlyBudget(null);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(controller.preferences.monthlyBudget, isNull);
  });
}
