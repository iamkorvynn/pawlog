import 'package:material_ui/material_ui.dart';

import '../domain/logic/cost_tracker.dart';
import '../domain/logic/grooming_planner.dart';
import '../domain/logic/grooming_stats.dart';
import '../domain/models/grooming.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'grooming_forms.dart';

/// Recurring grooming plans, seasonal coat tips, and session history for one
/// pet.
class GroomingScreen extends StatelessWidget {
  const GroomingScreen({super.key, required this.petId});

  final int petId;

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final pet = controller.petById(petId);
    if (pet == null) {
      return const ModuleScaffold(
        title: 'Grooming',
        body: ModuleEmpty(
          title: 'Pet not found',
          message: 'This pet may have been deleted.',
        ),
      );
    }

    final plans = controller.groomingPlansForPet(petId);
    final logs = controller.groomingLogsForPet(petId);
    final now = controller.now;
    final summary = GroomingStats.summarize(logs, now);
    final overdue = GroomingPlanner.overduePlans(plans, now);
    final currencyCode = controller.preferences.currencyCode;
    final tipCoat = plans.isNotEmpty ? plans.first.coatType : CoatType.medium;
    final tip = GroomingPlanner.seasonalTip(
      coatType: tipCoat,
      month: now.month,
    );

    return ModuleScaffold(
      title: 'Grooming — ${pet.name}',
      fabLabel: 'Add plan',
      onFab: () => showGroomingPlanForm(context, pet: pet),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Sessions',
                  value: summary.totalSessions,
                  icon: PhosphorIconsRegular.scissors,
                  accentBg: PawColors.coralSoft,
                  accentFg: PawColors.coralDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Total cost',
                  value: null,
                  valueText: CostTracker.formatMoney(
                    summary.totalCost,
                    currencyCode,
                  ),
                  icon: PhosphorIconsRegular.chartBar,
                  accentBg: PawColors.sageSoft,
                  accentFg: PawColors.sageDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Overdue',
                  value: overdue.length,
                  icon: PhosphorIconsRegular.warningCircle,
                  accentBg: PawColors.apricotSoft,
                  accentFg:
                      overdue.isNotEmpty ? PawColors.clay : PawColors.navy,
                  valueColor: overdue.isNotEmpty ? PawColors.clay : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Seasonal tip · ${tipCoat.label} coat',
            icon: PhosphorIconsRegular.sparkle,
            child: Text(
              tip,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 16),
          if (plans.isEmpty)
            ModuleEmpty(
              title: 'No grooming plans yet',
              message:
                  'Add a grooming plan to track due dates and coat-care '
                  'intervals for ${pet.name}.',
              actionLabel: 'Add plan',
              onAction: () => showGroomingPlanForm(context, pet: pet),
            )
          else
            ModuleSection(
              title: 'Grooming plans',
              icon: PhosphorIconsRegular.scissors,
              index: 1,
              child: Column(
                children: [
                  for (var i = 0; i < plans.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _GroomingPlanTile(
                      plan: plans[i],
                      index: i,
                      now: now,
                      onLogSession: () => showGroomingLogForm(
                        context,
                        pet: pet,
                        plan: plans[i],
                      ),
                      onEdit: () => showGroomingPlanForm(
                        context,
                        pet: pet,
                        existing: plans[i],
                      ),
                      onDelete: () => _deletePlan(context, plans[i]),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Session history',
            icon: PhosphorIconsRegular.clockCounterClockwise,
            index: 2,
            trailing: TextButton.icon(
              onPressed: () => showGroomingLogForm(context, pet: pet),
              icon: const PhosphorIcon(PhosphorIconsBold.plus, size: 16),
              label: const Text('Log'),
            ),
            child: logs.isEmpty
                ? ModuleEmpty(
                    title: 'No sessions logged yet',
                    message:
                        'Record ${pet.name}\'s grooming visits to track costs, '
                        'groomers, and next due dates.',
                    actionLabel: 'Log session',
                    onAction: () => showGroomingLogForm(context, pet: pet),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < logs.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        ModuleEntryTile(
                          icon: PhosphorIconsRegular.scissors,
                          index: i,
                          title: _logTitle(logs[i], currencyCode),
                          subtitle: _logSubtitle(logs[i]),
                          onDelete: () => _deleteLog(context, logs[i]),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  String _logTitle(GroomingLogRecord log, String currencyCode) {
    final cost = log.cost;
    if (cost == null) return log.service.label;
    return '${log.service.label} · '
        '${CostTracker.formatMoney(cost, currencyCode)}';
  }

  String _logSubtitle(GroomingLogRecord log) {
    final parts = <String>[moduleDateLabel(log.groomedAt)];
    if (log.groomerName != null) parts.add(log.groomerName!);
    if (log.nextDueAt != null) {
      parts.add('next ${moduleDateLabel(log.nextDueAt!)}');
    }
    if (log.notes != null) parts.add(log.notes!);
    return parts.join(' · ');
  }

  Future<void> _deletePlan(
    BuildContext context,
    GroomingPlanRecord plan,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete grooming plan?',
      message:
          '“${plan.service.label}” will be removed from recurring plans. '
          'Logged sessions will be kept.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteGroomingPlan(plan.id);
    if (context.mounted) showModuleSnack(context, 'Grooming plan deleted.');
  }

  Future<void> _deleteLog(
    BuildContext context,
    GroomingLogRecord log,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete grooming session?',
      message: 'This grooming history entry will be removed.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteGroomingLog(log.id);
    if (context.mounted) showModuleSnack(context, 'Grooming session deleted.');
  }
}

class _GroomingPlanTile extends StatelessWidget {
  const _GroomingPlanTile({
    required this.plan,
    required this.index,
    required this.now,
    required this.onLogSession,
    required this.onEdit,
    required this.onDelete,
  });

  final GroomingPlanRecord plan;
  final int index;
  final DateTime now;
  final VoidCallback onLogSession;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final status = GroomingPlanner.dueStatus(plan: plan, now: now);
    final days = GroomingPlanner.daysUntilDue(plan: plan, now: now);
    final subtitleParts = <String>[
      '${plan.coatType.label} coat · every ${plan.intervalDays}d',
      'due ${moduleDateLabel(plan.nextDueAt)} (${_relativeDays(days)})',
    ];
    if (plan.lastGroomedAt != null) {
      subtitleParts.add('last ${moduleDateLabel(plan.lastGroomedAt!)}');
    }

    final pillLabel = plan.isActive ? status.label : 'Inactive';
    final pillColor = !plan.isActive
        ? PawColors.navy
        : switch (status) {
            GroomingDueStatus.overdue => PawColors.clay,
            GroomingDueStatus.dueToday => PawColors.coralDeep,
            GroomingDueStatus.dueSoon => PawColors.navy,
            GroomingDueStatus.scheduled => PawColors.sageDeep,
          };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ModuleEntryTile(
          icon: PhosphorIconsRegular.scissors,
          index: index,
          title: plan.service.label,
          subtitle: subtitleParts.join(' · '),
          pillLabel: pillLabel,
          pillColor: pillColor,
          onTap: onEdit,
          onDelete: onDelete,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: onLogSession,
                icon: const PhosphorIcon(PhosphorIconsBold.check, size: 18),
                label: const Text('Log session'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Edit plan',
              onPressed: onEdit,
              icon: const PhosphorIcon(
                PhosphorIconsRegular.pencilSimple,
                size: 20,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _relativeDays(int days) {
    if (days == 0) return 'today';
    if (days == 1) return 'in 1 day';
    if (days > 1) return 'in $days days';
    if (days == -1) return '1 day ago';
    return '${-days} days ago';
  }
}
