import 'package:material_ui/material_ui.dart';

import '../domain/logic/walk_calculator.dart';
import '../domain/logic/walk_validators.dart';
import '../domain/models/pet_records.dart';
import '../domain/models/walk.dart';
import '../state/pawlog_controller.dart';
import '../widgets/module_forms.dart';
import '../widgets/module_widgets.dart';

/// Bottom-sheet forms for logging walks and configuring weekly walk goals.

Future<void> showWalkLogForm(
  BuildContext context, {
  required PetRecord pet,
}) {
  return showModuleSheet<void>(
    context,
    title: 'Log walk — ${pet.name}',
    builder: (_) => _WalkLogForm(pet: pet),
  );
}

class _WalkLogForm extends StatefulWidget {
  const _WalkLogForm({required this.pet});

  final PetRecord pet;

  @override
  State<_WalkLogForm> createState() => _WalkLogFormState();
}

class _WalkLogFormState extends State<_WalkLogForm> {
  final _formKey = GlobalKey<FormState>();
  final _distanceKm = TextEditingController();
  final _durationMinutes = TextEditingController();
  final _routeNotes = TextEditingController();
  final _notes = TextEditingController();
  WalkIntensity _intensity = WalkIntensity.moderate;
  DateTime _startedAt = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _distanceKm.dispose();
    _durationMinutes.dispose();
    _routeNotes.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? _preview() {
    final distance = parseModuleDouble(_distanceKm.text);
    final duration = parseModuleInt(_durationMinutes.text);
    if (distance == null || !distance.isFinite || distance < 0) return null;
    final parts = <String>[];
    if (distance > 0 && duration != null && duration > 0) {
      final pace = duration / distance;
      parts.add('${pace.toStringAsFixed(1)} min/km');
    }
    final weight = widget.pet.weightKg;
    if (weight != null && weight.isFinite && weight > 0) {
      final kcal = WalkCalculator.estimatedKcal(
        weightKg: weight,
        distanceKm: distance,
        intensity: _intensity,
      );
      parts.add('~${kcal.toStringAsFixed(0)} kcal');
    }
    if (parts.isEmpty) return null;
    return parts.join(' · ');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final trimmedRoute = _routeNotes.text.trim();
    final trimmedNotes = _notes.text.trim();
    try {
      await PawLogScope.of(context).logWalk(
        WalkLogRecord(
          id: 0,
          petId: widget.pet.id,
          startedAt: _startedAt,
          durationMinutes: parseModuleInt(_durationMinutes.text)!,
          distanceKm: parseModuleDouble(_distanceKm.text)!,
          intensity: _intensity,
          routeNotes: trimmedRoute.isEmpty ? null : trimmedRoute,
          notes: trimmedNotes.isEmpty ? null : trimmedNotes,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not log the walk.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview();
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleDropdown<WalkIntensity>(
            label: 'Intensity',
            value: _intensity,
            items: WalkIntensity.values,
            labelOf: (intensity) => intensity.label,
            onChanged: (value) => setState(() => _intensity = value),
          ),
          ModuleTextField(
            controller: _distanceKm,
            label: 'Distance',
            suffix: 'km',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: WalkValidators.validateDistanceKm,
            onChanged: (_) => setState(() {}),
          ),
          ModuleTextField(
            controller: _durationMinutes,
            label: 'Duration',
            suffix: 'min',
            keyboardType: TextInputType.number,
            validator: WalkValidators.validateDurationMinutes,
            onChanged: (_) => setState(() {}),
          ),
          ModuleDateField(
            label: 'Started at',
            value: _startedAt,
            includeTime: true,
            onChanged: (value) =>
                setState(() => _startedAt = value ?? _startedAt),
          ),
          ModuleTextField(
            controller: _routeNotes,
            label: 'Route notes (optional)',
            validator: WalkValidators.validateRouteNotes,
          ),
          ModuleTextField(
            controller: _notes,
            label: 'Notes (optional)',
            maxLines: 2,
          ),
          if (preview != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                preview,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ModuleSaveBar(
            saveLabel: 'Log walk',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}

/// Creates or edits a weekly/daily walk goal for [pet].
Future<void> showWalkGoalForm(
  BuildContext context, {
  required PetRecord pet,
  WalkGoalRecord? existing,
}) {
  return showModuleSheet<void>(
    context,
    title: existing == null ? 'New walk goal' : 'Edit walk goal',
    builder: (_) => _WalkGoalForm(pet: pet, existing: existing),
  );
}

class _WalkGoalForm extends StatefulWidget {
  const _WalkGoalForm({required this.pet, this.existing});

  final PetRecord pet;
  final WalkGoalRecord? existing;

  @override
  State<_WalkGoalForm> createState() => _WalkGoalFormState();
}

class _WalkGoalFormState extends State<_WalkGoalForm> {
  final _formKey = GlobalKey<FormState>();
  late final _weeklyDistanceKm = TextEditingController(
    text: widget.existing?.weeklyDistanceKm.toString() ?? '',
  );
  late final _weeklyMinutes = TextEditingController(
    text: widget.existing?.weeklyMinutes.toString() ?? '',
  );
  late final _dailyWalks = TextEditingController(
    text: (widget.existing?.dailyWalks ?? 2).toString(),
  );
  late bool _isActive = widget.existing?.isActive ?? true;
  bool _saving = false;

  @override
  void dispose() {
    _weeklyDistanceKm.dispose();
    _weeklyMinutes.dispose();
    _dailyWalks.dispose();
    super.dispose();
  }

  String? _validateWeeklyMinutes(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter weekly minutes.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number of minutes.';
    }
    if (parsed <= 0 || parsed > 10080) {
      return 'Weekly minutes must be between 1 and 10080.';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final controller = PawLogScope.of(context);
    final now = DateTime.now();
    final record = WalkGoalRecord(
      id: widget.existing?.id ?? 0,
      petId: widget.pet.id,
      weeklyDistanceKm: parseModuleDouble(_weeklyDistanceKm.text)!,
      weeklyMinutes: parseModuleInt(_weeklyMinutes.text)!,
      dailyWalks: parseModuleInt(_dailyWalks.text)!,
      isActive: _isActive,
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );
    try {
      if (widget.existing == null) {
        await controller.createWalkGoal(record);
      } else {
        await controller.updateWalkGoal(record);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the walk goal.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleTextField(
            controller: _weeklyDistanceKm,
            label: 'Weekly distance goal',
            suffix: 'km',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: WalkValidators.validateWeeklyGoalKm,
          ),
          ModuleTextField(
            controller: _weeklyMinutes,
            label: 'Weekly duration goal',
            suffix: 'min',
            keyboardType: TextInputType.number,
            validator: _validateWeeklyMinutes,
          ),
          ModuleTextField(
            controller: _dailyWalks,
            label: 'Daily walks target',
            suffix: 'walks/day',
            keyboardType: TextInputType.number,
            validator: (value) =>
                WalkValidators.validateDailyWalks(parseModuleInt(value ?? '')),
          ),
          if (widget.existing != null)
            ModuleSwitchTile(
              title: 'Active goal',
              subtitle: 'Track weekly progress against this goal.',
              value: _isActive,
              onChanged: (value) => setState(() => _isActive = value),
            ),
          ModuleSaveBar(
            saveLabel: widget.existing == null ? 'Set goal' : 'Save goal',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}
