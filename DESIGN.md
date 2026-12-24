# PawLog — Design Document

Dec 24 owed daily app (pet care). Design workflow run before build, per Numaan's
2026-12-24 workflow: reference study → palette/type lock → Material 3 component
structure → Stitch prompts → asset layer → animations-everywhere review.

## 1. Reference research (reference, never copy)

Coordinator research notes, cited honestly:

- **Mobbin** pet-care flows are largely Pro/login-gated; no personal Mobbin
  sign-in was available on this VPS, so full flows could not be studied.
  Public material shows Fi pet-collar onboarding split into discrete steps
  (device, pet profile, sharing) and pet-profile-first onboarding patterns
  (name/photo/breed/age/weight/goals, one question per card, confirmation
  screen).
- **Refero** public screens show card/tile layouts, tab bars, bottom sheets,
  and timeline/history patterns common to tracking apps.
- **Stitch** needs Numaan's personal Google sign-in, which is not available
  headlessly. Screens were therefore **not** generated in Stitch; complete
  master + per-screen prompts are in `STITCH_PROMPT.md` for generation later.
  No generated screens are claimed.

Abstract patterns adopted (not copied layouts):

1. Progressive pet-profile onboarding — one idea per card, skippable.
2. Dashboard with today's care and urgent/overdue items first.
3. Pet detail as profile header + stat tiles + care timeline.
4. Empty states with exactly one clear call to action.
5. Bottom navigation with a prominent center "log care" action feel
   (Material 3 NavigationBar + FAB), bottom sheets for quick actions.

## 2. Palette (locked, contrast computed)

WCAG relative-luminance contrast computed 2026-12-25 against Cream/Sand.

| Token | Hex | On Cream #FFF8EE | On Sand #F4E9D8 | Role |
|---|---|---|---|---|
| Deep Navy | `#1D3557` | 11.72:1 | 10.30:1 | Primary, headers, dark surfaces |
| Coral | `#E76F51` | 2.93:1 | 2.58:1 | Accent fills, large graphics, rings ONLY — never small text |
| Coral Deep (derived) | `#B94A2B` | 4.88:1 | — | Coral-family text/links/buttons (white on it: 5.15:1) |
| Apricot | `#F2B880` | 1.67:1 | 1.46:1 | Decorative fills, chart series, on-Navy accents (7.03:1 on Navy) — never text on light |
| Sand | `#F4E9D8` | — | — | Card/section surfaces (Ink on Sand 11.24:1) |
| Cream | `#FFF8EE` | — | — | App background (Ink on Cream 12.80:1) |
| Ink | `#22303C` | 12.80:1 | 11.24:1 | Body text |
| Sage | `#588157` | 4.24:1 | 3.73:1 | Success fills/icons, large text; small success text uses Sage Deep |
| Sage Deep (derived) | `#3F6B3E` | 5.88:1 | — | Small success text |
| Clay | `#9C4221` | 6.19:1 | 5.44:1 | Danger/overdue text and fills (white on Clay 6.53:1) |

Rules: Coral/Apricot are restricted to fills, icons ≥20dp, rings, charts and
large display type. Small text uses Ink, Navy, Coral Deep, Sage Deep or Clay.
Dark theme: Navy-tinted surfaces, Cream text, Apricot/Coral accents (both
pass on Navy for large/UI elements).

## 3. Typography (locked, OFL, bundled)

- Display: **Bricolage Grotesque** (Google Fonts, SIL OFL 1.1) — variable TTF
  bundled at `assets/fonts/BricolageGrotesque.ttf`, licence
  `assets/licenses/OFL_BricolageGrotesque.txt`. Downloaded from the
  google/fonts repository 2026-12-25.
- Body/UI: **Public Sans** (Google Fonts, SIL OFL 1.1) — variable TTF bundled
  at `assets/fonts/PublicSans.ttf`, licence
  `assets/licenses/OFL_PublicSans.txt`.
- Both licences permit redistribution in this public repository. No Fontshare
  fonts are bundled (redistribution terms are less clear for public repos).

Scale: display 32/40 Bricolage 700, headline 24/32 Bricolage 600, title
18/24 Public Sans 600, body 15/22 Public Sans 400, label 12/16 Public Sans
600 uppercase-ish tracking for eyebrows.

## 4. Component structure (Material 3 / Untitled UI mapping)

- `NavigationBar` (M3) with Phosphor icons, animated indicator; FAB for
  "Add pet / Log care".
- Cards: Sand/Cream surfaces, 20dp radius, 1dp Navy-8% outline, soft shadow —
  Untitled UI-style stat tiles with eyebrow label + animated counter.
- Chips: species/care-type filter chips, selected = Navy fill/Cream text.
- Bottom sheets (M3 modal) for quick care actions, snooze/skip, sort options.
- Segmented buttons for units/theme; switches for notification preference.
- List rows: leading pet avatar/photo or Phosphor species glyph in Apricot
  disc, title, subtitle, trailing due badge (Clay/Sage/Coral Deep).
- Progress ring on pet detail (care completion), animated sweep.
- Charts: hand-painted CustomPainter weight trend + weekly care bars
  (animated), no chart package.

## 5. Screens

1. **Splash** — paw mark draws/scales in, wordmark letters stagger, auto-advance.
2. **Onboarding (3)** — (a) meet your pets, (b) never miss care, (c) weight &
   vet history; progressive cards, page indicator, Skip/Get started.
3. **Home dashboard** — greeting, animated counters (pets, due today,
   overdue, done today), urgent list first, today's care preview, weekly
   care chart, empty state CTA "Add your first pet".
4. **Pets list** — search, species filter chips, sort menu, staggered pet
   cards, archived section toggle, empty states per filter.
5. **Pet detail** — photo/avatar header, animated care ring, stat tiles
   (age, weight, next due, streak), care schedule list, weight trend chart,
   vet/vaccine records, timeline of care log, edit/archive actions.
6. **Add/edit pet** — validated form (name, species, breed, sex, DOB, weight,
   microchip, photo via image picker, notes), inline errors, save animation.
7. **Today checklist** — due/overdue/upcoming groups, complete with
   micro-interaction + undo snackbar, snooze/skip via sheet.
8. **History/stats** — care log timeline with undo, completion stats,
   per-type breakdown bars, weight overview.
9. **Settings** — theme (system/light/dark), units (kg/lb), notifications
   preference, JSON export/import with validation, clear-all with confirm.
10. **Licences** — bundled font/icon licences, app version.

## 6. Animations-everywhere checklist (per screen)

- Transitions: shared-axis / fade-through page transitions, hero pet avatar.
- Staggered entrances: lists/cards fade+rise with index-based delay.
- Micro-interactions: checkbox morph on complete, button press scale,
  chip selection spring, FAB icon rotation, snackbar undo.
- Animated counters on dashboard; animated ring sweep on pet detail;
  animated bar/line charts (weekly care, weight trend) with tweened data.
- Splash paw draw-in; onboarding parallax illustration + indicator morph.
- Respect reduced-motion where practical via duration scaling.

## 7. Assets & licences

- **Icons: Phosphor only** (MIT). Bundled TTFs copied from LeafLog
  (`Phosphor.ttf`, `-Bold`, `-Fill`, `-Duotone`) + `LICENSE_Phosphor.txt`.
  `phosphor_flutter` is incompatible with Flutter 3.50 (final IconData), so a
  shim (`lib/widgets/phosphor_shim.dart`, same pattern as LeafLog) composes
  IconData. Material `Icons.` usages must be 0 (verified by grep).
- **Illustrations: custom in-app painters** (paw, pet silhouettes, empty-state
  art) recoloured to palette — no external files, no licence risk.
- Candidates recorded, **not bundled** without clear licence review:
  unDraw (free licence, attribution not required — candidate for empty
  states), ManyPixels (free tier licence restrictions — review before use),
  LottieFiles free animations (per-file licences vary), Rive community files
  (per-file licences vary). Nothing from these is shipped in v1.0.0.

## 8. Data & behaviour notes

- Drift/SQLite local DB, starts EMPTY — no demo/seed/sample data anywhere.
- Care types: feeding, walk, grooming, medication, vet, vaccine, flea/tick.
- Schedules: interval days, next-due computation, overdue/due-today/upcoming,
  snooze, skip, completion advances schedule and writes care log (undoable).
- Weight measurements with trend; vet/vaccine records with next-due dates.
- JSON export/import with strict validation; clear-all.

## 9. Care expansion (v1.0.0 completion pass)

The shipped v1.0.0 scope is expanded with integrated care modules, all using
the locked palette/type, Phosphor-only iconography, staggered entrances,
animated counters/rings/charts, and empty states with one clear action.
Every module starts empty and stores only user-entered data locally.

Modules: medication dosage calculator + administration log; vaccination
forecasting with overdue escalation; weight/body-condition trends with goal
tracking; feeding portion calculator + meal log; walk/exercise tracker with
distance/duration goals; grooming planner; vet visit planner with cost
tracking; symptom/health diary; behaviour/training log with milestones; pet
documents vault; multi-pet household dashboard with bulk care actions;
reminder digest with quiet hours; CSV export and versioned backup; deep
stats (adherence, costs, activity); saved search filters; photo timeline;
accessibility pass (semantics, touch targets, reduced motion).

Navigation: a "Care hub" reachable from Home and from each pet's detail
screen lists every module; per-pet modules open scoped to that pet, while
household/stats/digest modules open across all active pets. Forms use
bottom sheets with inline validation; destructive actions confirm and offer
undo where the data model supports it. Calculators always show their inputs
and a plain-language result, and never present veterinary advice — wording
directs the owner to check with their vet for medical decisions.

Data: schema migrations add dedicated tables per module (no generic blob
store), foreign keys cascade from pets, and backup schema v2 carries the new
tables while v1 backups remain importable.

### Expansion screens (implemented)

11. **Care hub** — pet selector chips, per-pet module list with live badges,
    household module list.
12. **Medication** — adherence stat tiles, plan tiles with next-dose and
    remaining-doses, administration log with status pills.
13. **Vaccinations** — coverage tiles, escalation banner, forecast list.
14. **Weight & body condition** — goal progress bar, projection, BCS trend.
15. **Feeding** — portion calculator card, plan, meal log with streak.
16. **Walks** — weekly tiles, goal progress bars, pace in log rows.
17. **Grooming** — due-status pills, seasonal tip card, session history.
18. **Vet & costs** — upcoming/past appointments, prep checklist dialog,
    monthly totals bars, budget status.
19. **Health diary** — alert banner, frequency bars, severity pills.
20. **Training** — goals progress, skill progress, milestones, rest advice.
21. **Documents vault** — search, completeness bar, renewal pills.
22. **Photos & filters** — month-grouped timeline, saved filter list.
23. **Household** — species chips, attention queue, workload bars, bulk
    care selection with checkboxes.
24. **Reminders** — digest preview card, next digest, quiet-hours status.
25. **Deep stats** — range/pet filters, adherence/activity/cost sections.
26. **Export** — table checkboxes, file rows with size/rows, CSV/JSON
    preview sheets with copy-to-clipboard.

All expansion screens share `ModuleScaffold`, `ModuleSection`,
`ModuleEntryTile`, `StatusPill`, `ModuleProgress`, and bottom-sheet forms
(`module_widgets.dart`, `module_forms.dart`) so palette, typography,
Phosphor iconography, staggered entrances, and empty states stay identical
to the core screens. Statuses always carry text labels; destructive
actions confirm; forms validate inline with the domain validators.
