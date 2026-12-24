import 'package:material_ui/material_ui.dart';

import '../domain/logic/grooming_planner.dart';
import '../domain/logic/grooming_validators.dart';
import '../domain/models/grooming.dart';
import '../domain/models/pet_records.dart';
import '../state/pawlog_controller.dart';
import '../widgets/module_forms.dart';
import '../widgets/module_widgets.dart';

/// Bottom-sheet forms for recurring grooming plans and completed grooming
/// session logs.

Future<void> showGroomingPlanForm(
  BuildContext context, {
  required PetRecord pet,
  GroomingPlanRecord? existing,
}) {
  return showModuleSheet<void>(
    context,
    title: existing == null ? 'New grooming plan' : 'Edit grooming plan',
    builder: (_) => _GroomingPlanForm(pet: pet, existing: existing),
  );
}

class _GroomingPlanForm extends StatefulWidget {
  const _GroomingPlanForm({required this.pet, this.existing});

  final PetRecord pet;
  final GroomingPlanRecord? existing;

  @override
  State<_GroomingPlanForm> createState() => _GroomingPlanFormState();
}

class _GroomingPlanFormState extends State<_GroomingPlanForm> {
  final _formKey = GlobalKey<FormState>();
  late GroomingService _service =
      widget.existing?.service ?? GroomingService.bath;
  late CoatType _coatType = widget.existing?.coatType ?? CoatType.medium;
  late final TextEditingController _intervalDays = TextEditingController(
    text: (widget.existing?.intervalDays ??
            GroomingPlanner.recommendedIntervalDays(
              service: _service,
              coatType: _coatType,
            ))
        .toString(),
  );
  late DateTime _nextDueAt = widget.existing?.nextDueAt ??
      GroomingPlanner.nextDue(
        lastGroomedAt: DateTime.now(),
        service: _service,
        coatType: _coatType,
      );
  late bool _isActive = widget.existing?.isActive ?? true;
  late bool _intervalCustomized = widget.existing != null;
  late bool _nextDueCustomized = widget.existing != null;
  bool _saving = false;

  @override
  void dispose() {
    _intervalDays.dispose();
    super.dispose();
  }

  int get _recommendedInterval => GroomingPlanner.recommendedIntervalDays(
        service: _service,
        coatType: _coatType,
      );

  void _syncIntervalAndDue() {
    if (!_intervalCustomized) {
      _intervalDays.text = _recommendedInterval.toString();
    }
    if (!_nextDueCustomized) {
      final parsed = parseModuleInt(_intervalDays.text);
      final validCustom = (parsed != null && parsed > 0) ? parsed : null;
      _nextDueAt = GroomingPlanner.nextDue(
        lastGroomedAt: widget.existing?.lastGroomedAt ?? DateTime.now(),
        service: _service,
        coatType: _coatType,
        customIntervalDays: validCustom,
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final intervalDays = parseModuleInt(_intervalDays.text);
    final intervalError = GroomingValidators.validateIntervalDays(intervalDays);
    if (intervalError != null) {
      showModuleSnack(context, intervalError);
      return;
    }
    setState(() => _saving = true);
    final controller = PawLogScope.of(context);
    final now = controller.now;
    final record = GroomingPlanRecord(
      id: widget.existing?.id ?? 0,
      petId: widget.pet.id,
      service: _service,
      intervalDays: intervalDays!,
      coatType: _coatType,
      lastGroomedAt: widget.existing?.lastGroomedAt,
      nextDueAt: _nextDueAt,
      isActive: _isActive,
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );
    try {
      if (widget.existing == null) {
        await controller.createGroomingPlan(record);
      } else {
        await controller.updateGroomingPlan(record);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the grooming plan.');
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
          ModuleDropdown<GroomingService>(
            label: 'Service',
            value: _service,
            items: GroomingService.values,
            labelOf: (service) => service.label,
            onChanged: (value) => setState(() {
              _service = value;
              _syncIntervalAndDue();
            }),
          ),
          ModuleDropdown<CoatType>(
            label: 'Coat type',
            value: _coatType,
            items: CoatType.values,
            labelOf: (coat) => coat.label,
            onChanged: (value) => setState(() {
              _coatType = value;
              _syncIntervalAndDue();
            }),
          ),
          ModuleTextField(
            controller: _intervalDays,
            label: 'Interval',
            hint: 'Recommended: $_recommendedInterval days',
            suffix: 'days',
            keyboardType: TextInputType.number,
            validator: (value) => GroomingValidators.validateIntervalDays(
              parseModuleInt(value ?? ''),
            ),
            onChanged: (value) => setState(() {
              _intervalCustomized = true;
              final parsed = parseModuleInt(value);
              if (!_nextDueCustomized && parsed != null && parsed > 0) {
                _nextDueAt = GroomingPlanner.nextDue(
                  lastGroomedAt:
                      widget.existing?.lastGroomedAt ?? DateTime.now(),
                  service: _service,
                  coatType: _coatType,
                  customIntervalDays: parsed,
                );
              }
            }),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(
              'Recommended for ${_service.label.toLowerCase()} '
              '(${_coatType.label.toLowerCase()} coat): '
              '$_recommendedInterval days',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          ModuleDateField(
            label: 'Next due date',
            value: _nextDueAt,
            onChanged: (value) => setState(() {
              if (value != null) {
                _nextDueAt = value;
                _nextDueCustomized = true;
              }
            }),
          ),
          if (widget.existing != null)
            ModuleSwitchTile(
              title: 'Active plan',
              subtitle: 'Include this plan in due reminders.',
              value: _isActive,
              onChanged: (value) => setState(() => _isActive = value),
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

/// Logs one completed grooming session, optionally updating [plan]'s due date.
Future<void> showGroomingLogForm(
  BuildContext context, {
  required PetRecord pet,
  GroomingPlanRecord? plan,
}) {
  return showModuleSheet<void>(
    context,
    title: plan == null
        ? 'Log grooming — ${pet.name}'
        : 'Log session — ${plan.service.label}',
    builder: (_) => _GroomingLogForm(pet: pet, plan: plan),
  );
}

class _GroomingLogForm extends StatefulWidget {
  const _GroomingLogForm({required this.pet, this.plan});

  final PetRecord pet;
  final GroomingPlanRecord? plan;

  @override
  State<_GroomingLogForm> createState() => _GroomingLogFormState();
}

class _GroomingLogFormState extends State<_GroomingLogForm> {
  final _formKey = GlobalKey<FormState>();
  late GroomingService _service =
      widget.plan?.service ?? GroomingService.bath;
  DateTime _groomedAt = DateTime.now();
  final _cost = TextEditingController();
  final _groomer = TextEditingController();
  final _notes = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _cost.dispose();
    _groomer.dispose();
    _notes.dispose();
    super.dispose();
  }

  DateTime _computeNextDue() {
    return GroomingPlanner.nextDue(
      lastGroomedAt: _groomedAt,
      service: _service,
      coatType: widget.plan?.coatType ?? CoatType.medium,
      customIntervalDays: widget.plan?.intervalDays,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final trimmedGroomer = _groomer.text.trim();
    final trimmedNotes = _notes.text.trim();
    final nextDue = _computeNextDue();
    final log = GroomingLogRecord(
      id: 0,
      petId: widget.pet.id,
      groomedAt: _groomedAt,
      service: _service,
      cost: parseModuleDouble(_cost.text),
      groomerName: trimmedGroomer.isEmpty ? null : trimmedGroomer,
      nextDueAt: nextDue,
      notes: trimmedNotes.isEmpty ? null : trimmedNotes,
    );
    try {
      await PawLogScope.of(context).logGrooming(log, planId: widget.plan?.id);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not log the grooming session.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyCode = PawLogScope.of(context).preferences.currencyCode;
    final nextDue = _computeNextDue();
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleDropdown<GroomingService>(
            label: 'Service',
            value: _service,
            items: GroomingService.values,
            labelOf: (service) => service.label,
            onChanged: (value) => setState(() => _service = value),
          ),
          ModuleDateField(
            label: 'Date',
            value: _groomedAt,
            onChanged: (value) =>
                setState(() => _groomedAt = value ?? _groomedAt),
          ),
          ModuleTextField(
            controller: _cost,
            label: 'Cost (optional)',
            suffix: currencyCode,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: GroomingValidators.validateCost,
          ),
          ModuleTextField(
            controller: _groomer,
            label: 'Groomer (optional)',
            validator: GroomingValidators.validateGroomerName,
          ),
          ModuleTextField(
            controller: _notes,
            label: 'Notes (optional)',
            maxLines: 2,
            validator: GroomingValidators.validateNotes,
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Next due: ${moduleDateLabel(nextDue)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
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
