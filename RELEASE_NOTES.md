# PawLog v1.0.0

First release of **PawLog**, an offline-first Android pet care tracker designed around a warm Navy/Coral/Apricot/Cream palette, Bricolage Grotesque + Public Sans typography, Phosphor icons, and smooth animations throughout. It starts completely empty — no demo or seeded data.

## Highlights

- **Pets & schedules** — profiles (species, breed, sex, DOB/age, weight and target weight, microchip, photo, notes, archive, undoable delete) and recurring care schedules with overdue/due-today/upcoming badges, snooze, undoable skip/complete, Today checklist, history timeline, streaks, and animated charts.
- **Care hub** — medication dosage calculator with administration log and adherence; vaccination forecasting with overdue escalation; weight goals and body-condition trends; feeding portion calculator and meal log; walk tracker with weekly goals; grooming planner; vet planner with cost tracking and budgets; symptom/health diary; training log with milestones; documents vault with expiry tracking; photo timeline and saved filters.
- **Household** — multi-pet dashboard with bulk complete/snooze/skip, reminder digest with quiet hours, deep stats (adherence, activity, costs, coverage), and CSV export per table.
- **Data** — Drift/SQLite schema v2 (additive migration), versioned JSON backup (schema v2, v1 backups still import) with strict validation, clear-all confirmation.
- **Accessibility** — reduce-motion and large-text preferences, text-labelled statuses, screen-reader semantics.
- **Settings** — System/Light/Dark theme, kg/lb units, currency and monthly budget, reminder preferences, bundled open-source licences.

## Verification

- `flutter analyze`: No issues found
- `flutter test -j 1`: see BUILD_LOG.md for the final count
- Release APK: `pawlog-1.0.0.apk` (built via GitHub Actions with JDK 21 & Flutter 3.50.4)

## Notes

- System notification scheduling is intentionally not bundled in v1.0.0; reminder preferences persist locally and the digest is previewed in-app.
- `phosphor_flutter` is incompatible with Flutter 3.50 (`IconData` is `final`); bundled MIT-licensed Phosphor TTFs are rendered via a lightweight composition shim.
