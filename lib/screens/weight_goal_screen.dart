import 'package:material_ui/material_ui.dart';

import '../domain/logic/body_condition_trends.dart';
import '../domain/logic/weight_goal_calculator.dart';
import '../domain/models/app_preferences.dart';
import '../domain/models/body_condition.dart';
import '../domain/models/pet_records.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'weight_goal_forms.dart';

/// Weight goal progress, body-condition trend summary, and weight history for
/// one pet.
class WeightGoalScreen extends StatelessWidget {
  const WeightGoalScreen({super.key, required this.petId});

  final int petId;

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final pet = controller.petById(petId);
    if (pet == null) {
      return const ModuleScaffold(
        title: 'Weight & goals',
        body: ModuleEmpty(
          title: 'Pet not found',
          message: 'This pet may have been deleted.',
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unit = controller.weightUnit;
    final now = controller.now;
    final weights = controller.weightsForPet(petId);
    final weightTrend = controller.weightTrendForPet(petId);
    final activeGoal = controller.activeWeightGoalForPet(petId);
    final bcsEntries = List<BodyConditionEntry>.from(
      controller.bodyConditionForPet(petId),
    )..sort((a, b) {
        final cmp = b.recordedAt.compareTo(a.recordedAt);
        if (cmp != 0) return cmp;
        return b.id.compareTo(a.id);
      });
    final bcsSummary = BodyConditionTrends.summarize(bcsEntries);
    final currentKg = weightTrend.latestKg ?? pet.weightKg;

    return ModuleScaffold(
      title: 'Weight & goals — ${pet.name}',
      fabLabel: 'Add BCS',
      onFab: () => showBodyConditionForm(context, pet: pet),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Current',
                  value: null,
                  valueText: (currentKg != null &&
                          currentKg.isFinite &&
                          currentKg > 0)
                      ? unit.format(currentKg)
                      : '—',
                  icon: PhosphorIconsRegular.scales,
                  accentBg: isDark
                      ? PawColors.darkApricotSoft
                      : PawColors.apricotSoft,
                  accentFg: isDark ? PawColors.darkOnSurface : PawColors.navy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Target',
                  value: null,
                  valueText: activeGoal != null
                      ? unit.format(activeGoal.targetWeightKg)
                      : '—',
                  icon: PhosphorIconsRegular.chartLineUp,
                  accentBg:
                      isDark ? PawColors.darkSageSoft : PawColors.sageSoft,
                  accentFg: isDark ? PawColors.darkSage : PawColors.sageDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'BCS latest',
                  value: null,
                  valueText: bcsSummary.latest != null
                      ? '${bcsSummary.latest!.score}/9'
                      : '—',
                  icon: PhosphorIconsRegular.heartbeat,
                  accentBg: isDark
                      ? PawColors.darkApricotSoft
                      : PawColors.coralSoft,
                  accentFg:
                      isDark ? PawColors.darkCoralText : PawColors.coralDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _GoalSection(
            pet: pet,
            goal: activeGoal,
            currentKg: currentKg,
            weights: weights,
            unit: unit,
            now: now,
            onSetGoal: () => showWeightGoalForm(context, pet: pet),
            onDeleteGoal: activeGoal == null
                ? null
                : () => _deleteGoal(context, activeGoal),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Body condition trend',
            icon: PhosphorIconsRegular.heartbeat,
            index: 1,
            trailing: TextButton.icon(
              onPressed: () => showBodyConditionForm(context, pet: pet),
              icon: const PhosphorIcon(PhosphorIconsBold.plus, size: 16),
              label: const Text('Add BCS'),
            ),
            child: bcsEntries.isEmpty
                ? ModuleEmpty(
                    title: 'No BCS entries yet',
                    message:
                        'Log a 1–9 body condition score to follow ${pet.name}\'s '
                        'condition trend over time.',
                    actionLabel: 'Add BCS',
                    onAction: () => showBodyConditionForm(context, pet: pet),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _MetricRow(
                        label: 'Average score',
                        value: bcsSummary.average != null
                            ? '${bcsSummary.average!.toStringAsFixed(1)}/9'
                            : '—',
                      ),
                      const SizedBox(height: 8),
                      _MetricRow(
                        label: 'Latest',
                        value: bcsSummary.latest != null
                            ? '${bcsSummary.latest!.score}/9 · ${bcsSummary.latest!.label}'
                            : '—',
                      ),
                      const SizedBox(height: 8),
                      _MetricRow(
                        label: 'Trend',
                        value: _bcsTrendLabel(
                          bcsSummary.count,
                          bcsSummary.trend,
                        ),
                      ),
                      if (bcsSummary.needsAttention) ...[
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PhosphorIcon(
                              PhosphorIconsRegular.warningCircle,
                              size: 18,
                              color: isDark
                                  ? PawColors.darkClay
                                  : PawColors.clay,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Latest score is outside the 4–5 ideal range. '
                                'Consider checking in with your vet.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: isDark
                                          ? PawColors.darkClay
                                          : PawColors.clay,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 14),
                      for (var i = 0; i < bcsEntries.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        ModuleEntryTile(
                          icon: PhosphorIconsRegular.heartbeat,
                          index: i,
                          title:
                              '${bcsEntries[i].score.score}/9 · ${bcsEntries[i].score.label}',
                          subtitle:
                              '${moduleDateLabel(bcsEntries[i].recordedAt)}'
                              '${bcsEntries[i].notes != null ? ' · ${bcsEntries[i].notes}' : ''}',
                          pillLabel: bcsEntries[i].score.isIdeal
                              ? 'Ideal'
                              : (bcsEntries[i].score.needsAttention
                                  ? 'Attention'
                                  : 'Monitor'),
                          pillColor: _bcsColor(bcsEntries[i].score, isDark),
                          onDelete: () =>
                              _deleteBcs(context, bcsEntries[i]),
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Weight history',
            icon: PhosphorIconsRegular.clockCounterClockwise,
            index: 2,
            child: weights.isEmpty
                ? ModuleEmpty(
                    title: 'No weight entries yet',
                    message:
                        'Logged weights for ${pet.name} will appear here '
                        'along with any recorded BCS score.',
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (weightTrend.hasTrend) ...[
                        _MetricRow(
                          label: weightTrend.direction.label,
                          value: weightTrend.deltaKg != null
                              ? unit.formatDelta(weightTrend.deltaKg!)
                              : '—',
                        ),
                        const SizedBox(height: 12),
                      ],
                      for (var i = 0; i < weights.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _WeightHistoryTile(
                          entry: weights[i],
                          unit: unit,
                          index: i,
                          onDelete: () =>
                              _deleteWeight(context, weights[i], unit),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  String _bcsTrendLabel(int count, int trend) {
    if (count < 2) return 'Need 2+ entries';
    if (trend == 0) return 'Steady';
    return trend > 0 ? '+$trend points' : '$trend points';
  }

  Future<void> _deleteGoal(
    BuildContext context,
    WeightGoalRecord goal,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete weight goal?',
      message: 'This active weight goal will be removed.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteWeightGoal(goal.id);
    if (context.mounted) showModuleSnack(context, 'Weight goal deleted.');
  }

  Future<void> _deleteBcs(
    BuildContext context,
    BodyConditionEntry entry,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete BCS entry?',
      message:
          'Score ${entry.score.score}/9 (${entry.score.label}) will be removed.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteBodyConditionEntry(entry.id);
    if (context.mounted) showModuleSnack(context, 'BCS entry deleted.');
  }

  Future<void> _deleteWeight(
    BuildContext context,
    WeightEntryRecord entry,
    WeightUnit unit,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete weight entry?',
      message:
          '${unit.format(entry.weightKg, decimals: 2)} logged on '
          '${moduleDateLabel(entry.recordedAt)} will be removed.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteWeightEntry(entry.id);
    if (context.mounted) showModuleSnack(context, 'Weight entry deleted.');
  }
}

class _GoalSection extends StatelessWidget {
  const _GoalSection({
    required this.pet,
    required this.goal,
    required this.currentKg,
    required this.weights,
    required this.unit,
    required this.now,
    required this.onSetGoal,
    required this.onDeleteGoal,
  });

  final PetRecord pet;
  final WeightGoalRecord? goal;
  final double? currentKg;
  final List<WeightEntryRecord> weights;
  final WeightUnit unit;
  final DateTime now;
  final VoidCallback onSetGoal;
  final VoidCallback? onDeleteGoal;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeGoal = goal;

    return ModuleSection(
      title: 'Weight goal',
      icon: PhosphorIconsRegular.chartLineUp,
      trailing: activeGoal == null
          ? TextButton.icon(
              onPressed: onSetGoal,
              icon: const PhosphorIcon(PhosphorIconsBold.plus, size: 16),
              label: const Text('Set goal'),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: onSetGoal,
                  child: const Text('New goal'),
                ),
                IconButton(
                  tooltip: 'Delete weight goal',
                  onPressed: onDeleteGoal,
                  icon: const PhosphorIcon(
                    PhosphorIconsRegular.trash,
                    size: 20,
                  ),
                ),
              ],
            ),
      child: activeGoal == null
          ? ModuleEmpty(
              title: 'No weight goal yet',
              message:
                  'Set a target weight to track ${pet.name}\'s progress and '
                  'see a projected target date.',
              actionLabel: 'Set goal',
              onAction: onSetGoal,
            )
          : _buildGoalContent(context, activeGoal, isDark),
    );
  }

  Widget _buildGoalContent(
    BuildContext context,
    WeightGoalRecord activeGoal,
    bool isDark,
  ) {
    final current = currentKg;
    if (current == null ||
        !current.isFinite ||
        current <= 0 ||
        !activeGoal.startWeightKg.isFinite ||
        activeGoal.startWeightKg <= 0 ||
        !activeGoal.targetWeightKg.isFinite ||
        activeGoal.targetWeightKg <= 0) {
      return Text(
        'Log a current weight for ${pet.name} to track progress toward '
        '${unit.format(activeGoal.targetWeightKg)}.',
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }

    final ratio = WeightGoalCalculator.progressRatio(
      startKg: activeGoal.startWeightKg,
      currentKg: current,
      targetKg: activeGoal.targetWeightKg,
    );
    final remainingKg = WeightGoalCalculator.remainingKg(
      currentKg: current,
      targetKg: activeGoal.targetWeightKg,
    );
    final weeklyRate = WeightGoalCalculator.weeklyRateKg(weights);
    final projectedDate = weeklyRate != null
        ? WeightGoalCalculator.projectedDateToTarget(
            currentKg: current,
            targetKg: activeGoal.targetWeightKg,
            weeklyRateKg: weeklyRate,
            now: now,
          )
        : null;
    final onTrack = WeightGoalCalculator.isOnTrack(
      goal: activeGoal,
      currentKg: current,
      now: now,
    );

    final remainingText = remainingKg.abs() < 0.01
        ? 'Goal reached'
        : '${unit.format(remainingKg.abs(), decimals: 2)} to '
            '${remainingKg < 0 ? 'lose' : 'gain'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ModuleProgress(
          label: 'Progress',
          ratio: ratio,
          valueText: '${(ratio * 100).round()}%',
        ),
        const SizedBox(height: 12),
        _MetricRow(
          label: 'Start → target',
          value:
              '${unit.format(activeGoal.startWeightKg)} → ${unit.format(activeGoal.targetWeightKg)}',
        ),
        const SizedBox(height: 8),
        _MetricRow(label: 'Remaining', value: remainingText),
        if (weeklyRate != null) ...[
          const SizedBox(height: 8),
          _MetricRow(
            label: 'Weekly rate',
            value: '${unit.formatDelta(weeklyRate)}/week',
          ),
        ],
        if (activeGoal.targetDate != null) ...[
          const SizedBox(height: 8),
          _MetricRow(
            label: 'Target date',
            value: moduleDateLabel(activeGoal.targetDate!),
          ),
        ],
        const SizedBox(height: 8),
        _MetricRow(
          label: 'Projected date',
          value: projectedDate != null
              ? moduleDateLabel(projectedDate)
              : (weeklyRate == null
                  ? 'Need 2+ days of data'
                  : 'Off current trend'),
        ),
        const SizedBox(height: 10),
        StatusPill(
          label: onTrack ? 'On track' : 'Needs attention',
          color: onTrack
              ? (isDark ? PawColors.darkSage : PawColors.sageDeep)
              : (isDark ? PawColors.darkCoralText : PawColors.coralDeep),
        ),
      ],
    );
  }
}

class _WeightHistoryTile extends StatelessWidget {
  const _WeightHistoryTile({
    required this.entry,
    required this.unit,
    required this.index,
    required this.onDelete,
  });

  final WeightEntryRecord entry;
  final WeightUnit unit;
  final int index;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bcs = BodyCondition.fromScore(entry.bodyConditionScore);
    final pillLabel = bcs != null
        ? 'BCS ${bcs.score} · ${bcs.label}'
        : (entry.bodyConditionScore != null
            ? 'BCS ${entry.bodyConditionScore}/9'
            : null);
    final pillColor = bcs != null ? _bcsColor(bcs, isDark) : null;

    return ModuleEntryTile(
      icon: PhosphorIconsRegular.scales,
      index: index,
      title: unit.format(entry.weightKg, decimals: 2),
      subtitle: '${moduleDateLabel(entry.recordedAt)}'
          '${entry.notes != null ? ' · ${entry.notes}' : ''}',
      pillLabel: pillLabel,
      pillColor: pillColor,
      onDelete: onDelete,
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(child: Text(label, style: textTheme.bodyMedium)),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

Color _bcsColor(BodyCondition score, bool isDark) {
  if (score.isIdeal) {
    return isDark ? PawColors.darkSage : PawColors.sageDeep;
  }
  if (score.needsAttention) {
    return isDark ? PawColors.darkClay : PawColors.clay;
  }
  return isDark ? PawColors.darkCoralText : PawColors.coralDeep;
}
