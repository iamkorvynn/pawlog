# PawLog — Stitch Prompts

Stitch requires Numaan's personal Google sign-in, which is not available on
the headless VPS. These prompts are complete and ready to paste into Stitch;
no screens are claimed as generated. Reference patterns (Mobbin/Refero public
material) were abstracted, never copied — see DESIGN.md.

## Master prompt

Design a warm, friendly Android pet-care tracker app called PawLog, Material 3,
light theme. Palette: Deep Navy #1D3557 primary, Coral #E76F51 accent fills
only, Apricot #F2B880 decorative, Sand #F4E9D8 card surfaces, Cream #FFF8EE
background, Ink #22303C text, Sage #588157 success, Clay #9C4221 danger.
Small text in Ink/Navy/#B94A2B/#3F6B3E/Clay only. Typography: Bricolage
Grotesque for display/headlines, Public Sans for body/UI. Icons: Phosphor
(regular/bold/duotone) only. Rounded 20dp cards, soft shadows, generous
spacing, paw-print motif, custom flat pet illustrations recoloured to the
palette. Bottom navigation: Home, Pets, Today, History, Settings. Every
screen notes its motion: staggered card entrances, animated counters/rings/
charts, checkbox micro-interactions, fade-through transitions. The app starts
empty — show real empty states with one clear CTA, never demo pets.

## Per-screen prompts

1. **Splash** — Cream background, large Coral paw mark centre drawing in,
   "PawLog" Bricolage wordmark below, small Navy tagline "Care, logged."
2. **Onboarding 1/3** — Apricot disc with dog illustration, headline "Meet
   your pets", body copy, progress dots, Skip + Next (Navy pill).
3. **Onboarding 2/3** — Checklist illustration with Coral ticks, headline
   "Never miss care", feeding/walk/medication chips.
4. **Onboarding 3/3** — Weight chart + vet record illustration, headline
   "Health, in one place", Get started button.
5. **Home dashboard** — Greeting headline, 2x2 animated stat tiles (Pets, Due
   today, Overdue in Clay, Done today in Sage), "Needs attention" urgent
   list, weekly care bar chart card, empty state variant with paw art and
   "Add your first pet" CTA.
6. **Pets list** — Search field, species filter chips (All, Dog, Cat, Bird,
   Fish, Small pet, Other), staggered pet cards with photo/avatar disc, name,
   breed, next-due badge; FAB "Add pet".
7. **Pet detail** — Photo header with name/breed/age, animated care-completion
   ring, stat tiles (Age, Weight, Next due, Streak), care schedule rows with
   due badges, weight trend line chart, vet/vaccine records, care timeline.
8. **Add/edit pet form** — Photo picker circle, fields: name, species chips,
   breed, sex segmented control, date of birth picker, weight with kg/lb,
   microchip, notes; inline validation errors in Clay; Save button.
9. **Today checklist** — Groups: Overdue (Clay), Due today, Upcoming; rows
   with animated checkbox, pet name, care type icon, snooze/skip sheet on
   long-press; completion snackbar with Undo.
10. **History/stats** — Completion summary counters, per-care-type breakdown
    bars, timeline of completed care with undo, weight overview.
11. **Settings** — Theme segmented (System/Light/Dark), units kg/lb,
    notifications switch, Export/Import JSON rows, Clear all data (Clay),
    Licences row, version footer.
12. **Licences** — Simple list: Bricolage Grotesque OFL, Public Sans OFL,
    Phosphor MIT, with licence text expansion.
