import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawlog/data/pawlog_database.dart';
import 'package:pawlog/data/pawlog_repository.dart';
import 'package:pawlog/domain/models/app_preferences.dart';
import 'package:pawlog/domain/models/care_type.dart';
import 'package:pawlog/domain/models/pet_records.dart';
import 'package:pawlog/domain/models/species.dart';
import 'package:pawlog/main.dart';
import 'package:pawlog/screens/about_licences_screen.dart';
import 'package:pawlog/screens/add_edit_pet_screen.dart';
import 'package:pawlog/screens/app_shell.dart';
import 'package:pawlog/screens/onboarding_screen.dart';
import 'package:pawlog/screens/pet_detail_screen.dart';
import 'package:pawlog/screens/splash_screen.dart';
import 'package:pawlog/state/pawlog_controller.dart';
import 'package:pawlog/widgets/charts.dart';
import 'package:pawlog/widgets/phosphor_shim.dart';

Future<({PawLogDatabase db, PawLogRepository repo, PawLogController ctrl})>
    _createHarness(WidgetTester tester, {DateTime? now}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1.0;
  final clockNow = now ?? DateTime(2026, 12, 25, 10, 0);
  late PawLogDatabase db;
  late PawLogRepository repo;
  late PawLogController ctrl;
  await tester.runAsync(() async {
    db = PawLogDatabase.inMemory();
    repo = PawLogRepository(db, clock: () => clockNow);
    ctrl = PawLogController(repo, clock: () => clockNow);
    await ctrl.initialized;
  });
  return (db: db, repo: repo, ctrl: ctrl);
}

Future<void> _settleDb(WidgetTester tester) async {
  await tester
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _disposeHarness(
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

void main() {
  final now = DateTime(2026, 12, 25, 10, 0);

  testWidgets('Splash screen renders paw mark, wordmark, and tagline', (tester) async {
    final h = await _createHarness(tester, now: now);
    try {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(412, 915),
            disableAnimations: true,
          ),
          child: PawLogApp(
            controller: h.ctrl,
            home: const SplashScreen(autoAdvance: false),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Care, logged.'), findsOneWidget);
      expect(find.text('P'), findsOneWidget);
      expect(find.text('L'), findsOneWidget);
    } finally {
      await _disposeHarness(tester, h);
    }
  });

  testWidgets('Onboarding walks through 3 steps and persists flag', (tester) async {
    final h = await _createHarness(tester, now: now);
    try {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(412, 915),
            disableAnimations: true,
          ),
          child: PawLogApp(
            controller: h.ctrl,
            home: const OnboardingScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Meet your pets'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Never miss care'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Health, in one place'), findsOneWidget);

      await tester.tap(find.text('Get started'));
      await _settleDb(tester);

      final saved = await tester.runAsync(() => h.repo.getSettings());
      expect(saved!.onboardingCompleted, isTrue);
      expect(find.text('No pets yet'), findsOneWidget);
    } finally {
      await _disposeHarness(tester, h);
    }
  });

  testWidgets('Onboarding Skip goes straight to empty Home', (tester) async {
    final h = await _createHarness(tester, now: now);
    try {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(412, 915),
            disableAnimations: true,
          ),
          child: PawLogApp(
            controller: h.ctrl,
            home: const OnboardingScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Skip'));
      await _settleDb(tester);

      expect(find.text('No pets yet'), findsOneWidget);
      final saved = await tester.runAsync(() => h.repo.getSettings());
      expect(saved!.onboardingCompleted, isTrue);
    } finally {
      await _disposeHarness(tester, h);
    }
  });

  testWidgets('App starts completely empty with single-CTA empty states on all tabs', (tester) async {
    final h = await _createHarness(tester, now: now);
    try {
      await tester.runAsync(() => h.ctrl.completeOnboarding());
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(412, 915),
            disableAnimations: true,
          ),
          child: PawLogApp(controller: h.ctrl, home: const AppShell()),
        ),
      );
      await _settleDb(tester);

      expect(find.text('No pets yet'), findsOneWidget);
      expect(find.text('Add your first pet'), findsOneWidget);

      await tester.tap(find.text('Pets'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Add your first pet'), findsWidgets);

      await tester.tap(find.text('Today'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Nothing scheduled yet'), findsOneWidget);

      await tester.tap(find.text('History'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('No history yet'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Theme'), findsOneWidget);
    } finally {
      await _disposeHarness(tester, h);
    }
  });

  testWidgets('AddEditPetScreen validates inline errors and saves a pet', (tester) async {
    final h = await _createHarness(tester, now: now);
    try {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(412, 915),
            disableAnimations: true,
          ),
          child: PawLogApp(controller: h.ctrl, home: const AddEditPetScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final saveBtn = find.text('Save pet');
      tester.binding.focusManager.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(
        saveBtn,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(saveBtn);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(saveBtn);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Please enter a pet name.'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.widgetWithText(TextField, 'Pet name *'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Pet name *'),
        'Scout',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Weight (kg)'),
        '-5',
      );
      tester.binding.focusManager.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(
        saveBtn,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(saveBtn);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(saveBtn);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(
        find.text('Weight must be greater than 0.'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Weight must be greater than 0.'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.widgetWithText(TextField, 'Weight (kg)'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Weight (kg)'),
        '14.5',
      );
      tester.binding.focusManager.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(
        saveBtn,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(saveBtn);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(saveBtn);
      await _settleDb(tester);

      final pets = await tester.runAsync(() => h.repo.getAllPets());
      expect(pets!.length, 1);
      expect(pets.single.name, 'Scout');
      expect(pets.single.weightKg, 14.5);
    } finally {
      await _disposeHarness(tester, h);
    }
  });

  testWidgets('Home dashboard displays counters, urgent tasks, and weekly chart', (tester) async {
    final h = await _createHarness(tester, now: now);
    try {
      await tester.runAsync(() async {
        final petId = await h.repo.createPet(
          const PetDraft(name: 'Pepper', species: PetSpecies.cat, weightKg: 4.2),
        );
        await h.repo.createSchedule(
          CareScheduleDraft(
            petId: petId,
            careType: CareType.medication,
            label: 'Morning drop',
            intervalDays: 1,
            startDate: now,
            nextDueAt: DateTime(2026, 12, 23),
          ),
        );
        await h.repo.createSchedule(
          CareScheduleDraft(
            petId: petId,
            careType: CareType.feeding,
            label: 'Dinner',
            intervalDays: 1,
            startDate: now,
            nextDueAt: now,
          ),
        );
      });

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(412, 915),
            disableAnimations: true,
          ),
          child: PawLogApp(controller: h.ctrl, home: const AppShell()),
        ),
      );
      await _settleDb(tester);

      expect(find.text('Needs attention'), findsOneWidget);
      expect(find.text('Morning drop'), findsOneWidget);
      expect(find.text("Today's care"), findsOneWidget);
      expect(find.text('Dinner'), findsOneWidget);
      expect(find.byType(WeeklyCareBarChart), findsOneWidget);
    } finally {
      await _disposeHarness(tester, h);
    }
  });

  testWidgets('Today checklist completes task and supports Undo snackbar', (tester) async {
    final h = await _createHarness(tester, now: now);
    try {
      await tester.runAsync(() async {
        final petId = await h.repo.createPet(
          const PetDraft(name: 'Biscuit', species: PetSpecies.dog),
        );
        await h.repo.createSchedule(
          CareScheduleDraft(
            petId: petId,
            careType: CareType.walk,
            label: 'Evening walk',
            intervalDays: 1,
            startDate: now,
            nextDueAt: now,
          ),
        );
      });

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(412, 915),
            disableAnimations: true,
          ),
          child: PawLogApp(
            controller: h.ctrl,
            home: const AppShell(initialIndex: 2),
          ),
        ),
      );
      await _settleDb(tester);

      expect(find.text('Due today'), findsNWidgets(2));
      expect(find.text('Evening walk'), findsOneWidget);

      await tester.tap(
        find.bySemanticsLabel('Mark Evening walk complete for Biscuit'),
      );
      await tester.pump(const Duration(milliseconds: 250));
      await _settleDb(tester);

      expect(find.text('Walked Biscuit.'), findsOneWidget);
      expect(h.ctrl.logs.length, 1);

      await tester.tap(find.text('Undo'));
      await _settleDb(tester);
      expect(h.ctrl.logs, isEmpty);
    } finally {
      await _disposeHarness(tester, h);
    }
  });

  testWidgets('Today snooze/skip sheet skips task with undoable log', (tester) async {
    final h = await _createHarness(tester, now: now);
    try {
      await tester.runAsync(() async {
        final petId = await h.repo.createPet(
          const PetDraft(name: 'Clover', species: PetSpecies.smallPet),
        );
        await h.repo.createSchedule(
          CareScheduleDraft(
            petId: petId,
            careType: CareType.grooming,
            label: 'Brush coat',
            intervalDays: 7,
            startDate: now,
            nextDueAt: now,
          ),
        );
      });

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(412, 915),
            disableAnimations: true,
          ),
          child: PawLogApp(
            controller: h.ctrl,
            home: const AppShell(initialIndex: 2),
          ),
        ),
      );
      await _settleDb(tester);

      await tester.tap(find.byTooltip('Snooze or skip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('SNOOZE BY'), findsOneWidget);

      await tester.ensureVisible(find.text('Skip this occurrence'));
      await tester.tap(find.text('Skip this occurrence'));
      await _settleDb(tester);

      expect(h.ctrl.logs.length, 1);
      expect(h.ctrl.logs.single.wasSkipped, isTrue);
    } finally {
      await _disposeHarness(tester, h);
    }
  });

  testWidgets('Pets screen filters by search, species chip, and archived toggle', (tester) async {
    final h = await _createHarness(tester, now: now);
    try {
      await tester.runAsync(() async {
        await h.repo.createPet(
          const PetDraft(name: 'Charlie', species: PetSpecies.dog, breed: 'Beagle'),
        );
        await h.repo.createPet(
          const PetDraft(name: 'Pip', species: PetSpecies.bird, breed: 'Cockatiel'),
        );
        await h.repo.createPet(
          const PetDraft(
            name: 'Willow',
            species: PetSpecies.cat,
            isArchived: true,
          ),
        );
      });

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(412, 915),
            disableAnimations: true,
          ),
          child: PawLogApp(
            controller: h.ctrl,
            home: const AppShell(initialIndex: 1),
          ),
        ),
      );
      await _settleDb(tester);

      expect(find.text('Charlie'), findsOneWidget);
      expect(find.text('Pip'), findsOneWidget);
      expect(find.text('Willow'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Bird'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Pip'), findsOneWidget);
      expect(find.text('Charlie'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(
        find.widgetWithText(TextField, 'Search name, breed, microchip…'),
        'beagle',
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Charlie'), findsOneWidget);
      expect(find.text('Pip'), findsNothing);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.byTooltip('Show archived'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Willow'), findsOneWidget);
      expect(find.text('Charlie'), findsNothing);
    } finally {
      await _disposeHarness(tester, h);
    }
  });

  testWidgets('PetDetailScreen displays ring, weight chart, vet records, and timeline', (tester) async {
    final h = await _createHarness(tester, now: now);
    try {
      late int petId;
      await tester.runAsync(() async {
        petId = await h.repo.createPet(
          const PetDraft(name: 'Nova', species: PetSpecies.cat, weightKg: 4.0),
        );
        await h.repo.addWeightEntry(
          petId: petId,
          weightKg: 4.3,
          recordedAt: DateTime(2026, 12, 24),
        );
        await h.repo.createVetRecord(
          VetRecordDraft(
            petId: petId,
            title: 'Annual booster',
            date: DateTime(2026, 12, 1),
            nextDueDate: DateTime(2027, 12, 1),
            clinic: 'Bay Vet',
            isVaccine: true,
          ),
        );
      });

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(412, 915),
            disableAnimations: true,
          ),
          child: PawLogApp(
            controller: h.ctrl,
            home: PetDetailScreen(petId: petId),
          ),
        ),
      );
      await _settleDb(tester);

      expect(find.text('Nova'), findsWidgets);
      expect(find.text('On track'), findsOneWidget);
      expect(find.text('Care tools'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byType(WeightTrendLineChart),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(WeightTrendLineChart), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Annual booster'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Annual booster'), findsOneWidget);
    } finally {
      await _disposeHarness(tester, h);
    }
  });

  testWidgets('Settings switches theme, units, notifications, and validates bad import', (tester) async {
    final h = await _createHarness(tester, now: now);
    try {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(412, 915),
            disableAnimations: true,
          ),
          child: PawLogApp(
            controller: h.ctrl,
            home: const AppShell(initialIndex: 4),
          ),
        ),
      );
      await _settleDb(tester);

      await tester.tap(find.text('Dark'));
      await _settleDb(tester);
      expect(h.ctrl.preferences.themeMode, AppThemeChoice.dark);

      await tester.tap(find.text('Pounds (lb)'));
      await _settleDb(tester);
      expect(h.ctrl.preferences.weightUnit, WeightUnit.lb);

      await tester.tap(find.text('Reminder preference'));
      await _settleDb(tester);
      expect(h.ctrl.preferences.notificationsEnabled, isTrue);

      await tester.scrollUntilVisible(
        find.text('Import JSON backup'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Import JSON backup'));
      await _settleDb(tester);
      await tester.tap(find.text('Import JSON backup'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.enterText(
        find.byType(TextField).last,
        '{not valid json',
      );
      await tester.ensureVisible(find.text('Validate & import'));
      await tester.tap(find.text('Validate & import'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('Invalid JSON syntax'), findsOneWidget);
    } finally {
      await _disposeHarness(tester, h);
    }
  });

  testWidgets('AboutLicencesScreen renders bundled licence headings', (tester) async {
    final h = await _createHarness(tester, now: now);
    try {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(412, 915),
            disableAnimations: true,
          ),
          child: PawLogApp(
            controller: h.ctrl,
            home: const AboutLicencesScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Bricolage Grotesque'), findsOneWidget);
      expect(find.text('Public Sans'), findsOneWidget);
      expect(find.text('Phosphor Icons'), findsOneWidget);
    } finally {
      await _disposeHarness(tester, h);
    }
  });

  testWidgets('PhosphorIcon renders duotone two-layer stack cleanly', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: PhosphorIcon(PhosphorIconsDuotone.pawPrint, size: 32),
          ),
        ),
      ),
    );
    expect(find.byType(Icon), findsNWidgets(2));
  });

  testWidgets('History stats screen renders breakdown, streak, and undo in dark theme', (tester) async {
    final h = await _createHarness(tester, now: now);
    try {
      await tester.runAsync(() async {
        await h.repo.updateSettings(
          const UserPreferences(
            themeMode: AppThemeChoice.dark,
            onboardingCompleted: true,
          ),
        );
        final petId = await h.repo.createPet(
          const PetDraft(name: 'Comet', species: PetSpecies.dog, weightKg: 11.2),
        );
        final schedId = await h.repo.createSchedule(
          CareScheduleDraft(
            petId: petId,
            careType: CareType.feeding,
            label: 'Breakfast',
            intervalDays: 1,
            startDate: now,
            nextDueAt: now,
          ),
        );
        await h.repo.completeSchedule(scheduleId: schedId);
      });

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(412, 915),
            disableAnimations: true,
          ),
          child: PawLogApp(
            controller: h.ctrl,
            home: const AppShell(initialIndex: 3),
          ),
        ),
      );
      await _settleDb(tester);

      expect(find.text('History & stats'), findsOneWidget);
      expect(find.text('BY CARE TYPE'), findsOneWidget);
      expect(find.byType(WeeklyCareBarChart), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Breakfast'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Breakfast'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await _settleDb(tester);
      expect(h.ctrl.logs, isEmpty);
    } finally {
      await _disposeHarness(tester, h);
    }
  });
}
