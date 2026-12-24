import 'package:material_ui/material_ui.dart';

import '../domain/logic/training_planner.dart';
import '../domain/logic/training_validators.dart';
import '../domain/models/pet_records.dart';
import '../domain/models/training.dart';
import '../state/pawlog_controller.dart';
import '../widgets/module_forms.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';

/// Opens a bottom-sheet form to log a training session for [pet].
Future<void> showTrainingEntryForm(
  BuildContext context, {
  required PetRecord pet,
}) {
  final initialNow = PawLogScope.of(context).now;
  return showModuleSheet<void>(
    context,
    title: 'Log training session',
    builder: (_) => _TrainingEntryForm(pet: pet, initialNow: initialNow),
  );
}

class _TrainingEntryForm extends StatefulWidget {
  const _TrainingEntryForm({
    required this.pet,
    required this.initialNow,
  });

  final PetRecord pet;
  final DateTime initialNow;

  @override
  State<_TrainingEntryForm> createState() => _TrainingEntryFormState();
}

class _TrainingEntryFormState extends State<_TrainingEntryForm> {
  final _formKey = GlobalKey<FormState>();
  final _skill = TextEditingController();
  TrainingCategory _category = TrainingCategory.obedience;
  late final _duration = TextEditingController(
    text: TrainingPlanner.suggestedSessionMinutes(
      ageMonths: _petAgeMonths(widget.pet.dateOfBirth, widget.initialNow),
      category: TrainingCategory.obedience,
    ).toString(),
  );
  final _successPercent = TextEditingController();
  final _notes = TextEditingController();
  bool _isMilestone = false;
  late DateTime _trainedAt = widget.initialNow;
  bool _saving = false;

  @override
  void dispose() {
    _skill.dispose();
    _duration.dispose();
    _successPercent.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _selectSuggestion(String suggestion) {
    setState(() {
      _skill.text = suggestion;
      _skill.selection = TextSelection.collapsed(offset: suggestion.length);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final percent = parseModuleDouble(_successPercent.text)!;
    final successRate = (percent / 100.0).clamp(0.0, 1.0).toDouble();
    final trimmedNotes = _notes.text.trim();
    final record = TrainingEntryRecord(
      id: 0,
      petId: widget.pet.id,
      trainedAt: _trainedAt,
      skill: _skill.text.trim(),
      category: _category,
      durationMinutes: parseModuleInt(_duration.text)!,
      successRate: successRate,
      isMilestone: _isMilestone,
      notes: trimmedNotes.isEmpty ? null : trimmedNotes,
    );

    try {
      await PawLogScope.of(context).logTraining(record);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the training session.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = TrainingPlanner.curriculumFor(_category);
    final currentSkill = _skill.text.trim().toLowerCase();

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleDropdown<TrainingCategory>(
            label: 'Category',
            value: _category,
            items: TrainingCategory.values,
            labelOf: (item) => item.label,
            onChanged: (value) => setState(() => _category = value),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Curriculum suggestions',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final suggestion in suggestions)
                      ChoiceChip(
                        label: Text(suggestion),
                        selected: currentSkill == suggestion.toLowerCase(),
                        onSelected: (_) => _selectSuggestion(suggestion),
                      ),
                  ],
                ),
              ],
            ),
          ),
          ModuleTextField(
            controller: _skill,
            label: 'Skill',
            hint: 'e.g. Sit, Stay, Recall',
            validator: TrainingValidators.validateSkill,
            onChanged: (_) => setState(() {}),
          ),
          ModuleTextField(
            controller: _duration,
            label: 'Duration',
            suffix: 'min',
            keyboardType: TextInputType.number,
            validator: TrainingValidators.validateDurationMinutes,
          ),
          ModuleTextField(
            controller: _successPercent,
            label: 'Success rate',
            hint: '0–100',
            suffix: '%',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: TrainingValidators.validateSuccessRate,
          ),
          ModuleSwitchTile(
            title: 'Mark as milestone',
            subtitle: 'Highlight a breakthrough for this skill.',
            value: _isMilestone,
            onChanged: (value) => setState(() => _isMilestone = value),
          ),
          const SizedBox(height: 8),
          ModuleDateField(
            label: 'Session date',
            value: _trainedAt,
            onChanged: (value) =>
                setState(() => _trainedAt = value ?? _trainedAt),
          ),
          ModuleTextField(
            controller: _notes,
            label: 'Notes (optional)',
            maxLines: 3,
            validator: TrainingValidators.validateNotes,
          ),
          ModuleSaveBar(
            saveLabel: 'Log session',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}

/// Opens a bottom-sheet form to create or edit a training goal for [pet].
Future<void> showTrainingGoalForm(
  BuildContext context, {
  required PetRecord pet,
  TrainingGoalRecord? existing,
}) {
  return showModuleSheet<void>(
    context,
    title: existing == null ? 'New training goal' : 'Edit training goal',
    builder: (_) => _TrainingGoalForm(pet: pet, existing: existing),
  );
}

class _TrainingGoalForm extends StatefulWidget {
  const _TrainingGoalForm({required this.pet, this.existing});

  final PetRecord pet;
  final TrainingGoalRecord? existing;

  @override
  State<_TrainingGoalForm> createState() => _TrainingGoalFormState();
}

class _TrainingGoalFormState extends State<_TrainingGoalForm> {
  final _formKey = GlobalKey<FormState>();
  late final _skill = TextEditingController(
    text: widget.existing?.skill ?? '',
  );
  late TrainingCategory _category =
      widget.existing?.category ?? TrainingCategory.obedience;
  late SkillLevel _currentLevel =
      widget.existing?.currentLevel ?? SkillLevel.beginner;
  late SkillLevel _targetLevel =
      widget.existing?.targetLevel ?? SkillLevel.reliable;
  late DateTime? _targetDate = widget.existing?.targetDate;
  bool _saving = false;

  @override
  void dispose() {
    _skill.dispose();
    super.dispose();
  }

  void _selectSuggestion(String suggestion) {
    setState(() {
      _skill.text = suggestion;
      _skill.selection = TextSelection.collapsed(offset: suggestion.length);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_targetLevel.rank < _currentLevel.rank) {
      showModuleSnack(
        context,
        'Target level must be at or above the current level.',
      );
      return;
    }

    setState(() => _saving = true);
    final controller = PawLogScope.of(context);
    final now = controller.now;
    final goal = TrainingGoalRecord(
      id: widget.existing?.id ?? 0,
      petId: widget.pet.id,
      skill: _skill.text.trim(),
      category: _category,
      currentLevel: _currentLevel,
      targetLevel: _targetLevel,
      targetDate: _targetDate,
      isActive: widget.existing?.isActive ?? true,
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      if (widget.existing == null) {
        await controller.createTrainingGoal(goal);
      } else {
        await controller.updateTrainingGoal(goal);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the training goal.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = TrainingPlanner.curriculumFor(_category);
    final currentSkill = _skill.text.trim().toLowerCase();

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleDropdown<TrainingCategory>(
            label: 'Category',
            value: _category,
            items: TrainingCategory.values,
            labelOf: (item) => item.label,
            onChanged: (value) => setState(() => _category = value),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final suggestion in suggestions)
                  ChoiceChip(
                    label: Text(suggestion),
                    selected: currentSkill == suggestion.toLowerCase(),
                    onSelected: (_) => _selectSuggestion(suggestion),
                  ),
              ],
            ),
          ),
          ModuleTextField(
            controller: _skill,
            label: 'Skill',
            hint: 'e.g. Loose leash indoors',
            validator: TrainingValidators.validateSkill,
            onChanged: (_) => setState(() {}),
          ),
          ModuleDropdown<SkillLevel>(
            label: 'Current level',
            value: _currentLevel,
            items: SkillLevel.values,
            labelOf: (item) => item.label,
            onChanged: (value) => setState(() => _currentLevel = value),
          ),
          ModuleDropdown<SkillLevel>(
            label: 'Target level',
            value: _targetLevel,
            items: SkillLevel.values,
            labelOf: (item) => item.label,
            onChanged: (value) => setState(() => _targetLevel = value),
          ),
          Row(
            children: [
              Expanded(
                child: ModuleDateField(
                  label: 'Target date (optional)',
                  value: _targetDate,
                  allowClear: true,
                  onChanged: (value) => setState(() => _targetDate = value),
                ),
              ),
              if (_targetDate != null) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: IconButton(
                    tooltip: 'Clear target date',
                    onPressed: () => setState(() => _targetDate = null),
                    icon: const PhosphorIcon(
                      PhosphorIconsRegular.x,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ],
          ),
          ModuleSaveBar(
            saveLabel: widget.existing == null ? 'Add goal' : 'Save goal',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}

int? _petAgeMonths(DateTime? dateOfBirth, DateTime now) {
  if (dateOfBirth == null || dateOfBirth.isAfter(now)) return null;
  var months = (now.year - dateOfBirth.year) * 12 +
      (now.month - dateOfBirth.month);
  if (now.day < dateOfBirth.day) months -= 1;
  return months < 0 ? 0 : months;
}
