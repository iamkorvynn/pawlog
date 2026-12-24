import 'package:material_ui/material_ui.dart';

import '../domain/logic/health_validators.dart';
import '../domain/models/health_diary.dart';
import '../domain/models/pet_records.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/module_forms.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';

/// Opens a bottom-sheet form to log or edit a symptom observation for [pet].
///
/// Entries are strictly for personal tracking and sharing with a vet — never
/// for medical diagnosis or treatment advice.
Future<void> showSymptomEntryForm(
  BuildContext context, {
  required PetRecord pet,
  SymptomEntryRecord? existing,
}) {
  final initialNow = PawLogScope.of(context).now;
  return showModuleSheet<void>(
    context,
    title: existing == null ? 'Log symptom' : 'Edit symptom entry',
    builder: (_) => _SymptomEntryForm(
      pet: pet,
      existing: existing,
      initialNow: initialNow,
    ),
  );
}

class _SymptomEntryForm extends StatefulWidget {
  const _SymptomEntryForm({
    required this.pet,
    required this.initialNow,
    this.existing,
  });

  final PetRecord pet;
  final DateTime initialNow;
  final SymptomEntryRecord? existing;

  @override
  State<_SymptomEntryForm> createState() => _SymptomEntryFormState();
}

class _SymptomEntryFormState extends State<_SymptomEntryForm> {
  final _formKey = GlobalKey<FormState>();
  late SymptomType _symptom =
      widget.existing?.symptom ?? SymptomType.vomiting;
  late Severity _severity = widget.existing?.severity ?? Severity.mild;
  late AppetiteLevel _appetite =
      widget.existing?.appetite ?? AppetiteLevel.normal;
  late EnergyLevel _energy = widget.existing?.energy ?? EnergyLevel.normal;
  late DateTime _observedAt =
      widget.existing?.observedAt ?? widget.initialNow;
  late final _temperature = TextEditingController(
    text: widget.existing?.temperatureC?.toString() ?? '',
  );
  late bool _vetContacted = widget.existing?.vetContacted ?? false;
  late final _notes = TextEditingController(
    text: widget.existing?.notes ?? '',
  );
  bool _saving = false;

  bool get _needsVetPrompt =>
      _severity.level >= Severity.severe.level ||
      (_appetite == AppetiteLevel.none && _energy == EnergyLevel.veryLow);

  @override
  void dispose() {
    _temperature.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = PawLogScope.of(context);
    final dateError = HealthValidators.validateObservedAt(
      _observedAt,
      controller.now,
    );
    if (dateError != null) {
      showModuleSnack(context, dateError);
      return;
    }

    setState(() => _saving = true);
    final trimmedNotes = _notes.text.trim();
    final record = SymptomEntryRecord(
      id: widget.existing?.id ?? 0,
      petId: widget.pet.id,
      observedAt: _observedAt,
      symptom: _symptom,
      severity: _severity,
      appetite: _appetite,
      energy: _energy,
      temperatureC: parseModuleDouble(_temperature.text),
      vetContacted: _vetContacted,
      notes: trimmedNotes.isEmpty ? null : trimmedNotes,
    );

    try {
      if (widget.existing == null) {
        await controller.addSymptomEntry(record);
      } else {
        await controller.updateSymptomEntry(record);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the symptom entry.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final vetColor = isDark ? PawColors.darkClay : PawColors.clay;
    final vetBg = isDark ? PawColors.darkClaySoft : PawColors.claySoft;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleDropdown<SymptomType>(
            label: 'Symptom',
            value: _symptom,
            items: SymptomType.values,
            labelOf: (item) => item.label,
            onChanged: (value) => setState(() => _symptom = value),
          ),
          ModuleDropdown<Severity>(
            label: 'Severity',
            value: _severity,
            items: Severity.values,
            labelOf: (item) => item.label,
            onChanged: (value) => setState(() => _severity = value),
          ),
          ModuleDropdown<AppetiteLevel>(
            label: 'Appetite',
            value: _appetite,
            items: AppetiteLevel.values,
            labelOf: (item) => item.label,
            onChanged: (value) => setState(() => _appetite = value),
          ),
          ModuleDropdown<EnergyLevel>(
            label: 'Energy',
            value: _energy,
            items: EnergyLevel.values,
            labelOf: (item) => item.label,
            onChanged: (value) => setState(() => _energy = value),
          ),
          ModuleDateField(
            label: 'Observed at',
            value: _observedAt,
            includeTime: true,
            onChanged: (value) =>
                setState(() => _observedAt = value ?? _observedAt),
          ),
          ModuleTextField(
            controller: _temperature,
            label: 'Temperature (optional)',
            hint: 'e.g. 38.6',
            suffix: '°C',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: HealthValidators.validateTemperature,
          ),
          ModuleSwitchTile(
            title: 'Vet contacted',
            subtitle: 'Turn on if you have contacted your vet about this.',
            value: _vetContacted,
            onChanged: (value) => setState(() => _vetContacted = value),
          ),
          const SizedBox(height: 8),
          ModuleTextField(
            controller: _notes,
            label: 'Notes (optional)',
            hint: 'Context to share with your vet',
            maxLines: 3,
            validator: HealthValidators.validateNotes,
          ),
          if (_needsVetPrompt && !_vetContacted)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: vetBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: vetColor.withValues(alpha: isDark ? 0.45 : 0.35),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PhosphorIcon(
                      PhosphorIconsRegular.warningCircle,
                      size: 20,
                      color: vetColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Please consider contacting your vet promptly about '
                        'what you are logging for ${widget.pet.name}.',
                        style: textTheme.bodySmall?.copyWith(
                          color: vetColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Text(
            'For tracking only, not medical advice. Always contact your vet '
            'with any concerns.',
            style: textTheme.bodySmall,
          ),
          ModuleSaveBar(
            saveLabel: widget.existing == null ? 'Log symptom' : 'Save entry',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}
