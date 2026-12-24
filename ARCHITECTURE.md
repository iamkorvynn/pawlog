# PawLog architecture

Flutter (Material 3 via `material_ui`) + Drift/SQLite, offline-first,
single-device. No network calls, no accounts.

## Layers

```
lib/
  domain/
    models/   Immutable records and enums (storageKey/label/strict parsing)
    logic/    Pure calculators, planners, stats, validators, codecs
  data/
    pawlog_database.dart    Drift tables, schema versions, migrations
    pawlog_repository.dart  Core pets/schedules/logs/weights/vet/settings,
                            backup export/import, clear-all
    care_repository.dart    Care-expansion tables CRUD, snapshot/restore
  state/
    pawlog_controller.dart  Reactive controller (ChangeNotifier) joining
                            both repositories' streams for the UI
  screens/    One screen (+ forms file) per module, care hub navigation
  widgets/    Shared module scaffold/tiles/forms, charts, Phosphor shim
  theme/      Locked palette and Material 3 theme (DESIGN.md)
```

Domain logic is pure Dart with fixed-clock injection, which is why most of
the test suite is fast unit tests. Screens never touch Drift directly; they
read controller state and call controller mutations.

## Data model

Schema v1: pets, care schedules, care logs, weight entries, vet records,
app settings.

Schema v2 (care expansion) adds dedicated tables — medication plans/doses,
feeding plans, meal logs, walk goals/logs, grooming plans/logs, vet
appointments, cost entries, symptom entries, training goals/entries, pet
documents, saved filters, photo entries, weight goals, body-condition
entries — plus columns for pet target weight, weight body-condition score,
vet record cost/batch/manufacturer, and settings (digest, quiet hours,
alert toggles, currency, monthly budget, reduce motion, large text).
Foreign keys cascade from pets; indexes cover pet id and date columns.
Migration is additive (`createTable` + `addColumn`), so v1 data is
preserved in place.

Canonical units: kilograms for weight, kilometres for distance, mg for
medication. Display conversion happens in the UI layer only.

## Backup format

JSON, `app: "pawlog"`, `schemaVersion: 2`. Core tables are encoded by
`BackupSerializer`; care tables by `CareBackupCodec`. Import strictly
validates types, enum keys, dates, duplicate ids, and pet foreign keys
before replacing data in one transaction. Schema v1 backups remain
importable (care tables decode empty). CSV export is one-way, per table,
RFC 4180 quoting via `CsvWriter`/`CsvExporter`.

## Design system

Locked palette and type in `DESIGN.md`: Deep Navy, Coral (fills/rings
only), Coral Deep, Apricot, Sand, Cream, Ink, Sage/Sage Deep, Clay;
Bricolage Grotesque display + Public Sans body (OFL, bundled). Phosphor
icons only (MIT, bundled TTFs via `phosphor_shim.dart`); Material `Icons.`
usage is zero and grep-verified. Animations everywhere — staggered
entrances, animated counters/rings/charts, press scaling — all respecting
reduced-motion (system setting or the in-app preference).

## Verification

```bash
flutter analyze          # must be clean
flutter test -j 1        # full suite: domain, data, widgets
```

Release APKs are built by GitHub Actions (`.github/workflows/release-apk.yml`,
Temurin JDK 21) on `v*` tags and attached to the GitHub release.
