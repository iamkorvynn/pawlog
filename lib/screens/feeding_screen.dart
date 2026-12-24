import 'package:material_ui/material_ui.dart';

import '../domain/logic/feeding_calculator.dart';
import '../domain/logic/meal_log_stats.dart';
import '../domain/models/feeding.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'feeding_forms.dart';

/// Feeding plans, portion calculator summary, and meal log for one pet.
class FeedingScreen extends StatelessWidget {
  const FeedingScreen({super.key, required this.petId});

  final int petId;

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final pet = controller.petById(petId);
    if (pet == null) {
      return const ModuleScaffold(
        title: 'Feeding',
        body: ModuleEmpty(
          title: 'Pet not found',
          message: 'This pet may have been deleted.',
        ),
      );
    }

    final plans = controller.feedingPlans
        .where((plan) => plan.petId == petId)
        .toList();
    final activePlan = controller.activeFeedingPlanForPet(petId);
    final meals = controller.mealLogsForPet(petId);
    final now = controller.now;
    final todaySummary = MealLogStats.summarizeDay(meals, now);
    final streakDays = MealLogStats.feedingStreakDays(meals, now);
    final weight = pet.weightKg;

    return ModuleScaffold(
      title: 'Feeding — ${pet.name}',
      fabLabel: 'Add meal',
      onFab: () => showMealLogForm(context, pet: pet),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Meals today',
                  value: todaySummary.mealCount,
                  icon: PhosphorIconsRegular.bowlFood,
                  accentBg: PawColors.coralSoft,
                  accentFg: PawColors.coralDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Grams today',
                  value: null,
                  valueText: '${todaySummary.totalGrams.toStringAsFixed(0)} g',
                  icon: PhosphorIconsRegular.scales,
                  accentBg: PawColors.apricotSoft,
                  accentFg: PawColors.navy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Streak days',
                  value: streakDays,
                  icon: PhosphorIconsRegular.fire,
                  accentBg: PawColors.sageSoft,
                  accentFg: PawColors.sageDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (activePlan == null)
            ModuleEmpty(
              title: 'No feeding plan yet',
              message:
                  'Add a feeding plan to calculate ${pet.name}\'s daily kcal, '
                  'meal portions, treat budget, and water target.',
              actionLabel: 'Add feeding plan',
              onAction: () => showFeedingPlanForm(context, pet: pet),
            )
          else
            _PortionCalculatorSection(
              petName: pet.name,
              weightKg: weight,
              plan: activePlan,
              onEditPlan: () => showFeedingPlanForm(
                context,
                pet: pet,
                existing: activePlan,
              ),
            ),
          if (plans.isNotEmpty) ...[
            const SizedBox(height: 16),
            ModuleSection(
              title: 'Feeding plans',
              icon: PhosphorIconsRegular.clipboardText,
              index: 1,
              trailing: TextButton.icon(
                onPressed: () => showFeedingPlanForm(context, pet: pet),
                icon: const PhosphorIcon(PhosphorIconsBold.plus, size: 16),
                label: const Text('Add'),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < plans.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    ModuleEntryTile(
                      icon: PhosphorIconsRegular.bowlFood,
                      index: i,
                      title: plans[i].foodName ?? 'Feeding plan',
                      subtitle: _planSubtitle(plans[i]),
                      pillLabel: plans[i].isActive ? 'Active' : 'Inactive',
                      pillColor: plans[i].isActive
                          ? PawColors.sageDeep
                          : PawColors.navy,
                      onTap: () => showFeedingPlanForm(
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
          ],
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Meal log',
            icon: PhosphorIconsRegular.clockCounterClockwise,
            index: 2,
            child: meals.isEmpty
                ? ModuleEmpty(
                    title: 'No meals logged yet',
                    message:
                        'Tap “Add meal” to record ${pet.name}\'s meals and '
                        'build a feeding streak.',
                    actionLabel: 'Add meal',
                    onAction: () => showMealLogForm(context, pet: pet),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < meals.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        ModuleEntryTile(
                          icon: PhosphorIconsRegular.bowlFood,
                          index: i,
                          title:
                              '${meals[i].foodName} · ${meals[i].grams.toStringAsFixed(0)} g'
                              '${meals[i].kcal != null ? ' · ${meals[i].kcal!.toStringAsFixed(0)} kcal' : ''}',
                          subtitle:
                              '${moduleDateTimeLabel(meals[i].fedAt)}'
                              '${meals[i].notes != null ? ' · ${meals[i].notes}' : ''}',
                          pillLabel: meals[i].mealType.label,
                          pillColor: switch (meals[i].mealType) {
                            MealType.breakfast => PawColors.coralDeep,
                            MealType.lunch => PawColors.navy,
                            MealType.dinner => PawColors.sageDeep,
                            MealType.snack => PawColors.clay,
                            MealType.other => PawColors.navy,
                          },
                          onDelete: () => _deleteMeal(context, meals[i]),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  String _planSubtitle(FeedingPlanRecord plan) {
    final parts = <String>[
      '${plan.mealsPerDay} meal${plan.mealsPerDay == 1 ? '' : 's'}/day',
      plan.activityLevel.label,
      plan.lifeStage.label,
    ];
    if (plan.kcalPer100g != null) {
      parts.add('${plan.kcalPer100g!.toStringAsFixed(0)} kcal/100g');
    }
    return parts.join(' · ');
  }

  Future<void> _deletePlan(
    BuildContext context,
    FeedingPlanRecord plan,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete feeding plan?',
      message:
          '“${plan.foodName ?? 'Feeding plan'}” will be removed. This cannot '
          'be undone.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteFeedingPlan(plan.id);
    if (context.mounted) showModuleSnack(context, 'Feeding plan deleted.');
  }

  Future<void> _deleteMeal(
    BuildContext context,
    MealLogRecord meal,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete meal log?',
      message: 'This meal entry for “${meal.foodName}” will be removed.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteMealLog(meal.id);
    if (context.mounted) showModuleSnack(context, 'Meal log deleted.');
  }
}

class _PortionCalculatorSection extends StatelessWidget {
  const _PortionCalculatorSection({
    required this.petName,
    required this.weightKg,
    required this.plan,
    required this.onEditPlan,
  });

  final String petName;
  final double? weightKg;
  final FeedingPlanRecord plan;
  final VoidCallback onEditPlan;

  @override
  Widget build(BuildContext context) {
    final weight = weightKg;
    if (weight == null || !weight.isFinite || weight <= 0) {
      return ModuleSection(
        title: 'Portion calculator',
        icon: PhosphorIconsRegular.scales,
        trailing: TextButton(
          onPressed: onEditPlan,
          child: const Text('Edit plan'),
        ),
        child: Text(
          'Add $petName\'s current weight to calculate daily calories, meal '
          'portions, treat budget, and water needs.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    final dailyKcal = FeedingCalculator.dailyCalories(
      weightKg: weight,
      activityLevel: plan.activityLevel,
      lifeStage: plan.lifeStage,
    );
    final treatBudget = FeedingCalculator.treatBudgetKcal(dailyKcal);
    final waterMl = FeedingCalculator.waterMlPerDay(weight);

    final kcalDensity = plan.kcalPer100g;
    final gramsPerDay =
        (kcalDensity != null && kcalDensity.isFinite && kcalDensity > 0)
            ? FeedingCalculator.gramsPerDay(
                dailyKcal: dailyKcal,
                kcalPer100g: kcalDensity,
              )
            : null;
    final gramsPerMeal = (gramsPerDay != null && plan.mealsPerDay > 0)
        ? FeedingCalculator.gramsPerMeal(
            gramsPerDay: gramsPerDay,
            mealsPerDay: plan.mealsPerDay,
          )
        : null;
    final warnings = gramsPerMeal != null
        ? FeedingCalculator.portionWarnings(
            gramsPerMeal: gramsPerMeal,
            weightKg: weight,
          )
        : const <String>[];

    return ModuleSection(
      title: 'Portion calculator',
      icon: PhosphorIconsRegular.scales,
      trailing: TextButton(
        onPressed: onEditPlan,
        child: const Text('Edit plan'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MetricRow(
            label: 'Daily calories',
            value: '${dailyKcal.toStringAsFixed(0)} kcal',
          ),
          const SizedBox(height: 8),
          _MetricRow(
            label: 'Grams per meal (${plan.mealsPerDay}/day)',
            value: gramsPerMeal != null
                ? '${gramsPerMeal.toStringAsFixed(0)} g'
                : 'Add kcal/100g',
          ),
          if (gramsPerDay != null) ...[
            const SizedBox(height: 8),
            _MetricRow(
              label: 'Grams per day',
              value: '${gramsPerDay.toStringAsFixed(0)} g',
            ),
          ],
          const SizedBox(height: 8),
          _MetricRow(
            label: 'Treat budget (10%)',
            value: '${treatBudget.toStringAsFixed(0)} kcal',
          ),
          const SizedBox(height: 8),
          _MetricRow(
            label: 'Daily water target',
            value: '${waterMl.toStringAsFixed(0)} ml',
          ),
          if (warnings.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final warning in warnings)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PhosphorIcon(
                      PhosphorIconsRegular.warningCircle,
                      size: 18,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? PawColors.darkCoralText
                          : PawColors.coralDeep,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        warning,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? PawColors.darkCoralText
                                  : PawColors.coralDeep,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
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
