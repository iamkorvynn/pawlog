import 'package:material_ui/material_ui.dart';

import '../domain/logic/vet_validators.dart';
import '../domain/models/pet_records.dart';
import '../domain/models/vet_visit.dart';
import '../state/pawlog_controller.dart';
import '../widgets/module_forms.dart';
import '../widgets/module_widgets.dart';

/// Bottom-sheet forms for veterinary appointments and general pet cost entries.

Future<void> showVetAppointmentForm(
  BuildContext context, {
  required PetRecord pet,
  VetAppointmentRecord? existing,
}) {
  return showModuleSheet<void>(
    context,
    title: existing == null ? 'New vet appointment' : 'Edit vet appointment',
    builder: (_) => _VetAppointmentForm(pet: pet, existing: existing),
  );
}

class _VetAppointmentForm extends StatefulWidget {
  const _VetAppointmentForm({required this.pet, this.existing});

  final PetRecord pet;
  final VetAppointmentRecord? existing;

  @override
  State<_VetAppointmentForm> createState() => _VetAppointmentFormState();
}

class _VetAppointmentFormState extends State<_VetAppointmentForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title ?? '');
  late VetVisitType _visitType =
      widget.existing?.visitType ?? VetVisitType.checkup;
  late DateTime _scheduledAt = widget.existing?.scheduledAt ?? DateTime.now();
  late final _clinic =
      TextEditingController(text: widget.existing?.clinic ?? '');
  late final _vetName =
      TextEditingController(text: widget.existing?.vetName ?? '');
  late final _estimatedCost = TextEditingController(
    text: widget.existing?.estimatedCost?.toString() ?? '',
  );
  late final _actualCost = TextEditingController(
    text: widget.existing?.actualCost?.toString() ?? '',
  );
  late AppointmentStatus _status =
      widget.existing?.status ?? AppointmentStatus.scheduled;
  late final _notes =
      TextEditingController(text: widget.existing?.notes ?? '');
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _clinic.dispose();
    _vetName.dispose();
    _estimatedCost.dispose();
    _actualCost.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = PawLogScope.of(context);
    final now = controller.now;
    final dateError = VetValidators.validateAppointmentDate(_scheduledAt, now);
    if (dateError != null) {
      showModuleSnack(context, dateError);
      return;
    }
    setState(() => _saving = true);
    final trimmedClinic = _clinic.text.trim();
    final trimmedVetName = _vetName.text.trim();
    final trimmedNotes = _notes.text.trim();
    final record = VetAppointmentRecord(
      id: widget.existing?.id ?? 0,
      petId: widget.pet.id,
      title: _title.text.trim(),
      visitType: _visitType,
      scheduledAt: _scheduledAt,
      clinic: trimmedClinic.isEmpty ? null : trimmedClinic,
      vetName: trimmedVetName.isEmpty ? null : trimmedVetName,
      estimatedCost: parseModuleDouble(_estimatedCost.text),
      actualCost: parseModuleDouble(_actualCost.text),
      status: _status,
      notes: trimmedNotes.isEmpty ? null : trimmedNotes,
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );
    try {
      if (widget.existing == null) {
        await controller.createVetAppointment(record);
      } else {
        await controller.updateVetAppointment(record);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the appointment.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyCode = PawLogScope.of(context).preferences.currencyCode;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleTextField(
            controller: _title,
            label: 'Title',
            hint: 'e.g. Annual checkup',
            validator: VetValidators.validateTitle,
          ),
          ModuleDropdown<VetVisitType>(
            label: 'Visit type',
            value: _visitType,
            items: VetVisitType.values,
            labelOf: (type) => type.label,
            onChanged: (value) => setState(() => _visitType = value),
          ),
          ModuleDateField(
            label: 'Date & time',
            value: _scheduledAt,
            includeTime: true,
            onChanged: (value) =>
                setState(() => _scheduledAt = value ?? _scheduledAt),
          ),
          ModuleTextField(
            controller: _clinic,
            label: 'Clinic (optional)',
            validator: VetValidators.validateClinic,
          ),
          ModuleTextField(
            controller: _vetName,
            label: 'Vet name (optional)',
          ),
          ModuleTextField(
            controller: _estimatedCost,
            label: 'Estimated cost (optional)',
            suffix: currencyCode,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: VetValidators.validateCost,
          ),
          ModuleTextField(
            controller: _actualCost,
            label: 'Actual cost (optional)',
            suffix: currencyCode,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: VetValidators.validateCost,
          ),
          ModuleDropdown<AppointmentStatus>(
            label: 'Status',
            value: _status,
            items: AppointmentStatus.values,
            labelOf: (status) => status.label,
            onChanged: (value) => setState(() => _status = value),
          ),
          ModuleTextField(
            controller: _notes,
            label: 'Notes (optional)',
            maxLines: 2,
          ),
          ModuleSaveBar(
            saveLabel: widget.existing == null ? 'Add visit' : 'Save visit',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}

/// Logs a general pet expense entry for [pet].
Future<void> showCostEntryForm(
  BuildContext context, {
  required PetRecord pet,
}) {
  return showModuleSheet<void>(
    context,
    title: 'Add cost — ${pet.name}',
    builder: (_) => _CostEntryForm(pet: pet),
  );
}

class _CostEntryForm extends StatefulWidget {
  const _CostEntryForm({required this.pet});

  final PetRecord pet;

  @override
  State<_CostEntryForm> createState() => _CostEntryFormState();
}

class _CostEntryFormState extends State<_CostEntryForm> {
  final _formKey = GlobalKey<FormState>();
  final _category = TextEditingController();
  final _amount = TextEditingController();
  final _notes = TextEditingController();
  DateTime _spentAt = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _category.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? _validateAmount(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter an amount.';
    }
    return VetValidators.validateCost(trimmed);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final trimmedNotes = _notes.text.trim();
    final entry = CostEntryRecord(
      id: 0,
      petId: widget.pet.id,
      category: _category.text.trim(),
      amount: parseModuleDouble(_amount.text)!,
      spentAt: _spentAt,
      notes: trimmedNotes.isEmpty ? null : trimmedNotes,
    );
    try {
      await PawLogScope.of(context).addCostEntry(entry);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the cost entry.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyCode = PawLogScope.of(context).preferences.currencyCode;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleTextField(
            controller: _category,
            label: 'Category',
            hint: 'e.g. Food, Supplies, Medication',
            validator: VetValidators.validateCategory,
          ),
          ModuleTextField(
            controller: _amount,
            label: 'Amount',
            suffix: currencyCode,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: _validateAmount,
          ),
          ModuleDateField(
            label: 'Date',
            value: _spentAt,
            onChanged: (value) =>
                setState(() => _spentAt = value ?? _spentAt),
          ),
          ModuleTextField(
            controller: _notes,
            label: 'Notes (optional)',
            maxLines: 2,
          ),
          ModuleSaveBar(
            saveLabel: 'Add cost',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}
