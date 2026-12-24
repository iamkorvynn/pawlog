import 'package:material_ui/material_ui.dart';

import '../domain/logic/date_utils.dart';
import '../domain/logic/training_planner.dart';
import '../domain/logic/training_stats.dart';
import '../domain/models/training.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../theme/pawlog_theme.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'training_forms.dart';

/// Training goals, weekly stats, skill progress, milestones, and session
/// history for one pet.
class TrainingScreen extends StatelessWidget {
  const TrainingScreen({super.key, required this.petId});

  final int petId;

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final pet = controller.petById(petId);
    if (pet == null) {
      return const ModuleScaffold(
        title: 'Training',
        body: ModuleEmpty(
          title: 'Pet not found',
          message: 'This pet may have been deleted.',
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final entries = [...controller.trainingEntriesForPet(petId)]
      ..sort((a, b) {
        final cmp = b.trainedAt.compareTo(a.trainedAt);
        if (cmp != 0) return cmp;
        return b.id.compareTo(a.id);
      });
    final goals = controller.trainingGoalsForPet(petId);
    final now = controller.now;
    final summary = TrainingStats.summarize(entries, now);
    final weekStart = PawDateUtils.startOfWeek(now);
    final weekEnd = PawDateUtils.addDays(weekStart, 6);
    final minutesThisWeek =
        TrainingStats.minutesInRange(entries, weekStart, weekEnd);
    final restAdvice = TrainingPlanner.restDayAdvice(
      sessionsThisWeek: summary.sessionsThisWeek,
      totalMinutesThisWeek: minutesThisWeek,
    );
    final mostPractised = TrainingStats.mostPractisedSkill(entries);
    final skillProgress = mostPractised == null
        ? null
        : TrainingStats.skillProgress(entries, mostPractised);
    final milestones = TrainingStats.milestones(entries);

    return ModuleScaffold(
      title: 'Training — ${pet.name}',
      fabLabel: 'Log session',
      onFab: () => showTrainingEntryForm(context, pet: pet),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Wk sessions',
                  value: summary.sessionsThisWeek,
                  icon: PhosphorIconsRegular.calendarCheck,
                  accentBg: isDark
                      ? PawColors.darkApricotSoft
                      : PawColors.apricotSoft,
                  accentFg: isDark ? PawColors.apricot : PawColors.navy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Wk minutes',
                  value: minutesThisWeek,
                  icon: PhosphorIconsRegular.clock,
                  accentBg:
                      isDark ? PawColors.darkClaySoft : PawColors.coralSoft,
                  accentFg:
                      isDark ? PawColors.darkCoralText : PawColors.coralDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Milestones',
                  value: summary.milestoneCount,
                  icon: PhosphorIconsRegular.trophy,
                  accentBg:
                      isDark ? PawColors.darkSageSoft : PawColors.sageSoft,
                  accentFg: isDark ? PawColors.darkSage : PawColors.sageDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _RestAdviceCard(advice: restAdvice),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Goals',
            icon: PhosphorIconsRegular.trophy,
            index: 0,
            trailing: TextButton.icon(
              onPressed: () => showTrainingGoalForm(context, pet: pet),
              icon: const PhosphorIcon(PhosphorIconsBold.plus, size: 16),
              label: const Text('Add goal'),
            ),
            child: goals.isEmpty
                ? const Text(
                    'No training goals yet. Tap “Add goal” to track progress '
                    'toward a target skill level.',
                  )
                : Column(
                    children: [
                      for (var i = 0; i < goals.length; i++) ...[
                        if (i > 0) const SizedBox(height: 14),
                        _GoalRow(
                          goal: goals[i],
                          onEdit: () => showTrainingGoalForm(
                            context,
                            pet: pet,
                            existing: goals[i],
                          ),
                          onDelete: () => _deleteGoal(context, goals[i]),
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          if (entries.isEmpty)
            ModuleEmpty(
              title: 'No training sessions yet',
              message:
                  'Log short, positive sessions for ${pet.name} to track '
                  'progress and celebrate milestones.',
              actionLabel: 'Log session',
              onAction: () => showTrainingEntryForm(context, pet: pet),
            )
          else ...[
            if (skillProgress != null) ...[
              ModuleSection(
                title: 'Skill progress',
                icon: PhosphorIconsRegular.chartLineUp,
                index: 1,
                trailing: StatusPill(
                  label: skillProgress.suggestedLevel.label,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      skillProgress.skill,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    ModuleProgress(
                      label:
                          '${skillProgress.sessions} '
                          '${skillProgress.sessions == 1 ? 'session' : 'sessions'}'
                          ' · Best '
                          '${(skillProgress.bestSuccessRate * 100).round()}%',
                      ratio: skillProgress.averageSuccessRate,
                      valueText:
                          '${(skillProgress.averageSuccessRate * 100).round()}% avg',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _skillSummaryLine(skillProgress),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            ModuleSection(
              title: 'Milestones',
              icon: PhosphorIconsRegular.sparkle,
              index: 2,
              child: milestones.isEmpty
                  ? const Text(
                      'No milestones marked yet. Toggle “Mark as milestone” '
                      'when logging a breakthrough.',
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < milestones.length; i++) ...[
                          if (i > 0) const SizedBox(height: 10),
                          ModuleEntryTile(
                            icon: PhosphorIconsRegular.trophy,
                            index: i,
                            title: milestones[i].skill,
                            subtitle:
                                '${moduleDateLabel(milestones[i].trainedAt)}'
                                ' · ${milestones[i].category.label}'
                                ' · ${(milestones[i].successRate * 100).round()}%',
                            pillLabel: 'Milestone',
                            pillColor: isDark
                                ? PawColors.darkSage
                                : PawColors.sageDeep,
                            onDelete: () =>
                                _deleteEntry(context, milestones[i]),
                          ),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            ModuleSection(
              title: 'Session history',
              icon: PhosphorIconsRegular.clockCounterClockwise,
              index: 3,
              child: Column(
                children: [
                  for (var i = 0; i < entries.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    ModuleEntryTile(
                      icon: entries[i].isMilestone
                          ? PhosphorIconsRegular.trophy
                          : PhosphorIconsRegular.pawPrint,
                      index: i,
                      title: entries[i].skill,
                      subtitle: _sessionSubtitle(entries[i]),
                      pillLabel:
                          '${(entries[i].successRate * 100).round()}%',
                      pillColor:
                          _successColor(entries[i].successRate, isDark),
                      onDelete: () => _deleteEntry(context, entries[i]),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _skillSummaryLine(SkillProgress progress) {
    final parts = <String>[
      'Suggested level: ${progress.suggestedLevel.label}',
    ];
    if (progress.lastTrainedAt != null) {
      parts.add('Last trained ${moduleDateLabel(progress.lastTrainedAt!)}');
    }
    if (TrainingPlanner.shouldLevelUp(
      averageSuccessRate: progress.averageSuccessRate,
      sessionsAtLevel: progress.sessions,
    )) {
      parts.add('Ready to progress');
    }
    return parts.join(' · ');
  }

  String _sessionSubtitle(TrainingEntryRecord entry) {
    final parts = <String>[
      moduleDateLabel(entry.trainedAt),
      entry.category.label,
      '${entry.durationMinutes} min',
    ];
    final notes = entry.notes?.trim();
    if (notes != null && notes.isNotEmpty) parts.add(notes);
    return parts.join(' · ');
  }

  Color _successColor(double rate, bool isDark) {
    if (rate >= 0.8) {
      return isDark ? PawColors.darkSage : PawColors.sageDeep;
    }
    if (rate >= 0.5) {
      return isDark ? PawColors.apricot : PawColors.navy;
    }
    return isDark ? PawColors.darkCoralText : PawColors.coralDeep;
  }

  Future<void> _deleteGoal(
    BuildContext context,
    TrainingGoalRecord goal,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete training goal?',
      message: '“${goal.skill}” will be removed from your goals.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteTrainingGoal(goal.id);
    if (context.mounted) showModuleSnack(context, 'Training goal deleted.');
  }

  Future<void> _deleteEntry(
    BuildContext context,
    TrainingEntryRecord entry,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete training session?',
      message:
          'This ${entry.skill} session from '
          '${moduleDateLabel(entry.trainedAt)} will be removed.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteTrainingEntry(entry.id);
    if (context.mounted) showModuleSnack(context, 'Training session deleted.');
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({
    required this.goal,
    required this.onEdit,
    required this.onDelete,
  });

  final TrainingGoalRecord goal;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final targetDate = goal.targetDate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ModuleProgress(
          label: '${goal.skill} · ${goal.category.label}',
          ratio: goal.progressRatio,
          valueText: '${goal.currentLevel.label} → ${goal.targetLevel.label}',
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                targetDate == null
                    ? 'No target date'
                    : 'Target: ${moduleDateLabel(targetDate)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            IconButton(
              tooltip: 'Edit ${goal.skill}',
              onPressed: onEdit,
              icon: const PhosphorIcon(
                PhosphorIconsRegular.pencilSimple,
                size: 18,
              ),
            ),
            IconButton(
              tooltip: 'Delete ${goal.skill}',
              onPressed: onDelete,
              icon: const PhosphorIcon(
                PhosphorIconsRegular.trash,
                size: 18,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RestAdviceCard extends StatelessWidget {
  const _RestAdviceCard({required this.advice});

  final String advice;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? PawColors.darkSage : PawColors.sageDeep;
    final bg = isDark ? PawColors.darkSageSoft : PawColors.sageSoft;

    return FadeSlideEntrance(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: PawTheme.cardDecoration(
          context,
          color: bg,
          borderColor: fg.withValues(alpha: isDark ? 0.35 : 0.25),
          elevated: false,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PhosphorIcon(PhosphorIconsRegular.sun, size: 22, color: fg),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pacing & rest',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    advice,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
