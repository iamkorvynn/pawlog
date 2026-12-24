import 'package:material_ui/material_ui.dart';

import '../domain/logic/dosage_calculator.dart';
import '../domain/logic/medication_validators.dart';
import '../domain/models/medication.dart';
import '../domain/models/pet_records.dart';
import '../state/pawlog_controller.dart';
import '../widgets/module_forms.dart';
import '../widgets/module_widgets.dart';

/// Bottom-sheet forms for medication plans and dose logging, with a live
/// dosage preview computed from the pet's current weight.

Future<void> showMedicationPlanForm(
  BuildContext context, {
  required PetRecord pet,
  MedicationPlanRecord? existing,
}) {
  return showModuleSheet<void>(
    context,
    title: existing == null ? 'New medication plan' : 'Edit medication plan',
    builder: (_) => _MedicationPlanForm(pet: pet, existing: existing),
  );
}

class _MedicationPlanForm extends StatefulWidget {
  const _MedicationPlanForm({required this.pet, this.existing});

  final PetRecord pet;
  final MedicationPlanRecord? existing;

  @override
  State<_MedicationPlanForm> createState() => _MedicationPlanFormState();
}

class _MedicationPlanFormState extends State<_MedicationPlanForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _dosePerKg = TextEditingController(
    text: widget.existing?.doseMgPerKg.toString() ?? '',
  );
  late final _concentration = TextEditingController(
    text: widget.existing?.concentrationMgPerMl?.toString() ?? '',
  );
  late final _tablet = TextEditingController(
    text: widget.existing?.tabletStrengthMg?.toString() ?? '',
  );
  late final _frequency = TextEditingController(
    text: (widget.existing?.frequencyHours ?? 24).toString(),
  );
  late final _instructions =
      TextEditingController(text: widget.existing?.instructions ?? '');
  late DateTime _start = widget.existing?.startDate ?? DateTime.now();
  late DateTime? _end = widget.existing?.endDate;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _dosePerKg.dispose();
    _concentration.dispose();
    _tablet.dispose();
    _frequency.dispose();
    _instructions.dispose();
    super.dispose();
  }

  String? _preview() {
    final weight = widget.pet.weightKg;
    final perKg = parseModuleDouble(_dosePerKg.text);
    if (weight == null || perKg == null || perKg <= 0) return null;
    final doseMg = DosageCalculator.doseMg(weightKg: weight, mgPerKg: perKg);
    final parts = <String>[
      '${doseMg.toStringAsFixed(2)} mg per dose for ${widget.pet.name} '
          '(${weight.toStringAsFixed(1)} kg)',
    ];
    final concentration = parseModuleDouble(_concentration.text);
    if (concentration != null && concentration > 0) {
      final ml = DosageCalculator.roundToMeasurableMl(
        DosageCalculator.volumeMl(
          doseMg: doseMg,
          concentrationMgPerMl: concentration,
        ),
      );
      parts.add('${ml.toStringAsFixed(2)} ml');
    }
    final tablet = parseModuleDouble(_tablet.text);
    if (tablet != null && tablet > 0) {
      final tablets = DosageCalculator.roundedTablets(
        doseMg: doseMg,
        tabletStrengthMg: tablet,
      );
      parts.add('${tablets.toStringAsFixed(2)} tablets');
    }
    return parts.join(' · ');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final dateError = MedicationValidators.validateCourseDates(_start, _end);
    if (dateError != null) {
      showModuleSnack(context, dateError);
      return;
    }
    setState(() => _saving = true);
    final controller = PawLogScope.of(context);
    final now = DateTime.now();
    final record = MedicationPlanRecord(
      id: widget.existing?.id ?? 0,
      petId: widget.pet.id,
      name: _name.text.trim(),
      doseMgPerKg: parseModuleDouble(_dosePerKg.text)!,
      concentrationMgPerMl: parseModuleDouble(_concentration.text),
      tabletStrengthMg: parseModuleDouble(_tablet.text),
      frequencyHours: parseModuleInt(_frequency.text) ?? 24,
      startDate: _start,
      endDate: _end,
      instructions: _instructions.text.trim().isEmpty
          ? null
          : _instructions.text.trim(),
      isActive: widget.existing?.isActive ?? true,
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );
    try {
      if (widget.existing == null) {
        await controller.createMedicationPlan(record);
      } else {
        await controller.updateMedicationPlan(record);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the medication plan.');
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
          ModuleTextField(
            controller: _name,
            label: 'Medication name',
            validator: MedicationValidators.validateName,
          ),
          ModuleTextField(
            controller: _dosePerKg,
            label: 'Dose per kg',
            suffix: 'mg/kg',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: MedicationValidators.validateDoseMgPerKg,
            onChanged: (_) => setState(() {}),
          ),
          ModuleTextField(
            controller: _concentration,
            label: 'Liquid concentration (optional)',
            suffix: 'mg/ml',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: MedicationValidators.validateConcentration,
            onChanged: (_) => setState(() {}),
          ),
          ModuleTextField(
            controller: _tablet,
            label: 'Tablet strength (optional)',
            suffix: 'mg',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: MedicationValidators.validateTabletStrength,
            onChanged: (_) => setState(() {}),
          ),
          ModuleTextField(
            controller: _frequency,
            label: 'Every how many hours?',
            suffix: 'hours',
            keyboardType: TextInputType.number,
            validator: MedicationValidators.validateFrequencyHours,
          ),
          ModuleDateField(
            label: 'Start date',
            value: _start,
            onChanged: (value) =>
                setState(() => _start = value ?? _start),
          ),
          ModuleDateField(
            label: 'End date (optional)',
            value: _end,
            allowClear: true,
            onChanged: (value) => setState(() => _end = value),
          ),
          ModuleTextField(
            controller: _instructions,
            label: 'Instructions (optional)',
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
          Text(
            'Always confirm doses with your vet before giving medication.',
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

/// Logs one administration (given/missed/skipped) for [plan].
Future<void> showDoseLogForm(
  BuildContext context, {
  required PetRecord pet,
  required MedicationPlanRecord plan,
}) {
  return showModuleSheet<void>(
    context,
    title: 'Log dose — ${plan.name}',
    builder: (_) => _DoseLogForm(pet: pet, plan: plan),
  );
}

class _DoseLogForm extends StatefulWidget {
  const _DoseLogForm({required this.pet, required this.plan});

  final PetRecord pet;
  final MedicationPlanRecord plan;

  @override
  State<_DoseLogForm> createState() => _DoseLogFormState();
}

class _DoseLogFormState extends State<_DoseLogForm> {
  final _formKey = GlobalKey<FormState>();
  late final _doseMg = TextEditingController(text: _suggestedDose());
  final _notes = TextEditingController();
  DoseStatus _status = DoseStatus.given;
  DateTime _givenAt = DateTime.now();
  bool _saving = false;

  String _suggestedDose() {
    final weight = widget.pet.weightKg;
    if (weight == null) return '';
    return DosageCalculator.doseMg(
      weightKg: weight,
      mgPerKg: widget.plan.doseMgPerKg,
    ).toStringAsFixed(2);
  }

  @override
  void dispose() {
    _doseMg.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final doseMg = parseModuleDouble(_doseMg.text)!;
    final concentration = widget.plan.concentrationMgPerMl;
    final volumeMl = (concentration != null && concentration > 0)
        ? DosageCalculator.roundToMeasurableMl(
            DosageCalculator.volumeMl(
              doseMg: doseMg,
              concentrationMgPerMl: concentration,
            ),
          )
        : null;
    try {
      await PawLogScope.of(context).logMedicationDose(
        MedicationDoseRecord(
          id: 0,
          planId: widget.plan.id,
          petId: widget.pet.id,
          givenAt: _givenAt,
          doseMg: doseMg,
          volumeMl: volumeMl,
          status: _status,
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not log the dose.');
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
          ModuleDropdown<DoseStatus>(
            label: 'Status',
            value: _status,
            items: DoseStatus.values,
            labelOf: (status) => status.label,
            onChanged: (value) => setState(() => _status = value),
          ),
          ModuleTextField(
            controller: _doseMg,
            label: 'Dose given',
            suffix: 'mg',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: MedicationValidators.validateDoseMg,
          ),
          ModuleDateField(
            label: 'Given at',
            value: _givenAt,
            includeTime: true,
            onChanged: (value) =>
                setState(() => _givenAt = value ?? _givenAt),
          ),
          ModuleTextField(
            controller: _notes,
            label: 'Notes (optional)',
            maxLines: 2,
          ),
          ModuleSaveBar(
            saveLabel: 'Log dose',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}
