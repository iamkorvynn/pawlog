import 'package:material_ui/material_ui.dart';

import '../domain/logic/bulk_care.dart';
import '../domain/logic/date_utils.dart';
import '../domain/logic/household_dashboard.dart';
import '../domain/models/due_status.dart';
import '../domain/models/household.dart';
import '../domain/models/pet_records.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../theme/pawlog_theme.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/module_widgets.dart';
import '../widgets/paw_icons.dart';
import '../widgets/pet_photo.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'household_forms.dart';
import 'pet_detail_screen.dart';

/// Multi-pet household overview with attention queue, 7-day workload bars,
/// species breakdown, and bulk care selection.
class HouseholdScreen extends StatefulWidget {
  const HouseholdScreen({super.key});

  @override
  State<HouseholdScreen> createState() => _HouseholdScreenState();
}

class _HouseholdScreenState extends State<HouseholdScreen> {
  final Set<int> _selectedScheduleIds = <int>{};

  String _dayLabel(DateTime day, DateTime now) {
    final delta = PawDateUtils.daysBetween(now, day);
    if (delta == 0) return 'Today';
    if (delta == 1) return 'Tomorrow';
    return '${PawDateUtils.formatWeekdayShort(day)} · '
        '${PawDateUtils.formatMonthDay(day)}';
  }

  void _toggleTask(int scheduleId, bool? checked) {
    setState(() {
      if (checked == true) {
        _selectedScheduleIds.add(scheduleId);
      } else {
        _selectedScheduleIds.remove(scheduleId);
      }
    });
  }

  void _toggleSelectAll(List<ScheduledTask> actionable, bool allSelected) {
    setState(() {
      if (allSelected) {
        _selectedScheduleIds.clear();
      } else {
        _selectedScheduleIds
          ..clear()
          ..addAll(actionable.map((task) => task.schedule.id));
      }
    });
  }

  Future<void> _openBulkCare(
    BuildContext context,
    List<ScheduledTask> selectedTasks,
    BulkAction action,
  ) async {
    await showBulkCareSheet(
      context,
      tasks: selectedTasks,
      initialAction: action,
    );
    if (!context.mounted) return;
    final activeIds = PawLogScope.of(context)
        .activeTasks
        .where((task) => task.status.isActionable)
        .map((task) => task.schedule.id)
        .toSet();
    setState(() {
      _selectedScheduleIds.retainAll(activeIds);
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pets = controller.pets;
    final summaries = controller.petSummaries;
    final activeTasks = controller.activeTasks;
    final now = controller.now;

    final summary = HouseholdDashboard.summarize(
      pets: pets,
      summaries: summaries,
      tasks: activeTasks,
    );

    if (summary.isEmpty) {
      return const ModuleScaffold(
        title: 'Household',
        body: ModuleEmpty(
          title: 'No pets in your household yet',
          message:
              'Add your first pet from the Pets tab to see household care '
              'stats, workload forecasts, and bulk actions here.',
        ),
      );
    }

    final attentionPets = HouseholdDashboard.petsNeedingAttention(summaries);
    final workload = HouseholdDashboard.workloadByDay(activeTasks, now, 7);
    final maxWorkload = workload.values.fold<int>(
      0,
      (best, count) => count > best ? count : best,
    );

    final actionableTasks = BulkCare.selectableTasks(activeTasks)
        .where((task) => task.status.isActionable)
        .toList();
    final selectedTasks = actionableTasks
        .where((task) => _selectedScheduleIds.contains(task.schedule.id))
        .toList();
    final allSelected = actionableTasks.isNotEmpty &&
        selectedTasks.length == actionableTasks.length;

    final overdueColor = isDark ? PawColors.darkClay : PawColors.clay;
    final dueTodayColor =
        isDark ? PawColors.darkCoralText : PawColors.coralDeep;

    return ModuleScaffold(
      title: 'Household',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Active pets',
                  value: summary.activePets,
                  icon: PhosphorIconsRegular.pawPrint,
                  accentBg:
                      isDark ? PawColors.darkApricotSoft : PawColors.apricotSoft,
                  accentFg: isDark ? PawColors.apricot : PawColors.navy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Overdue',
                  value: summary.overdueTasks,
                  icon: PhosphorIconsRegular.warningCircle,
                  accentBg: isDark ? PawColors.darkClaySoft : PawColors.claySoft,
                  accentFg: overdueColor,
                  valueColor: summary.overdueTasks > 0 ? overdueColor : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Due today',
                  value: summary.dueTodayTasks,
                  icon: PhosphorIconsRegular.clock,
                  accentBg:
                      isDark ? PawColors.darkApricotSoft : PawColors.coralSoft,
                  accentFg: dueTodayColor,
                ),
              ),
            ],
          ),
          if (summary.speciesCounts.isNotEmpty) ...[
            const SizedBox(height: 16),
            ModuleSection(
              title: 'Species breakdown',
              icon: PhosphorIconsRegular.house,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in summary.speciesCounts.entries)
                    Chip(
                      avatar: PhosphorIcon(
                        PawIcons.species(entry.key),
                        size: 16,
                      ),
                      label: Text('${entry.key.label} · ${entry.value}'),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Pets needing attention',
            icon: PhosphorIconsRegular.warningCircle,
            index: 1,
            child: attentionPets.isEmpty
                ? Text(
                    'All active pets are caught up with their care schedules.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < attentionPets.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _AttentionPetRow(
                          summary: attentionPets[i],
                          overdueColor: overdueColor,
                          onTap: () => Navigator.of(context).push(
                            PawPageRoute(
                              builder: (_) => PetDetailScreen(
                                petId: attentionPets[i].pet.id,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Next 7 days workload',
            icon: PhosphorIconsRegular.calendarCheck,
            index: 2,
            child: Column(
              children: [
                for (final entry in workload.entries) ...[
                  ModuleProgress(
                    label: _dayLabel(entry.key, now),
                    ratio: maxWorkload == 0 ? 0.0 : entry.value / maxWorkload,
                    valueText:
                        '${entry.value} ${entry.value == 1 ? 'task' : 'tasks'}',
                  ),
                  if (entry.key != workload.keys.last)
                    const SizedBox(height: 12),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Bulk care',
            icon: PhosphorIconsRegular.checkCircle,
            index: 3,
            trailing: actionableTasks.isEmpty
                ? null
                : TextButton(
                    onPressed: () =>
                        _toggleSelectAll(actionableTasks, allSelected),
                    child: Text(allSelected ? 'Clear all' : 'Select all'),
                  ),
            child: actionableTasks.isEmpty
                ? Text(
                    'No overdue or due-today tasks right now.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < actionableTasks.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                        Builder(
                          builder: (context) {
                            final task = actionableTasks[i];
                            final selected = _selectedScheduleIds
                                .contains(task.schedule.id);
                            final isOverdue = task.status == DueStatus.overdue;
                            return CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              value: selected,
                              onChanged: (checked) =>
                                  _toggleTask(task.schedule.id, checked),
                              title: Text(
                                task.schedule.displayTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                '${task.pet.name} · '
                                '${PawDateUtils.formatRelativeDue(task.daysDelta)}',
                              ),
                              secondary: StatusPill(
                                label: task.status.label,
                                color: isOverdue ? overdueColor : dueTodayColor,
                              ),
                            );
                          },
                        ),
                      ],
                      const SizedBox(height: 14),
                      BulkActionButtons(
                        count: selectedTasks.length,
                        onAction: (action) =>
                            _openBulkCare(context, selectedTasks, action),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _AttentionPetRow extends StatelessWidget {
  const _AttentionPetRow({
    required this.summary,
    required this.overdueColor,
    required this.onTap,
  });

  final PetWithSummary summary;
  final Color overdueColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pet = summary.pet;
    final overdueText = summary.overdueCount == 1
        ? '1 overdue'
        : '${summary.overdueCount} overdue';
    final parts = <String>[overdueText];
    if (summary.dueTodayCount > 0) {
      parts.add('${summary.dueTodayCount} due today');
    }

    return BouncyPress(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: PawTheme.cardDecoration(context, elevated: false),
        child: Row(
          children: [
            PetAvatar(
              species: pet.species,
              photoPath: pet.photoPath,
              size: 42,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pet.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    parts.join(' · '),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            StatusPill(label: overdueText, color: overdueColor),
            const SizedBox(width: 6),
            const PhosphorIcon(PhosphorIconsRegular.caretRight, size: 18),
          ],
        ),
      ),
    );
  }
}
