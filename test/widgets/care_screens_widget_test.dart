import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawlog/data/pawlog_database.dart' hide VetRecord;
import 'package:pawlog/data/pawlog_repository.dart';
import 'package:pawlog/domain/models/feeding.dart';
import 'package:pawlog/domain/models/species.dart';
import 'package:pawlog/domain/models/walk.dart';
import 'package:pawlog/main.dart';
import 'package:pawlog/screens/documents_screen.dart';
import 'package:pawlog/screens/export_screen.dart';
import 'package:pawlog/screens/feeding_screen.dart';
import 'package:pawlog/screens/grooming_screen.dart';
import 'package:pawlog/screens/health_screen.dart';
import 'package:pawlog/screens/training_screen.dart';
import 'package:pawlog/screens/vaccination_screen.dart';
import 'package:pawlog/screens/vet_screen.dart';
import 'package:pawlog/screens/walk_screen.dart';
import 'package:pawlog/screens/weight_goal_screen.dart';
import 'package:pawlog/state/pawlog_controller.dart';

void main() {
  late PawLogDatabase db;
  late PawLogController ctrl;
  late int petId;
  final now = DateTime(2026, 12, 26, 10);

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(412, 915),
          disableAnimations: true,
        ),
        child: PawLogApp(controller: ctrl, home: screen),
      ),
    );
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = PawLogDatabase.inMemory();
    ctrl = PawLogController(
      PawLogRepository(db, clock: () => now),
      clock: () => now,
    );
    await ctrl.initialized;
    petId = await ctrl.createPet(
      const PetDraft(name: 'Milo', species: PetSpecies.dog, weightKg: 10),
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));
  });

  tearDown(() async {
    ctrl.dispose();
    await db.close();
  });

  testWidgets('feeding and walk screens show empty states then entries',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpScreen(tester, FeedingScreen(petId: petId));
    expect(find.textContaining('meal'), findsWidgets);

    await tester.runAsync(() async {
      await ctrl.logMeal(
        MealLogRecord(
          id: 0,
          petId: petId,
          fedAt: now,
          foodName: 'Kibble',
          grams: 120,
          mealType: MealType.breakfast,
        ),
      );
      await ctrl.logWalk(
        WalkLogRecord(
          id: 0,
          petId: petId,
          startedAt: now,
          durationMinutes: 30,
          distanceKm: 2.5,
          intensity: WalkIntensity.moderate,
        ),
      );
    });

    await pumpScreen(tester, FeedingScreen(petId: petId));
    expect(find.textContaining('Kibble'), findsWidgets);

    await pumpScreen(tester, WalkScreen(petId: petId));
    expect(find.textContaining('2.5'), findsWidgets);
  });

  testWidgets('vaccination, weight, grooming, vet screens render',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpScreen(tester, VaccinationScreen(petId: petId));
    expect(find.textContaining('vaccin'), findsWidgets);

    await pumpScreen(tester, WeightGoalScreen(petId: petId));
    expect(find.textContaining('weight'), findsWidgets);

    await pumpScreen(tester, GroomingScreen(petId: petId));
    expect(find.textContaining('groom'), findsWidgets);

    await pumpScreen(tester, VetScreen(petId: petId));
    expect(find.textContaining('vet'), findsWidgets);
  });

  testWidgets('health, training, documents, export screens render',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpScreen(tester, HealthScreen(petId: petId));
    expect(find.textContaining('symptom'), findsWidgets);

    await pumpScreen(tester, TrainingScreen(petId: petId));
    expect(find.textContaining('training'), findsWidgets);

    await pumpScreen(tester, DocumentsScreen(petId: petId));
    expect(find.textContaining('document'), findsWidgets);

    await pumpScreen(tester, const ExportScreen());
    await tester.scrollUntilVisible(
      find.text('CSV export files'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('CSV'), findsWidgets);
  });
}
