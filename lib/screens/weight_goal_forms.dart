import 'package:material_ui/material_ui.dart';

import '../domain/logic/weight_goal_validators.dart';
import '../domain/models/app_preferences.dart';
import '../domain/models/body_condition.dart';
import '../domain/models/pet_records.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/module_forms.dart';
import '../widgets/module_widgets.dart';

/// Bottom-sheet form to set a weight goal for [pet].
Future<void> showWeightGoalForm(
  BuildContext context, {
  required PetRecord pet,
}) {
  final controller = PawLogScope.of(context);
  return showModuleSheet<void>(
    context,
    title: 'Set weight goal — ${pet.name}',
    builder: (_) => _WeightGoalForm(
      pet: pet,
      initialUnit: controller.weightUnit,
      initialNow: controller.now,
    ),
  );
}

class _WeightGoalForm extends StatefulWidget {
  const _WeightGoalForm({
    required this.pet,
    required this.initialUnit,
    required this.initialNow,
  });

  final PetRecord pet;
  final WeightUnit initialUnit;
  final DateTime initialNow;

  @override
  State<_WeightGoalForm> createState() => _WeightGoalFormState();
}

class _WeightGoalFormState extends State<_WeightGoalForm> {
  final _formKey = GlobalKey<FormState>();
  late final _targetWeight = TextEditingController(
    text: widget.pet.targetWeightKg != null && widget.pet.targetWeightKg! > 0
        ? widget.initialUnit.format(
            widget.pet.targetWeightKg!,
            decimals: 2,
            includeUnit: false,
          )
        : '',
  );
  DateTime? _targetDate;
  bool _saving = false;

  @override
  void dispose() {
    _targetWeight.dispose();
    super.dispose();
  }

  String? _validateTarget(String? raw, WeightUnit unit) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return unit == WeightUnit.kg
          ? WeightGoalValidators.validateTargetWeight(raw)
          : 'Enter a target weight in ${unit.symbol}.';
    }
    final parsed = parseModuleDouble(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return WeightGoalValidators.validateTargetWeight(raw);
    }
    final kg = unit.toKg(parsed);
    return WeightGoalValidators.validateTargetWeight(kg.toString());
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = PawLogScope.of(context);
    final unit = controller.weightUnit;
    final now = controller.now;
    final dateError = WeightGoalValidators.validateGoalDates(now, _targetDate);
    if (dateError != null) {
      showModuleSnack(context, dateError);
      return;
    }

    final parsed = parseModuleDouble(_targetWeight.text)!;
    final targetKg = unit.toKg(parsed);
    final currentKg = widget.pet.weightKg;
    final startKg = (currentKg != null && currentKg.isFinite && currentKg > 0)
        ? currentKg
        : targetKg;

    setState(() => _saving = true);
    try {
      await controller.createWeightGoal(
        WeightGoalRecord(
          id: 0,
          petId: widget.pet.id,
          targetWeightKg: targetKg,
          targetDate: _targetDate,
          startWeightKg: startKg,
          createdAt: now,
          isActive: true,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the weight goal.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final unit = PawLogScope.of(context).weightUnit;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final currentKg = widget.pet.weightKg;
    final dateError = WeightGoalValidators.validateGoalDates(
      widget.initialNow,
      _targetDate,
    );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleTextField(
            controller: _targetWeight,
            label: 'Target weight (${unit.symbol})',
            suffix: unit.symbol,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (value) => _validateTarget(value, unit),
          ),
          ModuleDateField(
            label: 'Target date (optional)',
            value: _targetDate,
            allowClear: true,
            onChanged: (value) => setState(() => _targetDate = value),
          ),
          if (_targetDate != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => setState(() => _targetDate = null),
                child: const Text('Clear target date'),
              ),
            ),
          if (dateError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                dateError,
                style: textTheme.bodySmall?.copyWith(
                  color: isDark ? PawColors.darkClay : PawColors.clay,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              currentKg != null && currentKg > 0
                  ? 'Starting from ${unit.format(currentKg)}.'
                  : 'No current weight recorded yet — starting weight will '
                      'match your target.',
              style: textTheme.bodySmall?.copyWith(
                color: isDark
                    ? PawColors.darkOnSurfaceMuted
                    : PawColors.inkMuted,
              ),
            ),
          ),
          ModuleSaveBar(
            saveLabel: 'Save goal',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}

/// Bottom-sheet form to log a 9-point body condition score for [pet].
Future<void> showBodyConditionForm(
  BuildContext context, {
  required PetRecord pet,
}) {
  final initialNow = PawLogScope.of(context).now;
  return showModuleSheet<void>(
    context,
    title: 'Add BCS — ${pet.name}',
    builder: (_) => _BodyConditionForm(pet: pet, initialNow: initialNow),
  );
}

class _BodyConditionForm extends StatefulWidget {
  const _BodyConditionForm({
    required this.pet,
    required this.initialNow,
  });

  final PetRecord pet;
  final DateTime initialNow;

  @override
  State<_BodyConditionForm> createState() => _BodyConditionFormState();
}

class _BodyConditionFormState extends State<_BodyConditionForm> {
  final _formKey = GlobalKey<FormState>();
  final _notes = TextEditingController();
  BodyCondition _score = BodyCondition.ideal;
  late DateTime _recordedAt = widget.initialNow;
  bool _saving = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final scoreError =
        WeightGoalValidators.validateBodyConditionScore(_score.score);
    if (scoreError != null) {
      showModuleSnack(context, scoreError);
      return;
    }

    final trimmedNotes = _notes.text.trim();
    setState(() => _saving = true);
    try {
      await PawLogScope.of(context).addBodyConditionEntry(
        BodyConditionEntry(
          id: 0,
          petId: widget.pet.id,
          recordedAt: _recordedAt,
          score: _score,
          notes: trimmedNotes.isEmpty ? null : trimmedNotes,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the body condition entry.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleDropdown<BodyCondition>(
            label: 'Body condition score (1–9)',
            value: _score,
            items: BodyCondition.values,
            labelOf: (item) => '${item.score} — ${item.label}',
            onChanged: (value) => setState(() => _score = value),
          ),
          ModuleDateField(
            label: 'Date',
            value: _recordedAt,
            onChanged: (value) =>
                setState(() => _recordedAt = value ?? _recordedAt),
          ),
          ModuleTextField(
            controller: _notes,
            label: 'Notes (optional)',
            maxLines: 2,
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'On the 9-point veterinary scale, scores 4–5 are generally '
              'considered ideal.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? PawColors.darkOnSurfaceMuted
                        : PawColors.inkMuted,
                  ),
            ),
          ),
          ModuleSaveBar(
            saveLabel: 'Save BCS',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}
