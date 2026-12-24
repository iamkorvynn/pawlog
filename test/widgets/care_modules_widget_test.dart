import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawlog/data/pawlog_database.dart';
import 'package:pawlog/data/pawlog_repository.dart';
import 'package:pawlog/domain/models/medication.dart';
import 'package:pawlog/domain/models/species.dart';
import 'package:pawlog/main.dart';
import 'package:pawlog/screens/care_hub_screen.dart';
import 'package:pawlog/screens/deep_stats_screen.dart';
import 'package:pawlog/screens/household_screen.dart';
import 'package:pawlog/screens/medication_screen.dart';
import 'package:pawlog/screens/reminders_screen.dart';
import 'package:pawlog/screens/settings_screen.dart';
import 'package:pawlog/state/pawlog_controller.dart';

Future<({PawLogDatabase db, PawLogRepository repo, PawLogController ctrl})>
    _harness(WidgetTester tester) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1.0;
  final now = DateTime(2026, 12, 26, 10);
  late PawLogDatabase db;
  late PawLogRepository repo;
  late PawLogController ctrl;
  await tester.runAsync(() async {
    db = PawLogDatabase.inMemory();
    repo = PawLogRepository(db, clock: () => now);
    ctrl = PawLogController(repo, clock: () => now);
    await ctrl.initialized;
  });
  return (db: db, repo: repo, ctrl: ctrl);
}

Future<void> _settle(WidgetTester tester) async {
  await tester
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _dispose(
  WidgetTester tester,
  ({PawLogDatabase db, PawLogRepository repo, PawLogController ctrl}) h,
) async {
  h.ctrl.dispose();
  await tester.pump(const Duration(milliseconds: 10));
  await tester.runAsync(() async {
    await h.db.close().timeout(const Duration(seconds: 2), onTimeout: () {});
  });
  tester.view.resetPhysicalSize();
  tester.view.resetDevicePixelRatio();
}

Widget _app(PawLogController ctrl, Widget home) {
  return MediaQuery(
    data: const MediaQueryData(
      size: Size(412, 915),
      disableAnimations: true,
    ),
    child: PawLogApp(controller: ctrl, home: home),
  );
}

void main() {
  testWidgets('care hub starts empty with household modules visible',
      (tester) async {
    final h = await _harness(tester);
    try {
      await tester.pumpWidget(_app(h.ctrl, const CareHubScreen()));
      await _settle(tester);
      expect(find.text('Add a pet to unlock care tools'), findsOneWidget);
      expect(find.text('Household dashboard'), findsOneWidget);
      expect(find.text('Reminder digest'), findsOneWidget);
    } finally {
      await _dispose(tester, h);
    }
  });

  testWidgets('care hub lists per-pet modules after adding a pet',
      (tester) async {
    final h = await _harness(tester);
    try {
      await tester.runAsync(() async {
        await h.ctrl.createPet(
          const PetDraft(name: 'Milo', species: PetSpecies.dog, weightKg: 10),
        );
      });
      await tester.pumpWidget(_app(h.ctrl, const CareHubScreen()));
      await _settle(tester);
      expect(find.text('Medication'), findsOneWidget);
      expect(find.text('Vaccinations'), findsOneWidget);
      expect(find.text('Feeding'), findsOneWidget);
      expect(find.text('Milo'), findsWidgets);
    } finally {
      await _dispose(tester, h);
    }
  });

  testWidgets('medication screen shows empty state then plan and dose',
      (tester) async {
    final h = await _harness(tester);
    try {
      late int petId;
      await tester.runAsync(() async {
        petId = await h.ctrl.createPet(
          const PetDraft(name: 'Milo', species: PetSpecies.dog, weightKg: 10),
        );
      });
      await tester
          .pumpWidget(_app(h.ctrl, MedicationScreen(petId: petId)));
      await _settle(tester);
      expect(find.text('No medication plans yet'), findsOneWidget);

      await tester.runAsync(() async {
        final planId = await h.ctrl.createMedicationPlan(
          MedicationPlanRecord(
            id: 0,
            petId: petId,
            name: 'Apoquel',
            doseMgPerKg: 0.5,
            frequencyHours: 24,
            startDate: DateTime(2026, 12, 26),
            createdAt: DateTime(2026, 12, 26),
            updatedAt: DateTime(2026, 12, 26),
          ),
        );
        await h.ctrl.logMedicationDose(
          MedicationDoseRecord(
            id: 0,
            planId: planId,
            petId: petId,
            givenAt: DateTime(2026, 12, 26, 9),
            doseMg: 5,
          ),
        );
      });
      await _settle(tester);
      expect(find.text('Apoquel'), findsWidgets);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('Log dose'), findsOneWidget);
    } finally {
      await _dispose(tester, h);
    }
  });

  testWidgets('household, reminders, and deep stats render empty states',
      (tester) async {
    final h = await _harness(tester);
    try {
      await tester.pumpWidget(_app(h.ctrl, const HouseholdScreen()));
      await _settle(tester);
      expect(find.textContaining('No pets'), findsWidgets);

      await tester.pumpWidget(_app(h.ctrl, const RemindersScreen()));
      await _settle(tester);
      expect(find.textContaining('digest'), findsWidgets);

      await tester.pumpWidget(_app(h.ctrl, const DeepStatsScreen()));
      await _settle(tester);
      expect(find.textContaining('Adherence'), findsWidgets);
    } finally {
      await _dispose(tester, h);
    }
  });

  testWidgets('settings accessibility toggles persist to controller',
      (tester) async {
    final h = await _harness(tester);
    try {
      await tester.pumpWidget(_app(h.ctrl, const SettingsScreen()));
      await _settle(tester);
      await tester.scrollUntilVisible(find.text('Reduce motion'), 200);
      await _settle(tester);
      expect(find.text('Reduce motion'), findsOneWidget);
      expect(find.text('Large text'), findsOneWidget);
      expect(h.ctrl.preferences.reduceMotion, isFalse);
      await tester.tap(find.text('Reduce motion'));
      await _settle(tester);
      expect(h.ctrl.preferences.reduceMotion, isTrue);
      await tester.tap(find.text('Large text'));
      await _settle(tester);
      expect(h.ctrl.preferences.largeText, isTrue);
    } finally {
      await _dispose(tester, h);
    }
  });
}
