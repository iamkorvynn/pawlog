# PawLog

Warm, offline-first Android pet care tracker built with Flutter, Material 3, and Drift/SQLite.

## Features

- **Starts completely empty** — no demo pets, seed records, or placeholder data. Every screen displays a clear empty state with a single call to action.
- **Pet profiles (CRUD)** — name, species (`dog`, `cat`, `bird`, `fish`, `small pet`, `other`), breed, sex, date of birth (computed age), weight (auto-synced from latest measurement), microchip ID, photo via `image_picker` (graceful species avatar fallback), notes, archive/unarchive, and delete with snapshot undo.
- **Recurring care schedules** — feeding, walk, grooming, medication, vet visit, vaccine, and flea/tick. Interval days, start and next-due dates, overdue/due-today/upcoming badges, snooze by N days, skip (documented policy: advances `nextDueAt` and logs an auditable, undoable `wasSkipped = true` entry), and complete (transactional schedule advance + undoable log).
- **Today checklist** — overdue, due today, and upcoming groups across all active pets with animated completion checkmarks, undo snackbars, and snooze/skip action sheets.
- **History & stats** — completion counters, current & longest streak, per-care-type animated breakdown bars, weekly 7-day bar chart, weight overview, and undoable care timeline.
- **Weight tracking** — add, list, and delete measurements with an animated `CustomPainter` trend line chart and automatic sync of the latest measurement back to the pet profile.
- **Vet & vaccine records** — title, clinic, visit date, optional next-due date with due badge, and notes.
- **Search, filter & sort** — search by name, breed, microchip, species, or notes; species filter chips; sort by name, next due, or recently added; archived toggle.
- **Settings & portability** — System/Light/Dark theme, kg/lb weight units with exact conversions, persisted notification preference toggle (preference only in v1.0), versioned JSON export/import with strict schema and foreign-key validation, clear-all confirmation, and bundled open-source licences viewer.
- **Care hub (per pet)** — medication dosage calculator (mg/kg, liquid ml, quarter-tablets) with administration log and adherence; vaccination forecasting with booster suggestions, coverage, and overdue escalation; weight goals with 9-point body-condition trends and projections; feeding portion calculator (RER × activity × life stage) with meal log and streaks; walk tracker with weekly distance/duration goals; coat-aware grooming planner; vet appointment planner with preparation checklists, cost tracking, monthly totals, and budget status; symptom/health diary with vet-contact prompts (no diagnosis); training log with curricula, goals, and milestones; documents vault with expiry tracking and completeness; photo timeline with age labels.
- **Household tools** — multi-pet dashboard with 7-day workload and bulk complete/snooze/skip; reminder digest preview with quiet hours; deep stats (adherence, activity, costs, medication adherence, vaccine coverage, weekday patterns); CSV export per table.
- **Accessibility** — reduce-motion and large-text preferences applied app-wide, text-labelled statuses, screen-reader semantics.

## Design summary

Locked palette and typography from [DESIGN.md](DESIGN.md):

- **Colors:** Deep Navy `#1D3557`, Coral `#E76F51` (fills/icons/rings/charts only), Coral Deep `#B94A2B` (accessible text/links), Apricot `#F2B880`, Sand `#F4E9D8`, Cream `#FFF8EE`, Ink `#22303C`, Sage `#588157` / Sage Deep `#3F6B3E`, Clay `#9C4221`.
- **Typography:** Bricolage Grotesque (display/headlines) and Public Sans (body/UI), both bundled under SIL OFL 1.1.
- **Iconography:** Phosphor icons only (Regular/Bold/Fill/Duotone) rendered via a Flutter 3.50-compatible `IconData` composition shim (`lib/widgets/phosphor_shim.dart`). Zero Material `Icons.` usages.
- **Motion:** Fade/slide page transitions, Hero pet avatars, staggered list entrances, tactile press scaling, animated counters, circular care progress ring, animated bar & line charts, checkbox morphs, and reduced-motion support.

## Stack

- **Flutter** 3.50.4 / **Dart** 3.14.4
- **UI:** `material_ui ^1.1.0` (Material 3)
- **Database:** `drift ^2.22.0` + `sqlite3_flutter_libs` (foreign keys, indexes, transactions)
- **Media:** `image_picker`
- **Codegen:** `drift_dev`, `build_runner`

## Build & verify

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test -j 1
flutter build apk --release
```

Release APKs are built and attached to GitHub Releases via `.github/workflows/release-apk.yml` using Temurin JDK 21 and Flutter 3.50.4.

See [USER_GUIDE.md](USER_GUIDE.md) for how to use every tool,
[ARCHITECTURE.md](ARCHITECTURE.md) for layers/schema/backup format,
[DESIGN.md](DESIGN.md) for the locked design system, and
[CHANGELOG.md](CHANGELOG.md) for release notes. The local database is
Drift/SQLite schema v2 (additive migration from v1); backups are JSON
schema v2 and v1 backups still import.

## Licences

- **Bricolage Grotesque** — SIL Open Font License 1.1 (`assets/licenses/OFL_BricolageGrotesque.txt`)
- **Public Sans** — SIL Open Font License 1.1 (`assets/licenses/OFL_PublicSans.txt`)
- **Phosphor Icons** — MIT License (`assets/licenses/LICENSE_Phosphor.txt`)
- **Illustrations** — custom in-app `CustomPainter` artwork (no external assets)
