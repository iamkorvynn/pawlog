import 'package:material_ui/material_ui.dart';

import '../domain/logic/feeding_calculator.dart';
import '../domain/logic/feeding_validators.dart';
import '../domain/models/feeding.dart';
import '../domain/models/pet_records.dart';
import '../state/pawlog_controller.dart';
import '../widgets/module_forms.dart';
import '../widgets/module_widgets.dart';

/// Bottom-sheet forms for feeding plans and meal logs, with a live portion
/// preview computed from the pet's current weight.

Future<void> showFeedingPlanForm(
  BuildContext context, {
  required PetRecord pet,
  FeedingPlanRecord? existing,
}) {
  return showModuleSheet<void>(
    context,
    title: existing == null ? 'New feeding plan' : 'Edit feeding plan',
    builder: (_) => _FeedingPlanForm(pet: pet, existing: existing),
  );
}

class _FeedingPlanForm extends StatefulWidget {
  const _FeedingPlanForm({required this.pet, this.existing});

  final PetRecord pet;
  final FeedingPlanRecord? existing;

  @override
  State<_FeedingPlanForm> createState() => _FeedingPlanFormState();
}

class _FeedingPlanFormState extends State<_FeedingPlanForm> {
  final _formKey = GlobalKey<FormState>();
  late final _foodName =
      TextEditingController(text: widget.existing?.foodName ?? '');
  late final _kcalPer100g = TextEditingController(
    text: widget.existing?.kcalPer100g?.toString() ?? '',
  );
  late final _mealsPerDay = TextEditingController(
    text: (widget.existing?.mealsPerDay ?? 2).toString(),
  );
  late ActivityLevel _activityLevel =
      widget.existing?.activityLevel ?? ActivityLevel.moderate;
  late LifeStage _lifeStage = widget.existing?.lifeStage ?? LifeStage.adult;
  late bool _isActive = widget.existing?.isActive ?? true;
  bool _saving = false;

  @override
  void dispose() {
    _foodName.dispose();
    _kcalPer100g.dispose();
    _mealsPerDay.dispose();
    super.dispose();
  }

  String? _preview() {
    final weight = widget.pet.weightKg;
    if (weight == null || !weight.isFinite || weight <= 0) return null;
    final dailyKcal = FeedingCalculator.dailyCalories(
      weightKg: weight,
      activityLevel: _activityLevel,
      lifeStage: _lifeStage,
    );
    final parts = <String>[
      '${dailyKcal.toStringAsFixed(0)} kcal/day',
    ];
    final kcal = parseModuleDouble(_kcalPer100g.text);
    final meals = parseModuleInt(_mealsPerDay.text);
    if (kcal != null && kcal.isFinite && kcal > 0) {
      final perDay = FeedingCalculator.gramsPerDay(
        dailyKcal: dailyKcal,
        kcalPer100g: kcal,
      );
      parts.add('${perDay.toStringAsFixed(0)} g/day');
      if (meals != null &&
          meals >= FeedingValidators.minMealsPerDay &&
          meals <= FeedingValidators.maxMealsPerDay) {
        final perMeal = FeedingCalculator.gramsPerMeal(
          gramsPerDay: perDay,
          mealsPerDay: meals,
        );
        parts.add('${perMeal.toStringAsFixed(0)} g/meal');
      }
    }
    return 'Estimate for ${widget.pet.name} (${weight.toStringAsFixed(1)} kg): '
        '${parts.join(' · ')}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final controller = PawLogScope.of(context);
    final now = DateTime.now();
    final trimmedFood = _foodName.text.trim();
    final record = FeedingPlanRecord(
      id: widget.existing?.id ?? 0,
      petId: widget.pet.id,
      mealsPerDay: parseModuleInt(_mealsPerDay.text) ?? 2,
      foodName: trimmedFood.isEmpty ? null : trimmedFood,
      kcalPer100g: parseModuleDouble(_kcalPer100g.text),
      activityLevel: _activityLevel,
      lifeStage: _lifeStage,
      isActive: _isActive,
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );
    try {
      if (widget.existing == null) {
        await controller.createFeedingPlan(record);
      } else {
        await controller.updateFeedingPlan(record);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the feeding plan.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview();
    final weight = widget.pet.weightKg;
    final hasWeight = weight != null && weight.isFinite && weight > 0;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleTextField(
            controller: _foodName,
            label: 'Food name (optional)',
            validator: (value) {
              if (value == null || value.trim().isEmpty) return null;
              return FeedingValidators.validateFoodName(value);
            },
          ),
          ModuleTextField(
            controller: _kcalPer100g,
            label: 'Energy density (optional)',
            suffix: 'kcal/100g',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: FeedingValidators.validateKcalPer100g,
            onChanged: (_) => setState(() {}),
          ),
          ModuleTextField(
            controller: _mealsPerDay,
            label: 'Meals per day',
            suffix: 'meals',
            keyboardType: TextInputType.number,
            validator: (value) =>
                FeedingValidators.validateMealsPerDay(parseModuleInt(value ?? '')),
            onChanged: (_) => setState(() {}),
          ),
          ModuleDropdown<ActivityLevel>(
            label: 'Activity level',
            value: _activityLevel,
            items: ActivityLevel.values,
            labelOf: (level) => level.label,
            onChanged: (value) => setState(() => _activityLevel = value),
          ),
          ModuleDropdown<LifeStage>(
            label: 'Life stage',
            value: _lifeStage,
            items: LifeStage.values,
            labelOf: (stage) => stage.label,
            onChanged: (value) => setState(() => _lifeStage = value),
          ),
          if (widget.existing != null)
            ModuleSwitchTile(
              title: 'Active plan',
              subtitle: 'Use this plan for daily portion estimates.',
              value: _isActive,
              onChanged: (value) => setState(() => _isActive = value),
            ),
          if (preview != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 4),
              child: Text(
                preview,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            )
          else if (!hasWeight)
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 4),
              child: Text(
                'Add ${widget.pet.name}\'s weight to preview daily calories and portions.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          Text(
            'Estimates are general guidance — consult your vet for tailored nutrition.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          ModuleSaveBar(
            saveLabel: widget.existing == null ? 'Add plan' : 'Save plan',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}

/// Logs one meal for [pet], prefilling food details from the active feeding
/// plan when available.
Future<void> showMealLogForm(
  BuildContext context, {
  required PetRecord pet,
}) {
  final activePlan = PawLogScope.of(context).activeFeedingPlanForPet(pet.id);
  return showModuleSheet<void>(
    context,
    title: 'Log meal — ${pet.name}',
    builder: (_) => _MealLogForm(pet: pet, activePlan: activePlan),
  );
}

class _MealLogForm extends StatefulWidget {
  const _MealLogForm({required this.pet, this.activePlan});

  final PetRecord pet;
  final FeedingPlanRecord? activePlan;

  @override
  State<_MealLogForm> createState() => _MealLogFormState();
}

class _MealLogFormState extends State<_MealLogForm> {
  final _formKey = GlobalKey<FormState>();
  late final _foodName =
      TextEditingController(text: widget.activePlan?.foodName ?? '');
  late final _grams = TextEditingController(text: _suggestedGrams());
  late final _kcalPer100g = TextEditingController(
    text: widget.activePlan?.kcalPer100g?.toString() ?? '',
  );
  final _notes = TextEditingController();
  MealType _mealType = MealType.breakfast;
  DateTime _fedAt = DateTime.now();
  bool _saving = false;

  String _suggestedGrams() {
    final plan = widget.activePlan;
    final weight = widget.pet.weightKg;
    if (plan == null ||
        weight == null ||
        !weight.isFinite ||
        weight <= 0 ||
        plan.kcalPer100g == null ||
        !plan.kcalPer100g!.isFinite ||
        plan.kcalPer100g! <= 0 ||
        plan.mealsPerDay <= 0) {
      return '';
    }
    final dailyKcal = FeedingCalculator.dailyCalories(
      weightKg: weight,
      activityLevel: plan.activityLevel,
      lifeStage: plan.lifeStage,
    );
    final perDay = FeedingCalculator.gramsPerDay(
      dailyKcal: dailyKcal,
      kcalPer100g: plan.kcalPer100g!,
    );
    final perMeal = FeedingCalculator.gramsPerMeal(
      gramsPerDay: perDay,
      mealsPerDay: plan.mealsPerDay,
    );
    return perMeal.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _foodName.dispose();
    _grams.dispose();
    _kcalPer100g.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final trimmedNotes = _notes.text.trim();
    try {
      await PawLogScope.of(context).logMeal(
        MealLogRecord(
          id: 0,
          petId: widget.pet.id,
          fedAt: _fedAt,
          foodName: _foodName.text.trim(),
          grams: parseModuleDouble(_grams.text)!,
          kcalPer100g: parseModuleDouble(_kcalPer100g.text),
          mealType: _mealType,
          notes: trimmedNotes.isEmpty ? null : trimmedNotes,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not log the meal.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final grams = parseModuleDouble(_grams.text);
    final kcalPer100g = parseModuleDouble(_kcalPer100g.text);
    final mealKcal = (grams != null &&
            grams > 0 &&
            kcalPer100g != null &&
            kcalPer100g > 0)
        ? grams * kcalPer100g / 100.0
        : null;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleDropdown<MealType>(
            label: 'Meal type',
            value: _mealType,
            items: MealType.values,
            labelOf: (type) => type.label,
            onChanged: (value) => setState(() => _mealType = value),
          ),
          ModuleTextField(
            controller: _foodName,
            label: 'Food name',
            validator: FeedingValidators.validateFoodName,
          ),
          ModuleTextField(
            controller: _grams,
            label: 'Portion',
            suffix: 'g',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: FeedingValidators.validateGrams,
            onChanged: (_) => setState(() {}),
          ),
          ModuleTextField(
            controller: _kcalPer100g,
            label: 'Energy density (optional)',
            suffix: 'kcal/100g',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: FeedingValidators.validateKcalPer100g,
            onChanged: (_) => setState(() {}),
          ),
          ModuleDateField(
            label: 'Fed at',
            value: _fedAt,
            includeTime: true,
            onChanged: (value) => setState(() => _fedAt = value ?? _fedAt),
          ),
          ModuleTextField(
            controller: _notes,
            label: 'Notes (optional)',
            maxLines: 2,
          ),
          if (mealKcal != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Estimated meal calories: ${mealKcal.toStringAsFixed(0)} kcal',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ModuleSaveBar(
            saveLabel: 'Log meal',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}
