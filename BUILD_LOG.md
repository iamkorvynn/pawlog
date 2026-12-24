# PawLog Build Log

Build date: 2026-12-25  
Stack: Flutter 3.50.4 / Dart 3.14.4, `material_ui ^1.1.0`, Drift `^2.22.0` + `sqlite3_flutter_libs`, `image_picker`.

## Summary of what was built

1. **Domain layer (`lib/domain/`)**
   - Models: `PetSpecies`, `PetSex`, `CareType` (feeding, walk, grooming, medication, vet, vaccine, flea/tick), `DueStatus`, `AppThemeChoice`, `WeightUnit` (kg/lb exact conversions & formatting), `PetRecord`, `CareScheduleRecord`, `CareLogRecord`, `WeightEntryRecord`, `VetRecord`, `UserPreferences`, `ScheduledTask`, `PetWithSummary`.
   - Logic: `PawDateUtils` (DST-safe calendar deltas, age calculation, relative due/past strings, greetings), `PawValidators`, `ScheduleCalculator` (due status honoring snooze, skip policy advancing `nextDueAt` and recording an undoable `wasSkipped = true` log, streak, per-pet summary & care completion ratio), `PetQueryEngine` (search, species filter, archived toggle, sort), `StatsCalculator` (counts, streaks, 7-day rolling series, per-type breakdown), `WeightTrends`, and `BackupSerializer` (versioned JSON export/import with strict schema and foreign-key validation).

2. **Data & state layer (`lib/data/`, `lib/state/`)**
   - `PawLogDatabase` (Drift/SQLite with `PRAGMA foreign_keys = ON`, cascade deletes on pets, `SET NULL` on schedule deletion, indexes on hot columns, empty on creation with singleton `AppSettings` row).
   - Generated `lib/data/pawlog_database.g.dart` via `dart run build_runner build --delete-conflicting-outputs`.
   - `PawLogRepository` with reactive streams and transactional `completeSchedule`, `skipSchedule`, `snoozeSchedule`, `undoCareLog`, weight add/delete with automatic latest-weight sync to `Pets.weightKg`, vet/vaccine CRUD, single-pet snapshot/restore, JSON export/import (atomic replace), and clear-all.
   - `PawLogController` (`ChangeNotifier`) + `PawLogScope` (`InheritedNotifier`) subscribing to all 6 Drift streams.

3. **Theme, icons, animations & widgets (`lib/theme/`, `lib/widgets/`)**
   - Locked palette from `DESIGN.md` §2 (`PawColors`) and Material 3 light/dark `PawTheme` with Bricolage Grotesque + Public Sans.
   - Flutter 3.50-compatible Phosphor shim (`lib/widgets/phosphor_shim.dart`) using exact codepoints verified against the bundled TTFs (`Phosphor.ttf`, `Phosphor-Bold.ttf`, `Phosphor-Fill.ttf`, `Phosphor-Duotone.ttf`), plus semantic mapping in `lib/widgets/paw_icons.dart`.
   - Animated primitives (`PawPageRoute`, `FadeSlideEntrance`, `AnimatedCounter`, `AnimatedProgressRing`, `BouncyPress`, `GentleFloat`, `AnimatedCheckCircle`, `ShakingField`) all respecting `MediaQuery.disableAnimations`.
   - Custom in-app painters (`PawMark`, onboarding illustrations, empty-state paw art, `WeeklyCareBarChart`, `WeightTrendLineChart`).
   - Reusable components: `DueBadge`, `EmptyState`, `StatTile`, `PetAvatar` (photo file with graceful species fallback & `Hero`), `PetCard`, `TaskRow`.

4. **Screens (`lib/screens/`)**
   - `SplashScreen`, `OnboardingScreen` (3 steps, first run only), `AppShell` (M3 `NavigationBar` + contextual rotating FAB), `HomeScreen`, `PetsScreen`, `PetDetailScreen`, `AddEditPetScreen`, `form_sheets.dart` (schedule/weight/vet/snooze-skip sheets with inline validation), `TodayScreen`, `HistoryStatsScreen`, `SettingsScreen`, `AboutLicencesScreen` (loads bundled `assets/licenses/*.txt`).

5. **CI & docs**
   - `.github/workflows/release-apk.yml` (Temurin JDK 21, Flutter 3.50.4, `flutter pub get`, `flutter analyze`, `flutter test -j 1`, `flutter build apk --release`, artifact `pawlog-1.0.0.apk`, GitHub Release `PawLog v1.0.0` on `v*` tags).
   - `README.md`, `RELEASE_NOTES.md`, `BUILD_LOG.md`.

## Commands run & observed results

- `dart analyze lib/domain` — `No issues found!`
- `dart run build_runner build --delete-conflicting-outputs` — built `pawlog_database.g.dart` cleanly (42 outputs written). Fixed `VetRecord` import collision in `pawlog_repository.dart` via `hide`/`show` alias.
- `dart analyze lib/theme lib/widgets` — `No issues found!`
- `flutter analyze lib` — 1 unused import (`due_status.dart` in `pet_detail_screen.dart`), removed.
- Initial `flutter test -j 1` — 187 domain+data tests passed; widget tests hung because `controller.initialized` was awaited outside `tester.runAsync`. Adopted `runAsync` harness pattern from LeafLog.
- Subsequent `flutter test -j 1` runs surfaced and led to real UI polish fixes:
  - Wrapped `ListTile`/`ExpansionTile` inside `Material(color: Colors.transparent)` inside decorated card containers so ink splashes paint properly (`settings_screen.dart`, `about_licences_screen.dart`).
  - Made `EmptyState` and `OnboardingScreen` pages scrollable to prevent vertical overflow on short viewports.
  - Wrapped section headers and the pet-detail weight summary row with `Expanded`/`Wrap` to prevent horizontal overflow on narrow screens (`home_screen.dart`, `pet_detail_screen.dart`).
- Final verification:
  - `flutter analyze` — `No issues found! (ran in 6.5s)`
  - `flutter test -j 1` — `00:20 +201: All tests passed!`
- Hard-rule checks:
  - `grep -rn '\bIcons\.' lib/` — `0 Icons. usages`
  - `grep -rniE '\b(demo|seed|sample|fake)\b' lib/` — `0 matches`
  - `grep -rn 'cupertino_icons' pubspec.yaml lib/` — `0 matches`
- Local APK build intentionally skipped per environment note (Gradle daemon socket blocked on VM; APK builds in GitHub Actions).

## Care-expansion completion pass (2026-12-26/27)

Brought PawLog from 11 to 188+ genuine conventional commits with fully
integrated expanded scope (no empty/backdated/padded commits): medication
dosage calculator + administration log, vaccination forecasting + overdue
escalation, weight/body-condition goals, feeding portion calculator + meal
log, walk tracker + goals, grooming planner, vet planner + cost tracking,
symptom diary, training log + milestones, documents vault, household
dashboard + bulk care, reminder digest + quiet hours, CSV export + backup
schema v2, deep stats, saved filters, photo timeline, accessibility pass,
user guide/architecture/changelog docs.

- Domain layers built in staged Antigravity prompts (models, logic,
  validators, tests per module); DB schema v2 migration, care repository,
  controller streams/mutations, module screens/forms, care hub, and
  home/pet-detail/settings/today/history integration verified locally.
- `flutter analyze` clean at checkpoints; full test suite run locally
  (1144 passing before final fixes, remaining failures fixed and re-run).
- Hard-rule checks: Material `Icons.` = 0 (Phosphor only); no demo/seed
  data; app starts empty; APK binaries never committed.
- Ship route: push main, move v1.0.0 tag to final commit, GitHub Actions
  (JDK 21) rebuilds and replaces the release APK asset.
