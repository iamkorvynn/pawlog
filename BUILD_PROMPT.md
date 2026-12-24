# PawLog build spec (Antigravity)

Build the complete PawLog Flutter app in this directory
(~/workspace/daily-apps/PawLog). Read DESIGN.md and STITCH_PROMPT.md first and
follow them exactly (palette, type, screens, animations-everywhere).

## Already done — do not redo
- Flutter scaffold exists: package pawlog, version 1.0.0+1,
  applicationId com.iamkorvynn.pawlog, Android label PawLog.
- pubspec.yaml already declares: material_ui ^1.1.0, drift ^2.22.0,
  sqlite3_flutter_libs, path_provider, path, image_picker; dev flutter_lints
  ^6, drift_dev, build_runner. Fonts declared: BricolageGrotesque, PublicSans,
  PhosphorRegular/Bold/Fill/Duotone; assets/licenses/ bundled.
- assets/fonts + assets/licenses already contain the TTFs and licences.
- Git repo initialized on main with 3 commits; git identity is configured.

## Reference implementation (pattern only, different domain)
~/workspace/daily-apps/LeafLog is a shipped sibling app with the same stack.
Study its structure and reuse patterns: lib/domain/{models,logic},
lib/data (Drift DB + repository), lib/state controller, lib/theme,
lib/widgets/phosphor_shim.dart (copy/adapt the shim — phosphor_flutter is
incompatible with Flutter 3.50, IconData is final; bundle pattern already set
up), lib/screens, test/{domain,data,widgets}. Do NOT copy plant domain code;
write pet-care domain code. You may read LeafLog files freely.

## Environment
- Before flutter/dart commands: `source ~/workspace/toolchains/env.sh` and
  `export GRADLE_USER_HOME=$HOME/.gradle`.
- Flutter 3.50.4 / Dart 3.14.4. `flutter pub get`, drift codegen via
  `dart run build_runner build --delete-conflicting-outputs`.
- Do NOT run `flutter build apk` (local Gradle daemon socket is blocked on
  this VM; APK ships via GitHub Actions). Verify with analyze + tests only.
- Never print environment variables, credentials, or proxy values.

## Hard rules
- App starts EMPTY. No demo/seed/sample/fake data anywhere in lib/ (tests may
  construct their own fixtures). No hardcoded pet names in UI.
- One icon set: Phosphor via the shim. `Icons.` (Material Icons) usages in
  lib/ must be exactly 0. No cupertino_icons.
- Animations everywhere per DESIGN.md §6: page transitions, staggered
  entrances, micro-interactions, animated counters/ring/charts.
- Genuine conventional commits as each piece lands (feat(domain): ...,
  feat(data): ..., test: ..., docs: ...). Commit often in logical increments;
  never pad, split artificially, or backdate. Leave tree clean at the end
  (except BUILD_LOG.md if you write it last and commit it too).
- flutter analyze must be clean; flutter test -j 1 must pass with hundreds of
  meaningful tests (domain logic, in-memory Drift DB/repository, widgets).
  No trivial padding tests.

## Features (all required)
1. Pets CRUD: name, species (dog/cat/bird/fish/small pet/other), breed, sex,
   date of birth (age computed), weight, microchip, photo (image_picker,
   stored path; graceful no-photo avatar), notes, archive/unarchive, delete.
2. Care schedules per pet: types feeding, walk, grooming, medication, vet,
   vaccine, flea/tick; interval days, start/next-due dates, due status
   (overdue / due today / upcoming), snooze (days), skip (advance without
   log or with skipped log — pick one, document), complete (advances
   schedule + writes care log).
3. Today checklist: grouped overdue/due today/upcoming across all pets,
   complete with undo (snackbar + history undo), snooze/skip actions.
4. Care log/history: timeline, undo completion (restores schedule), stats
   (completion counts, streak, per-type breakdown).
5. Weight measurements per pet: add/list/delete, trend line chart
   (CustomPainter, animated), latest weight syncs to pet profile.
6. Vet/vaccine records: title, date, next due, notes, clinic; due badges.
7. Search/filter/sort pets: text search, species filter, sort by name /
   next due / recently added; archived toggle.
8. Home dashboard: animated counters (pets, due today, overdue, done today),
   urgent items first, today's preview, weekly care bar chart (animated).
9. Pet detail: animated care ring, stat tiles, schedules, weight chart,
   records, timeline, edit/archive/delete.
10. Add/edit pet + schedule/record/weight forms with real validation and
    inline errors.
11. Splash + 3-step onboarding (first run only, persisted flag), empty
    states everywhere with one clear CTA.
12. Settings: theme system/light/dark (persisted), units kg/lb (persisted,
    conversions correct), notifications preference toggle (persisted
    preference only — no plugin needed), JSON export/import with strict
    validation and error reporting, clear-all with confirmation, licences
    screen (read bundled licence assets), about/version.
13. Drift/SQLite persistence with foreign keys, indexes, transactions for
    complete/undo/import/clear. Repository + reactive controller pattern
    like LeafLog.

## Docs to write
- README.md (features, stack, build/run, design summary, licence notes).
- RELEASE_NOTES.md (v1.0.0 notes; leave exact test/commit numbers as
  placeholders "TBD" — coordinator fills verified numbers).
- BUILD_LOG.md (what was built, commands run, analyze/test results you saw).
- .github/workflows/release-apk.yml — copy LeafLog's workflow pattern:
  JDK 21 temurin (REQUIRED, JDK17 crashes Android lint), Flutter 3.50.4
  pinned, flutter pub get, flutter analyze, flutter test -j 1,
  flutter build apk --release, cp to pawlog-1.0.0.apk, upload-artifact,
  softprops/action-gh-release on v* tags with body_path RELEASE_NOTES.md,
  permissions contents: write, release name "PawLog v1.0.0".

## Finish criteria
- flutter analyze: No issues found.
- flutter test -j 1: all pass, hundreds of tests; report exact count.
- grep: no demo/seed/sample data in lib/, `Icons.` count in lib/ = 0.
- All work committed, clean tree. Final message: summary, test count,
  commit count, any blocker plainly.
