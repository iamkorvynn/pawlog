import 'package:material_ui/material_ui.dart';

import '../domain/logic/date_utils.dart';
import '../domain/logic/schedule_calculator.dart';
import '../domain/models/pet_records.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../theme/pawlog_theme.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/charts.dart';
import '../widgets/due_badge.dart';
import '../widgets/paw_icons.dart';
import '../widgets/pet_photo.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import '../widgets/task_row.dart';
import 'add_edit_pet_screen.dart';
import 'care_hub_screen.dart';
import 'feeding_screen.dart';
import 'health_screen.dart';
import 'medication_screen.dart';
import 'vaccination_screen.dart';
import 'walk_screen.dart';
import 'form_sheets.dart';

/// Full pet detail screen: Hero header, animated care ring, stat tiles,
/// care schedules, weight trend chart, vet/vaccine records, care timeline,
/// and edit/archive/delete actions.
class PetDetailScreen extends StatelessWidget {
  const PetDetailScreen({super.key, required this.petId});

  final int petId;

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final summary = controller.summaryForPet(petId);
    if (summary == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pet')),
        body: const Center(child: Text('This pet is no longer available.')),
      );
    }

    final pet = summary.pet;
    final unit = controller.weightUnit;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final weightEntries = controller.weightsForPet(pet.id);
    final weightTrend = controller.weightTrendForPet(pet.id);
    final vetRecords = controller.vetRecordsForPet(pet.id);
    final logs = controller.logsForPet(pet.id);

    final nextDueLabel = summary.nextDueTask == null
        ? '—'
        : PawDateUtils.formatRelativeDue(summary.nextDueTask!.daysDelta);

    return Scaffold(
      appBar: AppBar(
        title: Text(pet.name),
        actions: [
          IconButton(
            tooltip: 'Edit pet',
            icon: const PhosphorIcon(PhosphorIconsRegular.pencilSimple, size: 22),
            onPressed: () => Navigator.of(context).push(
              PawPageRoute(
                builder: (_) => AddEditPetScreen(existing: pet),
                slideFromBottom: true,
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'More actions',
            icon: const PhosphorIcon(
              PhosphorIconsRegular.dotsThreeVertical,
              size: 22,
            ),
            onSelected: (value) async {
              if (value == 'archive') {
                await controller.setPetArchived(
                  pet.id,
                  archived: !pet.isArchived,
                );
              } else if (value == 'delete') {
                await _confirmDelete(context, pet);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'archive',
                child: Row(
                  children: [
                    const PhosphorIcon(PhosphorIconsRegular.archive, size: 18),
                    const SizedBox(width: 10),
                    Text(pet.isArchived ? 'Unarchive pet' : 'Archive pet'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    PhosphorIcon(
                      PhosphorIconsRegular.trash,
                      size: 18,
                      color: PawColors.clay,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Delete pet',
                      style: TextStyle(color: PawColors.clay),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          // Header card with Hero avatar + animated care ring
          FadeSlideEntrance(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: PawTheme.cardDecoration(context),
              child: Row(
                children: [
                  PetAvatar(
                    species: pet.species,
                    photoPath: pet.photoPath,
                    size: 72,
                    heroTag: 'pet-avatar-${pet.id}',
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(pet.name, style: textTheme.headlineMedium),
                        const SizedBox(height: 2),
                        Text(
                          [
                            pet.species.label,
                            if (pet.breed?.isNotEmpty == true) pet.breed!,
                            if (pet.sex.storageKey != 'unknown') pet.sex.label,
                          ].join(' · '),
                          style: textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (pet.microchip?.isNotEmpty == true) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              PhosphorIcon(
                                PhosphorIconsRegular.identificationCard,
                                size: 14,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  pet.microchip!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    children: [
                      AnimatedProgressRing(
                        progress: summary.careCompletionRatio,
                        size: 68,
                        strokeWidth: 7,
                        child: Text(
                          '${(summary.careCompletionRatio * 100).round()}%',
                          style: textTheme.labelLarge?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('On track', style: textTheme.labelSmall),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // 2x2 stat tiles
          FadeSlideEntrance(
            delay: const Duration(milliseconds: 50),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Age',
                        value: null,
                        valueText: PawDateUtils.formatAge(
                          pet.dateOfBirth,
                          now: controller.now,
                        ),
                        icon: PhosphorIconsRegular.cake,
                        accentBg: isDark
                            ? PawColors.darkApricotSoft
                            : PawColors.apricotSoft,
                        accentFg: isDark ? PawColors.apricot : PawColors.navy,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(
                        label: 'Weight',
                        value: null,
                        valueText: pet.weightKg == null
                            ? '—'
                            : unit.format(pet.weightKg!),
                        icon: PhosphorIconsDuotone.scales,
                        accentBg: isDark
                            ? PawColors.darkSurfaceHigh
                            : PawColors.cream,
                        accentFg: isDark ? PawColors.apricot : PawColors.navy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Next due',
                        value: null,
                        valueText: nextDueLabel,
                        icon: PhosphorIconsDuotone.calendarCheck,
                        accentBg: isDark
                            ? PawColors.darkSurfaceHigh
                            : PawColors.coralSoft,
                        accentFg: isDark
                            ? PawColors.darkCoralText
                            : PawColors.coralDeep,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(
                        label: 'Streak',
                        value: summary.streakDays,
                        icon: PhosphorIconsDuotone.fire,
                        accentBg: isDark
                            ? PawColors.darkSageSoft
                            : PawColors.sageSoft,
                        accentFg:
                            isDark ? PawColors.darkSage : PawColors.sageDeep,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (pet.notes?.isNotEmpty == true) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: PawTheme.cardDecoration(context, elevated: false),
              child: Text(pet.notes!, style: textTheme.bodyMedium),
            ),
          ],

          // Care tools section (care-expansion modules for this pet)
          const SizedBox(height: 24),
          _SectionHeader(
            title: 'Care tools',
            actionLabel: 'All tools',
            onAction: () => Navigator.of(context).push(
              PawPageRoute(
                builder: (_) => CareHubScreen(initialPetId: pet.id),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const PhosphorIcon(
                  PhosphorIconsRegular.pill,
                  size: 16,
                ),
                label: const Text('Medication'),
                onPressed: () => Navigator.of(context).push(
                  PawPageRoute(
                    builder: (_) => MedicationScreen(petId: pet.id),
                  ),
                ),
              ),
              ActionChip(
                avatar: const PhosphorIcon(
                  PhosphorIconsRegular.syringe,
                  size: 16,
                ),
                label: const Text('Vaccinations'),
                onPressed: () => Navigator.of(context).push(
                  PawPageRoute(
                    builder: (_) => VaccinationScreen(petId: pet.id),
                  ),
                ),
              ),
              ActionChip(
                avatar: const PhosphorIcon(
                  PhosphorIconsRegular.bowlFood,
                  size: 16,
                ),
                label: const Text('Feeding'),
                onPressed: () => Navigator.of(context).push(
                  PawPageRoute(
                    builder: (_) => FeedingScreen(petId: pet.id),
                  ),
                ),
              ),
              ActionChip(
                avatar: const PhosphorIcon(
                  PhosphorIconsRegular.personSimpleWalk,
                  size: 16,
                ),
                label: const Text('Walks'),
                onPressed: () => Navigator.of(context).push(
                  PawPageRoute(
                    builder: (_) => WalkScreen(petId: pet.id),
                  ),
                ),
              ),
              ActionChip(
                avatar: const PhosphorIcon(
                  PhosphorIconsRegular.heartbeat,
                  size: 16,
                ),
                label: const Text('Health diary'),
                onPressed: () => Navigator.of(context).push(
                  PawPageRoute(
                    builder: (_) => HealthScreen(petId: pet.id),
                  ),
                ),
              ),
            ],
          ),

          // Care schedules section
          const SizedBox(height: 24),
          _SectionHeader(
            title: 'Care schedules',
            actionLabel: 'Add',
            onAction: () => showCareScheduleSheet(context, petId: pet.id),
          ),
          const SizedBox(height: 10),
          if (summary.tasks.isEmpty)
            _InlineEmpty(
              text: 'No care schedules yet. Tap Add to set feeding, walks, or meds.',
            )
          else
            ...summary.tasks.map(
              (task) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TaskRow(
                  task: task,
                  onComplete: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final logId = await controller.completeSchedule(
                      scheduleId: task.schedule.id,
                    );
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          '${task.schedule.careType.completedVerb} ${pet.name}.',
                        ),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () => controller.undoCareLog(logId),
                        ),
                      ),
                    );
                  },
                  onActions: () => showTaskActionsSheet(context, task: task),
                  onTapPet: () => showCareScheduleSheet(
                    context,
                    petId: pet.id,
                    existing: task.schedule,
                  ),
                ),
              ),
            ),

          // Weight trend section
          const SizedBox(height: 20),
          _SectionHeader(
            title: 'Weight trend',
            actionLabel: 'Log weight',
            onAction: () => showAddWeightSheet(context, petId: pet.id),
          ),
          const SizedBox(height: 10),
          if (weightEntries.isEmpty)
            const _InlineEmpty(
              text: 'No weight measurements logged yet.',
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: PawTheme.cardDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      Text(
                        weightTrend.latestKg == null
                            ? '—'
                            : unit.format(weightTrend.latestKg!),
                        style: textTheme.headlineMedium,
                      ),
                      if (weightTrend.deltaKg != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? PawColors.darkSurfaceHigh
                                : PawColors.cream,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            unit.formatDelta(weightTrend.deltaKg!),
                            style: textTheme.labelMedium,
                          ),
                        ),
                      Text(
                        weightTrend.direction.label,
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  WeightTrendLineChart(entries: weightEntries, unit: unit),
                ],
              ),
            ),
            const SizedBox(height: 10),
            ...weightEntries.take(5).map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: PawTheme.cardDecoration(context, elevated: false),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              unit.format(entry.weightKg),
                              style: textTheme.titleSmall,
                            ),
                            Text(
                              [
                                PawDateUtils.formatShortDate(entry.recordedAt),
                                if (entry.notes?.isNotEmpty == true) entry.notes!,
                              ].join(' · '),
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Delete weight entry',
                        icon: const PhosphorIcon(
                          PhosphorIconsRegular.trash,
                          size: 18,
                          color: PawColors.clay,
                        ),
                        onPressed: () =>
                            controller.deleteWeightEntry(entry.id),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],

          // Vet & vaccine records
          const SizedBox(height: 20),
          _SectionHeader(
            title: 'Vet & vaccines',
            actionLabel: 'Add record',
            onAction: () => showVetRecordSheet(context, petId: pet.id),
          ),
          const SizedBox(height: 10),
          if (vetRecords.isEmpty)
            const _InlineEmpty(
              text: 'No vet visits or vaccine records added yet.',
            )
          else
            ...vetRecords.map((record) {
              final nextStatus = ScheduleCalculator.statusForDate(
                record.nextDueDate,
                now: controller.now,
              );
              final daysDelta = record.nextDueDate == null
                  ? null
                  : PawDateUtils.daysBetween(
                      controller.now,
                      record.nextDueDate!,
                    );
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: BouncyPress(
                  onTap: () => showVetRecordSheet(
                    context,
                    petId: pet.id,
                    existing: record,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: PawTheme.cardDecoration(context),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isDark
                                ? PawColors.darkSurfaceHigh
                                : PawColors.cream,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: PhosphorIcon(
                              record.isVaccine
                                  ? PhosphorIconsDuotone.syringe
                                  : PhosphorIconsDuotone.stethoscope,
                              size: 20,
                              color: isDark
                                  ? PawColors.apricot
                                  : PawColors.navy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(record.title, style: textTheme.titleSmall),
                              const SizedBox(height: 2),
                              Text(
                                [
                                  PawDateUtils.formatShortDate(record.date),
                                  if (record.clinic?.isNotEmpty == true)
                                    record.clinic!,
                                ].join(' · '),
                                style: textTheme.bodySmall,
                              ),
                              if (record.nextDueDate != null) ...[
                                const SizedBox(height: 6),
                                DueBadge(
                                  status: nextStatus,
                                  daysDelta: daysDelta,
                                  compact: true,
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete record',
                          icon: const PhosphorIcon(
                            PhosphorIconsRegular.trash,
                            size: 18,
                            color: PawColors.clay,
                          ),
                          onPressed: () =>
                              controller.deleteVetRecord(record.id),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

          // Care timeline
          const SizedBox(height: 20),
          Text('Care timeline', style: textTheme.titleLarge),
          const SizedBox(height: 10),
          if (logs.isEmpty)
            const _InlineEmpty(
              text: 'Completed and skipped care logs will show up here.',
            )
          else
            ...logs.take(10).map((log) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: PawTheme.cardDecoration(context, elevated: false),
                  child: Row(
                    children: [
                      PhosphorIcon(
                        PawIcons.careType(log.careType, duotone: true),
                        size: 20,
                        color: PawIcons.careForeground(
                          log.careType,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              log.wasSkipped
                                  ? '${log.displayTitle} (skipped)'
                                  : log.displayTitle,
                              style: textTheme.titleSmall,
                            ),
                            Text(
                              PawDateUtils.formatRelativePast(
                                log.performedAt,
                                now: controller.now,
                              ),
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (log.canUndoSchedule)
                        TextButton(
                          onPressed: () => controller.undoCareLog(log.id),
                          child: const Text('Undo'),
                        ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, PetRecord pet) async {
    final controller = PawLogScope.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${pet.name}?'),
        content: const Text(
          'This removes the pet, its schedules, logs, weight history, and vet records.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: PawColors.clay,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final snapshot = await controller.deletePetWithSnapshot(pet.id);
    if (!navigator.mounted) return;
    navigator.pop();
    if (snapshot != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Deleted ${pet.name}.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => controller.restorePetSnapshot(snapshot),
          ),
        ),
      );
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: onAction,
          icon: const PhosphorIcon(PhosphorIconsBold.plus, size: 15),
          label: Text(actionLabel),
        ),
      ],
    );
  }
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: PawTheme.cardDecoration(context, elevated: false),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}
