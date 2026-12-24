import 'package:material_ui/material_ui.dart';

import '../domain/logic/date_utils.dart';
import '../domain/logic/walk_calculator.dart';
import '../domain/logic/walk_stats.dart';
import '../domain/models/walk.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'walk_forms.dart';

/// Weekly walk stats, goal progress, and walk log for one pet.
class WalkScreen extends StatelessWidget {
  const WalkScreen({super.key, required this.petId});

  final int petId;

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final pet = controller.petById(petId);
    if (pet == null) {
      return const ModuleScaffold(
        title: 'Walks',
        body: ModuleEmpty(
          title: 'Pet not found',
          message: 'This pet may have been deleted.',
        ),
      );
    }

    final goals = controller.walkGoals
        .where((goal) => goal.petId == petId)
        .toList();
    final activeGoal = controller.activeWalkGoalForPet(petId);
    final walks = controller.walkLogsForPet(petId);
    final now = controller.now;
    final weekStart = PawDateUtils.startOfWeek(now);
    final weekSummary = WalkStats.summarizeWeek(walks, weekStart);

    return ModuleScaffold(
      title: 'Walks — ${pet.name}',
      fabLabel: 'Log walk',
      onFab: () => showWalkLogForm(context, pet: pet),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Walks / wk',
                  value: weekSummary.walkCount,
                  icon: PhosphorIconsRegular.personSimpleWalk,
                  accentBg: PawColors.coralSoft,
                  accentFg: PawColors.coralDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Km / wk',
                  value: null,
                  valueText: WalkCalculator.formatDistance(weekSummary.totalKm),
                  icon: PhosphorIconsRegular.chartLineUp,
                  accentBg: PawColors.sageSoft,
                  accentFg: PawColors.sageDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Min / wk',
                  value: weekSummary.totalMinutes,
                  icon: PhosphorIconsRegular.clock,
                  accentBg: PawColors.apricotSoft,
                  accentFg: PawColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (activeGoal == null)
            ModuleEmpty(
              title: 'No walk goal set',
              message:
                  'Set a weekly distance and duration goal to track '
                  '${pet.name}\'s exercise progress.',
              actionLabel: 'Set walk goal',
              onAction: () => showWalkGoalForm(context, pet: pet),
            )
          else
            _GoalProgressSection(
              goal: activeGoal,
              walks: walks,
              weekStart: weekStart,
              weekSummary: weekSummary,
              now: now,
              onEdit: () => showWalkGoalForm(
                context,
                pet: pet,
                existing: activeGoal,
              ),
              onDelete: () => _deleteGoal(context, activeGoal),
            ),
          if (goals.length > 1 || (goals.isNotEmpty && activeGoal == null)) ...[
            const SizedBox(height: 16),
            ModuleSection(
              title: 'Walk goals',
              icon: PhosphorIconsRegular.trophy,
              index: 1,
              trailing: TextButton.icon(
                onPressed: () => showWalkGoalForm(context, pet: pet),
                icon: const PhosphorIcon(PhosphorIconsBold.plus, size: 16),
                label: const Text('Add'),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < goals.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    ModuleEntryTile(
                      icon: PhosphorIconsRegular.trophy,
                      index: i,
                      title:
                          '${WalkCalculator.formatDistance(goals[i].weeklyDistanceKm)}'
                          ' · ${WalkCalculator.formatDuration(goals[i].weeklyMinutes)}',
                      subtitle:
                          '${goals[i].dailyWalks} walk${goals[i].dailyWalks == 1 ? '' : 's'}/day',
                      pillLabel: goals[i].isActive ? 'Active' : 'Inactive',
                      pillColor: goals[i].isActive
                          ? PawColors.sageDeep
                          : PawColors.navy,
                      onTap: () => showWalkGoalForm(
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
          ],
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Walk log',
            icon: PhosphorIconsRegular.clockCounterClockwise,
            index: 2,
            child: walks.isEmpty
                ? ModuleEmpty(
                    title: 'No walks logged yet',
                    message:
                        'Tap “Log walk” to record ${pet.name}\'s first outing '
                        'and track pace and distance.',
                    actionLabel: 'Log walk',
                    onAction: () => showWalkLogForm(context, pet: pet),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < walks.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        ModuleEntryTile(
                          icon: PhosphorIconsRegular.personSimpleWalk,
                          index: i,
                          title: _walkTitle(walks[i]),
                          subtitle: _walkSubtitle(walks[i]),
                          pillLabel: walks[i].intensity.label,
                          pillColor: switch (walks[i].intensity) {
                            WalkIntensity.gentle => PawColors.sageDeep,
                            WalkIntensity.moderate => PawColors.navy,
                            WalkIntensity.brisk => PawColors.coralDeep,
                            WalkIntensity.play => PawColors.clay,
                          },
                          onDelete: () => _deleteWalk(context, walks[i]),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  String _walkTitle(WalkLogRecord walk) {
    final parts = <String>[
      WalkCalculator.formatDistance(walk.distanceKm),
      WalkCalculator.formatDuration(walk.durationMinutes),
    ];
    final pace = walk.paceMinPerKm;
    if (pace != null) {
      parts.add('${pace.toStringAsFixed(1)} min/km');
    }
    return parts.join(' · ');
  }

  String _walkSubtitle(WalkLogRecord walk) {
    final parts = <String>[moduleDateTimeLabel(walk.startedAt)];
    if (walk.routeNotes != null) parts.add(walk.routeNotes!);
    if (walk.notes != null) parts.add(walk.notes!);
    return parts.join(' · ');
  }

  Future<void> _deleteGoal(
    BuildContext context,
    WalkGoalRecord goal,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete walk goal?',
      message: 'This weekly walk goal will be removed. This cannot be undone.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteWalkGoal(goal.id);
    if (context.mounted) showModuleSnack(context, 'Walk goal deleted.');
  }

  Future<void> _deleteWalk(
    BuildContext context,
    WalkLogRecord walk,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete walk log?',
      message: 'This walk entry will be removed.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteWalkLog(walk.id);
    if (context.mounted) showModuleSnack(context, 'Walk log deleted.');
  }
}

class _GoalProgressSection extends StatelessWidget {
  const _GoalProgressSection({
    required this.goal,
    required this.walks,
    required this.weekStart,
    required this.weekSummary,
    required this.now,
    required this.onEdit,
    required this.onDelete,
  });

  final WalkGoalRecord goal;
  final List<WalkLogRecord> walks;
  final DateTime weekStart;
  final WalkPeriodSummary weekSummary;
  final DateTime now;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final progress = WalkStats.goalProgress(
      goal: goal,
      walks: walks,
      weekStart: weekStart,
      now: now,
    );
    return ModuleSection(
      title: 'Weekly goal progress',
      icon: PhosphorIconsRegular.trophy,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Edit goal',
            onPressed: onEdit,
            icon: const PhosphorIcon(PhosphorIconsRegular.pencilSimple, size: 18),
          ),
          IconButton(
            tooltip: 'Delete goal',
            onPressed: onDelete,
            icon: const PhosphorIcon(PhosphorIconsRegular.trash, size: 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleProgress(
            label: 'Distance this week',
            ratio: progress.distanceRatio,
            valueText:
                '${WalkCalculator.formatDistance(weekSummary.totalKm)} / '
                '${WalkCalculator.formatDistance(goal.weeklyDistanceKm)}',
          ),
          const SizedBox(height: 12),
          ModuleProgress(
            label: 'Minutes this week',
            ratio: progress.minutesRatio,
            valueText:
                '${WalkCalculator.formatDuration(weekSummary.totalMinutes)} / '
                '${WalkCalculator.formatDuration(goal.weeklyMinutes)}',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Today: ${progress.walksToday} / ${goal.dailyWalks} '
                  'walk${goal.dailyWalks == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              if (progress.weeklyGoalMet)
                const StatusPill(
                  label: 'Weekly goal met',
                  color: PawColors.sageDeep,
                )
              else if (progress.dailyGoalMet)
                const StatusPill(
                  label: 'Daily goal met',
                  color: PawColors.sageDeep,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
