import 'package:material_ui/material_ui.dart';

import '../domain/logic/date_utils.dart';
import '../domain/models/due_status.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../theme/pawlog_theme.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/charts.dart';
import '../widgets/empty_state.dart';
import '../widgets/paw_illustrations.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import '../widgets/task_row.dart';
import 'add_edit_pet_screen.dart';
import 'care_hub_screen.dart';
import 'form_sheets.dart';
import 'pet_detail_screen.dart';

/// Home dashboard with greeting, 2x2 animated stat tiles, urgent care list,
/// today's preview, and animated weekly care bar chart.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onNavigateTab});

  final ValueChanged<int>? onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pets = controller.activePets;
    final overdueCount = controller.overdueCount;
    final dueTodayCount = controller.dueTodayCount;
    final doneTodayCount = controller.doneTodayCount;
    final stats = controller.statsSummary();
    final urgent = controller.activeTasks
        .where((t) => t.status == DueStatus.overdue)
        .toList();
    final todayTasks = controller.activeTasks
        .where((t) => t.status == DueStatus.dueToday)
        .toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              sliver: SliverToBoxAdapter(
                child: FadeSlideEntrance(
                  child: Row(
                    children: [
                      const PawMark(size: 32, color: PawColors.coral),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              PawDateUtils.greetingForHour(controller.now.hour),
                              style: textTheme.headlineMedium,
                            ),
                            Text(
                              PawDateUtils.formatShortDate(controller.now),
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Care hub',
                        onPressed: () => Navigator.of(context).push(
                          PawPageRoute(
                            builder: (_) => const CareHubScreen(),
                          ),
                        ),
                        icon: const PhosphorIcon(
                          PhosphorIconsRegular.heartbeat,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (pets.isEmpty && controller.pets.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  title: 'No pets yet',
                  message:
                      'Add your first companion to start scheduling care, logging weights, and tracking vet visits.',
                  actionLabel: 'Add your first pet',
                  onAction: () => Navigator.of(context).push(
                    PawPageRoute(
                      builder: (_) => const AddEditPetScreen(),
                      slideFromBottom: true,
                    ),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: FadeSlideEntrance(
                    delay: const Duration(milliseconds: 50),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: StatTile(
                                label: 'Pets',
                                value: pets.length,
                                icon: PhosphorIconsDuotone.pawPrint,
                                accentBg: isDark
                                    ? PawColors.darkApricotSoft
                                    : PawColors.apricotSoft,
                                accentFg:
                                    isDark ? PawColors.apricot : PawColors.navy,
                                onTap: () => onNavigateTab?.call(1),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: StatTile(
                                label: 'Due today',
                                value: dueTodayCount,
                                icon: PhosphorIconsDuotone.calendarCheck,
                                accentBg: isDark
                                    ? PawColors.darkSurfaceHigh
                                    : PawColors.coralSoft,
                                accentFg: isDark
                                    ? PawColors.darkCoralText
                                    : PawColors.coralDeep,
                                onTap: () => onNavigateTab?.call(2),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: StatTile(
                                label: 'Overdue',
                                value: overdueCount,
                                icon: PhosphorIconsDuotone.warningCircle,
                                accentBg: isDark
                                    ? PawColors.darkClaySoft
                                    : PawColors.claySoft,
                                accentFg: isDark
                                    ? PawColors.darkClay
                                    : PawColors.clay,
                                valueColor: overdueCount > 0
                                    ? (isDark
                                        ? PawColors.darkClay
                                        : PawColors.clay)
                                    : null,
                                onTap: () => onNavigateTab?.call(2),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: StatTile(
                                label: 'Done today',
                                value: doneTodayCount,
                                icon: PhosphorIconsDuotone.checkCircle,
                                accentBg: isDark
                                    ? PawColors.darkSageSoft
                                    : PawColors.sageSoft,
                                accentFg: isDark
                                    ? PawColors.darkSage
                                    : PawColors.sageDeep,
                                valueColor: doneTodayCount > 0
                                    ? (isDark
                                        ? PawColors.darkSage
                                        : PawColors.sageDeep)
                                    : null,
                                onTap: () => onNavigateTab?.call(3),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (urgent.isNotEmpty) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  sliver: SliverToBoxAdapter(
                    child: FadeSlideEntrance(
                      delay: const Duration(milliseconds: 100),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Needs attention',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleLarge,
                            ),
                          ),
                          TextButton(
                            onPressed: () => onNavigateTab?.call(2),
                            child: const Text('See all'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList.separated(
                    itemCount: urgent.take(3).length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final task = urgent[index];
                      return FadeSlideEntrance(
                        delay: Duration(milliseconds: 120 + index * 45),
                        child: TaskRow(
                          task: task,
                          onComplete: () => _completeWithUndo(context, task),
                          onActions: () =>
                              showTaskActionsSheet(context, task: task),
                          onTapPet: () => Navigator.of(context).push(
                            PawPageRoute(
                              builder: (_) =>
                                  PetDetailScreen(petId: task.pet.id),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              if (todayTasks.isNotEmpty) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  sliver: SliverToBoxAdapter(
                    child: FadeSlideEntrance(
                      delay: const Duration(milliseconds: 140),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Today's care",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleLarge,
                            ),
                          ),
                          TextButton(
                            onPressed: () => onNavigateTab?.call(2),
                            child: const Text('Checklist'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList.separated(
                    itemCount: todayTasks.take(3).length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final task = todayTasks[index];
                      return FadeSlideEntrance(
                        delay: Duration(milliseconds: 160 + index * 45),
                        child: TaskRow(
                          task: task,
                          onComplete: () => _completeWithUndo(context, task),
                          onActions: () =>
                              showTaskActionsSheet(context, task: task),
                          onTapPet: () => Navigator.of(context).push(
                            PawPageRoute(
                              builder: (_) =>
                                  PetDetailScreen(petId: task.pet.id),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
                sliver: SliverToBoxAdapter(
                  child: FadeSlideEntrance(
                    delay: const Duration(milliseconds: 190),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: PawTheme.cardDecoration(context),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'LAST 7 DAYS',
                                      style: textTheme.labelSmall,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Weekly care activity',
                                      style: textTheme.titleMedium,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? PawColors.darkSurfaceHigh
                                      : PawColors.cream,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const PhosphorIcon(
                                      PhosphorIconsDuotone.fire,
                                      size: 16,
                                      color: PawColors.coral,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${stats.currentStreakDays}d streak',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: isDark
                                            ? PawColors.cream
                                            : PawColors.navy,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          WeeklyCareBarChart(series: stats.weeklySeries),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _completeWithUndo(BuildContext context, dynamic task) async {
    final controller = PawLogScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final logId = await controller.completeSchedule(
      scheduleId: task.schedule.id,
    );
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
}
