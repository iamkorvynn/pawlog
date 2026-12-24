import 'package:material_ui/material_ui.dart';

import '../domain/models/due_status.dart';
import '../domain/models/pet_records.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/empty_state.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/task_row.dart';
import '../domain/logic/reminder_digest.dart';
import 'add_edit_pet_screen.dart';
import 'reminders_screen.dart';
import 'form_sheets.dart';
import 'pet_detail_screen.dart';

/// Today checklist grouped into Overdue, Due today, and Upcoming across all
/// active pets.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final Set<int> _completingIds = {};

  Future<void> _completeTask(ScheduledTask task) async {
    final controller = PawLogScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final id = task.schedule.id;

    setState(() => _completingIds.add(id));
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final logId = await controller.completeSchedule(scheduleId: id);
    if (mounted) {
      setState(() => _completingIds.remove(id));
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '${task.schedule.careType.completedVerb} ${task.pet.name}.',
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => controller.undoCareLog(logId),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final grouped = controller.groupedActiveTasks;
    final overdue = grouped[DueStatus.overdue] ?? const [];
    final dueToday = grouped[DueStatus.dueToday] ?? const [];
    final upcoming = grouped[DueStatus.upcoming] ?? const [];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasAny = overdue.isNotEmpty || dueToday.isNotEmpty || upcoming.isNotEmpty;

    final digest = ReminderDigest.buildDigest(
      tasks: controller.activeTasks,
      date: controller.now,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(
            tooltip: 'Reminder digest',
            icon: const PhosphorIcon(PhosphorIconsRegular.bell, size: 22),
            onPressed: () => Navigator.of(context).push(
              PawPageRoute(builder: (_) => const RemindersScreen()),
            ),
          ),
        ],
      ),
      body: !hasAny
          ? controller.activePets.isEmpty
              ? EmptyState(
                  title: 'Nothing scheduled yet',
                  message:
                      'Add a pet and set up care schedules to see your daily checklist here.',
                  actionLabel: 'Add your first pet',
                  onAction: () => Navigator.of(context).push(
                    PawPageRoute(
                      builder: (_) => const AddEditPetScreen(),
                      slideFromBottom: true,
                    ),
                  ),
                )
              : EmptyState(
                  title: 'All clear',
                  message:
                      'Add a care schedule on any pet profile to track feeding, walks, medication, and more.',
                  actionLabel: 'Add schedule',
                  onAction: () => showCareScheduleSheet(
                    context,
                    petId: controller.activePets.first.id,
                  ),
                )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
              children: [
                FadeSlideEntrance(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? PawColors.darkApricotSoft
                          : PawColors.apricotSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const PhosphorIcon(
                          PhosphorIconsRegular.bell,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                digest.headline,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              if (digest.bodyLines.isNotEmpty)
                                Text(
                                  digest.bodyLines.first,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (overdue.isNotEmpty)
                  _GroupSection(
                    title: 'Overdue',
                    count: overdue.length,
                    color: isDark ? PawColors.darkClay : PawColors.clay,
                    icon: PhosphorIconsDuotone.warningCircle,
                    tasks: overdue,
                    completingIds: _completingIds,
                    onComplete: _completeTask,
                    onActions: (t) => showTaskActionsSheet(context, task: t),
                    onTapPet: (t) => Navigator.of(context).push(
                      PawPageRoute(
                        builder: (_) => PetDetailScreen(petId: t.pet.id),
                      ),
                    ),
                  ),
                if (dueToday.isNotEmpty)
                  _GroupSection(
                    title: 'Due today',
                    count: dueToday.length,
                    color:
                        isDark ? PawColors.darkCoralText : PawColors.coralDeep,
                    icon: PhosphorIconsDuotone.calendarCheck,
                    tasks: dueToday,
                    completingIds: _completingIds,
                    onComplete: _completeTask,
                    onActions: (t) => showTaskActionsSheet(context, task: t),
                    onTapPet: (t) => Navigator.of(context).push(
                      PawPageRoute(
                        builder: (_) => PetDetailScreen(petId: t.pet.id),
                      ),
                    ),
                  ),
                if (upcoming.isNotEmpty)
                  _GroupSection(
                    title: 'Upcoming',
                    count: upcoming.length,
                    color: isDark ? PawColors.darkSage : PawColors.sageDeep,
                    icon: PhosphorIconsDuotone.checkCircle,
                    tasks: upcoming,
                    completingIds: _completingIds,
                    onComplete: _completeTask,
                    onActions: (t) => showTaskActionsSheet(context, task: t),
                    onTapPet: (t) => Navigator.of(context).push(
                      PawPageRoute(
                        builder: (_) => PetDetailScreen(petId: t.pet.id),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _GroupSection extends StatelessWidget {
  const _GroupSection({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
    required this.tasks,
    required this.completingIds,
    required this.onComplete,
    required this.onActions,
    required this.onTapPet,
  });

  final String title;
  final int count;
  final Color color;
  final PhosphorIconData icon;
  final List<ScheduledTask> tasks;
  final Set<int> completingIds;
  final ValueChanged<ScheduledTask> onComplete;
  final ValueChanged<ScheduledTask> onActions;
  final ValueChanged<ScheduledTask> onTapPet;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PhosphorIcon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: textTheme.titleLarge?.copyWith(color: color),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontFamily: 'PublicSans',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...tasks.asMap().entries.map((entry) {
            final task = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FadeSlideEntrance(
                delay: Duration(milliseconds: (entry.key * 40).clamp(0, 200)),
                child: TaskRow(
                  task: task,
                  isCompleting: completingIds.contains(task.schedule.id),
                  onComplete: () => onComplete(task),
                  onActions: () => onActions(task),
                  onTapPet: () => onTapPet(task),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
