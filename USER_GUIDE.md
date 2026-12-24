# PawLog user guide

PawLog is an offline-first pet care journal. Everything you enter stays on
your device in a local database. The app starts completely empty — there is
no demo data to delete.

## Getting started

1. Add your first pet from Home or the Pets tab (name, species, breed, date
   of birth, weight, target weight, microchip, photo, notes).
2. Set up recurring care schedules (feeding, walks, grooming, medication,
   vet visits, vaccines, flea & tick) from the pet's page or the Today tab.
3. Open the **Care hub** (heart icon on Home, or "Care tools" on a pet's
   page) for the specialist tools below.

## Care hub tools (per pet)

- **Medication** — create plans with dose per kg, liquid concentration, or
  tablet strength. PawLog calculates the dose from your pet's current
  weight, shows the next due time, tracks adherence, and logs every
  administration (given, missed, or skipped). Always confirm doses with
  your vet.
- **Vaccinations** — record vaccines with batch number, manufacturer, and
  cost. Booster due dates are suggested for common vaccines, with coverage
  stats and calm escalation prompts when a booster is overdue.
- **Weight & body condition** — set a target weight and date, log
  body-condition scores (1–9), and see progress, weekly rate, and a
  projected date to target.
- **Feeding** — a portion calculator (resting energy × activity × life
  stage) with grams per day/meal, treat budget, and water guidance, plus a
  meal log with daily totals and streaks.
- **Walks & exercise** — log distance, duration, and intensity; set weekly
  distance/minute goals and watch progress rings fill.
- **Grooming** — coat-aware interval planner (bath, brush, nails, ears,
  teeth, de-shed, full groom), seasonal tips, and session costs.
- **Vet visits & costs** — plan appointments with preparation checklists,
  track estimated vs actual costs, general pet spending, monthly totals,
  and a monthly budget (Settings → Monthly pet budget).
- **Health diary** — log symptoms with severity, appetite, energy, and
  temperature. PawLog never diagnoses; it prompts you to contact your vet
  when entries look urgent or recurring.
- **Training** — session log with success rates, curriculum suggestions,
  skill goals, milestones, and rest-day advice.
- **Documents vault** — certificates, insurance, registration, and permits
  with expiry tracking, renewal reminders, search, and a completeness
  checklist.
- **Photos & saved filters** — a month-grouped photo timeline with age
  labels, plus reusable pet-list filters (also applied from the Pets tab).

## Household tools

- **Household dashboard** — all pets at a glance, species breakdown, pets
  needing attention, a 7-day workload view, and bulk complete/snooze/skip
  for overdue and due-today care.
- **Reminder digest** — preview today's digest, set digest time, quiet
  hours, and which alert types you want (Settings → Care & reminders).
  In v1.0 the digest is an in-app preview; system notifications are not
  scheduled.
- **Deep stats** — adherence by care type, walk activity, spending by
  category, medication adherence, vaccine coverage, and weekday patterns,
  filterable by pet and time range.
- **Export data** — copy CSV tables (pets, care logs, weights, vet records,
  medication doses, meals, walks, costs) or a full JSON backup to the
  clipboard for saving or sharing.

## Backup and restore

Settings → Export JSON backup copies a versioned (schema v2) backup of
everything, including all care-hub data. Import validates the file strictly
before replacing local data; older v1 backups still import. Clear-all
removes every pet and record, including care-hub tables.

## Accessibility

Settings → Accessibility offers reduce-motion and large-text (125%)
preferences, applied app-wide on top of your system settings. Statuses are
always labelled with text, never colour alone, and interactive elements
carry screen-reader labels.

## Privacy

No account, no cloud, no tracking. Data leaves the device only when you
export or share it yourself.
