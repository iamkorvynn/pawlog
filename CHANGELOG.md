# Changelog

## 1.0.0

First public release: a warm, offline-first pet care tracker that starts
completely empty.

### Core

- Pet profiles with species, breed, sex, date of birth, weight and target
  weight, microchip, photo, notes, archive, and delete-with-undo.
- Recurring care schedules (feeding, walk, grooming, medication, vet,
  vaccine, flea & tick) with overdue/due-today/upcoming badges, snooze,
  skip, and transactional complete with undo.
- Today checklist, history timeline, completion stats and streaks,
  animated weekly chart, weight trend chart.
- Search, species filters, sorting, saved filters, archived toggle.
- Theme (system/light/dark), kg/lb units, licences viewer.

### Care hub

- Medication dosage calculator (mg/kg, liquid ml, tablets) with
  administration log and adherence tracking.
- Vaccination forecasting with booster suggestions, coverage stats, and
  overdue escalation.
- Weight goals and 9-point body-condition trends with projections.
- Feeding portion calculator (RER × activity × life stage) and meal log.
- Walk/exercise tracker with weekly distance and duration goals.
- Grooming planner with coat-aware intervals and seasonal tips.
- Vet visit planner with preparation checklists, cost tracking, monthly
  totals, and budget status.
- Symptom/health diary with severity, appetite, energy, temperature, and
  vet-contact prompts (no diagnosis).
- Training log with curricula, skill goals, and milestones.
- Pet documents vault with expiry tracking and completeness checklist.
- Photo timeline with age labels.

### Household

- Multi-pet dashboard with workload view and bulk complete/snooze/skip.
- Reminder digest preview with quiet hours and alert preferences.
- Deep stats: adherence, activity, costs, medication adherence, vaccine
  coverage, weekday patterns.
- CSV export per table plus versioned JSON backup (schema v2; v1 backups
  still import).

### Accessibility

- Reduce-motion and large-text preferences applied app-wide.
- Text-labelled statuses (never colour-only), screen-reader semantics,
  48dp+ touch targets.

### Data

- Drift/SQLite schema v2 with additive migration from v1; foreign keys
  cascade from pets. No demo or seed data anywhere.
