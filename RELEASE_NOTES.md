# PawLog v1.0.0

First release of **PawLog**, an offline-first Android pet care tracker designed around a warm Navy/Coral/Apricot/Cream palette, Bricolage Grotesque + Public Sans typography, Phosphor icons, and smooth animations throughout.

## Highlights

- **Pets CRUD** with species, breed, sex, date of birth (computed age), weight, microchip, optional photo via `image_picker`, notes, archive/unarchive, and undoable delete.
- **Care schedules** for feeding, walk, grooming, medication, vet visits, vaccines, and flea/tick with overdue/due-today/upcoming badges, snooze, undoable skip (records a skipped care log), and undoable complete.
- **Today checklist** grouping overdue, due today, and upcoming tasks across all active pets.
- **History & stats** with animated counters, streaks, 7-day weekly bar chart, per-care-type breakdown bars, weight overview, and undoable timeline.
- **Weight trend chart** (`CustomPainter`, animated) with automatic profile weight sync.
- **Vet & vaccine records** with clinic, notes, and next-due badges.
- **Search, species filter, sort, and archived toggle** on the Pets screen.
- **Settings**: System/Light/Dark theme, kg/lb units, local notification preference toggle, strictly validated JSON export/import, clear-all confirmation, and bundled open-source licences viewer.
- **Starts completely empty** — no demo or seeded data.

## Verification

- `flutter analyze`: No issues found
- `flutter test -j 1`: 201 tests passing
- Commits on `main`: 11 genuine conventional commits
- Release APK: `pawlog-1.0.0.apk` (built via GitHub Actions with JDK 21 & Flutter 3.50.4)

## Notes

- System notification scheduling is intentionally not bundled in v1.0.0; the toggle persists the preference locally for future releases.
- `phosphor_flutter` is incompatible with Flutter 3.50 (`IconData` is `final`); bundled MIT-licensed Phosphor TTFs are rendered via a lightweight composition shim.
