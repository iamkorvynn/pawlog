import 'package:material_ui/material_ui.dart';

import '../domain/logic/date_utils.dart';
import '../domain/models/care_type.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../theme/pawlog_theme.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/charts.dart';
import '../widgets/empty_state.dart';
import '../widgets/paw_icons.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'add_edit_pet_screen.dart';
import 'pet_detail_screen.dart';
import 'deep_stats_screen.dart';

/// History & Stats screen: completion counters, streak, per-care-type
/// breakdown bars, weight overview, and undoable care timeline.
class HistoryStatsScreen extends StatefulWidget {
  const HistoryStatsScreen({super.key});

  @override
  State<HistoryStatsScreen> createState() => _HistoryStatsScreenState();
}

class _HistoryStatsScreenState extends State<HistoryStatsScreen> {
  CareType? _filterType;

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final stats = controller.statsSummary(filterType: _filterType);
    final logs = _filterType == null
        ? controller.logs
        : controller.logs.where((l) => l.careType == _filterType).toList();
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final unit = controller.weightUnit;

    final petsWithWeight = controller.pets
        .where((p) => !p.isArchived && controller.weightsForPet(p.id).isNotEmpty)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('History & stats'),
        actions: [
          IconButton(
            tooltip: 'Deep stats',
            icon: const PhosphorIcon(
              PhosphorIconsRegular.chartLineUp,
              size: 22,
            ),
            onPressed: () => Navigator.of(context).push(
              PawPageRoute(builder: (_) => const DeepStatsScreen()),
            ),
          ),
        ],
      ),
      body: controller.logs.isEmpty && controller.pets.isEmpty
          ? EmptyState(
              title: 'No history yet',
              message:
                  'Log pet care to build streaks, weekly charts, and a complete health timeline.',
              actionLabel: 'Add your first pet',
              onAction: () => Navigator.of(context).push(
                PawPageRoute(
                  builder: (_) => const AddEditPetScreen(),
                  slideFromBottom: true,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
              children: [
                // 2x2 summary counters
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Completed',
                        value: stats.totalCompleted,
                        icon: PhosphorIconsDuotone.checkCircle,
                        accentBg: isDark
                            ? PawColors.darkSageSoft
                            : PawColors.sageSoft,
                        accentFg:
                            isDark ? PawColors.darkSage : PawColors.sageDeep,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(
                        label: 'Last 7 days',
                        value: stats.completedLast7Days,
                        icon: PhosphorIconsDuotone.chartBar,
                        accentBg: isDark
                            ? PawColors.darkApricotSoft
                            : PawColors.apricotSoft,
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
                        label: 'Streak',
                        value: stats.currentStreakDays,
                        icon: PhosphorIconsDuotone.fire,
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
                        label: 'Best streak',
                        value: stats.longestStreakDays,
                        icon: PhosphorIconsDuotone.trophy,
                        accentBg: isDark
                            ? PawColors.darkSurfaceHigh
                            : PawColors.cream,
                        accentFg: isDark ? PawColors.apricot : PawColors.navy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Care type filter chips
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: _filterType == null,
                          showCheckmark: false,
                          label: const Text('All'),
                          onSelected: (_) =>
                              setState(() => _filterType = null),
                        ),
                      ),
                      ...CareType.values.map((t) {
                        final selected = _filterType == t;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            selected: selected,
                            showCheckmark: false,
                            label: Text(t.shortLabel),
                            onSelected: (_) => setState(
                              () => _filterType = selected ? null : t,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Weekly bar chart
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: PawTheme.cardDecoration(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('WEEKLY ACTIVITY', style: textTheme.labelSmall),
                      const SizedBox(height: 10),
                      WeeklyCareBarChart(series: stats.weeklySeries),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Per-care-type breakdown bars
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: PawTheme.cardDecoration(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('BY CARE TYPE', style: textTheme.labelSmall),
                      const SizedBox(height: 12),
                      if (stats.countsByType.isEmpty)
                        Text(
                          'Complete a care task to see the breakdown.',
                          style: textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        )
                      else
                        ...CareType.values.map((type) {
                          final count = stats.countsByType[type] ?? 0;
                          final max = stats.maxByType == 0 ? 1 : stats.maxByType;
                          final ratio = count / max;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                PhosphorIcon(
                                  PawIcons.careType(type, duotone: true),
                                  size: 18,
                                  color: PawIcons.careForeground(
                                    type,
                                    isDark: isDark,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width: 72,
                                  child: Text(
                                    type.shortLabel,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: Container(
                                      height: 10,
                                      color: isDark
                                          ? PawColors.darkSurfaceLow
                                          : PawColors.cream,
                                      child: TweenAnimationBuilder<double>(
                                        tween: Tween<double>(
                                          begin: reduce ? ratio : 0,
                                          end: ratio,
                                        ),
                                        duration: reduce
                                            ? Duration.zero
                                            : const Duration(milliseconds: 520),
                                        curve: Curves.easeOutCubic,
                                        builder: (_, v, _) => Align(
                                          alignment: Alignment.centerLeft,
                                          child: FractionallySizedBox(
                                            widthFactor: v.clamp(0.0, 1.0),
                                            child: Container(
                                              color: PawIcons.careColor(type),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width: 28,
                                  child: Text(
                                    '$count',
                                    textAlign: TextAlign.right,
                                    style: textTheme.labelMedium,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),

                if (petsWithWeight.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('Weight overview', style: textTheme.titleLarge),
                  const SizedBox(height: 10),
                  ...petsWithWeight.map((pet) {
                    final trend = controller.weightTrendForPet(pet.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: BouncyPress(
                        onTap: () => Navigator.of(context).push(
                          PawPageRoute(
                            builder: (_) => PetDetailScreen(petId: pet.id),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: PawTheme.cardDecoration(context),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(pet.name, style: textTheme.titleSmall),
                                    Text(
                                      trend.direction.label,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    trend.latestKg == null
                                        ? '—'
                                        : unit.format(trend.latestKg!),
                                    style: textTheme.titleMedium,
                                  ),
                                  if (trend.deltaKg != null)
                                    Text(
                                      unit.formatDelta(trend.deltaKg!),
                                      style: textTheme.bodySmall,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],

                const SizedBox(height: 20),
                Text('Care timeline', style: textTheme.titleLarge),
                const SizedBox(height: 10),
                if (logs.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: PawTheme.cardDecoration(context, elevated: false),
                    child: Text(
                      'No care events logged for this filter yet.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  ...logs.map((log) {
                    final pet = controller.petById(log.petId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration:
                            PawTheme.cardDecoration(context, elevated: false),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? PawColors.darkSurfaceHigh
                                    : PawColors.cream,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: PhosphorIcon(
                                  PawIcons.careType(
                                    log.careType,
                                    duotone: true,
                                  ),
                                  size: 18,
                                  color: PawIcons.careForeground(
                                    log.careType,
                                    isDark: isDark,
                                  ),
                                ),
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
                                    [
                                      if (pet != null) pet.name,
                                      PawDateUtils.formatRelativePast(
                                        log.performedAt,
                                        now: controller.now,
                                      ),
                                    ].join(' · '),
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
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
}
