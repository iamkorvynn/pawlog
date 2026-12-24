import 'package:material_ui/material_ui.dart';

import '../data/pawlog_repository.dart';
import '../domain/logic/vaccination_forecaster.dart';
import '../domain/logic/vaccination_validators.dart';
import '../domain/models/pet_records.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/module_forms.dart';
import '../widgets/module_widgets.dart';

/// Bottom-sheet form for recording a vaccination for [pet].
Future<void> showVaccineRecordForm(
  BuildContext context, {
  required PetRecord pet,
}) {
  final initialNow = PawLogScope.of(context).now;
  return showModuleSheet<void>(
    context,
    title: 'Add vaccine — ${pet.name}',
    builder: (_) => _VaccineRecordForm(pet: pet, initialNow: initialNow),
  );
}

class _VaccineRecordForm extends StatefulWidget {
  const _VaccineRecordForm({
    required this.pet,
    required this.initialNow,
  });

  final PetRecord pet;
  final DateTime initialNow;

  @override
  State<_VaccineRecordForm> createState() => _VaccineRecordFormState();
}

class _VaccineRecordFormState extends State<_VaccineRecordForm> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _clinic = TextEditingController();
  final _batchNumber = TextEditingController();
  final _manufacturer = TextEditingController();
  final _cost = TextEditingController();
  final _notes = TextEditingController();

  late DateTime _givenDate = widget.initialNow;
  DateTime? _nextDueDate;
  int? _suggestedIntervalDays;
  bool _nextDueManuallyEdited = false;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _clinic.dispose();
    _batchNumber.dispose();
    _manufacturer.dispose();
    _cost.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _onTitleChanged(String value) {
    final interval = VaccinationForecaster.standardIntervalDays(value);
    setState(() {
      _suggestedIntervalDays = interval;
      if (!_nextDueManuallyEdited) {
        _nextDueDate = interval == null
            ? null
            : VaccinationForecaster.nextDueFrom(
                givenAt: _givenDate,
                intervalDays: interval,
              );
      }
    });
  }

  void _onGivenDateChanged(DateTime? value) {
    if (value == null) return;
    setState(() {
      _givenDate = value;
      if (!_nextDueManuallyEdited && _suggestedIntervalDays != null) {
        _nextDueDate = VaccinationForecaster.nextDueFrom(
          givenAt: _givenDate,
          intervalDays: _suggestedIntervalDays!,
        );
      }
    });
  }

  void _applySuggestedNextDue() {
    final interval = _suggestedIntervalDays;
    if (interval == null) return;
    setState(() {
      _nextDueManuallyEdited = false;
      _nextDueDate = VaccinationForecaster.nextDueFrom(
        givenAt: _givenDate,
        intervalDays: interval,
      );
    });
  }

  String? _validateCost(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = parseModuleDouble(trimmed);
    if (parsed == null || !parsed.isFinite || parsed < 0) {
      return 'Enter a valid non-negative cost.';
    }
    return null;
  }

  String? _nullIfBlank(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final dateError =
        VaccinationValidators.validateDates(_givenDate, _nextDueDate);
    if (dateError != null) {
      showModuleSnack(context, dateError);
      return;
    }

    setState(() => _saving = true);
    try {
      await PawLogScope.of(context).createVetRecord(
        VetRecordDraft(
          petId: widget.pet.id,
          title: _title.text.trim(),
          date: _givenDate,
          nextDueDate: _nextDueDate,
          clinic: _nullIfBlank(_clinic.text),
          batchNumber: _nullIfBlank(_batchNumber.text),
          manufacturer: _nullIfBlank(_manufacturer.text),
          cost: parseModuleDouble(_cost.text),
          notes: _nullIfBlank(_notes.text),
          isVaccine: true,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the vaccine record.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final dateError =
        VaccinationValidators.validateDates(_givenDate, _nextDueDate);
    final suggestedInterval = _suggestedIntervalDays;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleTextField(
            controller: _title,
            label: 'Vaccine title',
            hint: 'e.g. Rabies, Distemper, FVRCP',
            validator: VaccinationValidators.validateTitle,
            onChanged: _onTitleChanged,
          ),
          ModuleDateField(
            label: 'Given date',
            value: _givenDate,
            onChanged: _onGivenDateChanged,
          ),
          ModuleDateField(
            label: 'Next due date (optional)',
            value: _nextDueDate,
            allowClear: true,
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _nextDueManuallyEdited = true;
                _nextDueDate = value;
              });
            },
          ),
          if (suggestedInterval != null || _nextDueDate != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  if (suggestedInterval != null)
                    Expanded(
                      child: Text(
                        _nextDueManuallyEdited
                            ? 'Standard interval: $suggestedInterval days'
                            : 'Auto-suggested (+$suggestedInterval days)',
                        style: textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? PawColors.darkOnSurfaceMuted
                              : PawColors.inkMuted,
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  if (suggestedInterval != null && _nextDueManuallyEdited)
                    TextButton(
                      onPressed: _applySuggestedNextDue,
                      child: const Text('Use suggested'),
                    ),
                  if (_nextDueDate != null)
                    TextButton(
                      onPressed: () => setState(() {
                        _nextDueManuallyEdited = true;
                        _nextDueDate = null;
                      }),
                      child: const Text('Clear date'),
                    ),
                ],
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
          ModuleTextField(
            controller: _clinic,
            label: 'Clinic (optional)',
          ),
          ModuleTextField(
            controller: _batchNumber,
            label: 'Batch number (optional)',
            validator: VaccinationValidators.validateBatchNumber,
          ),
          ModuleTextField(
            controller: _manufacturer,
            label: 'Manufacturer (optional)',
            validator: VaccinationValidators.validateManufacturer,
          ),
          ModuleTextField(
            controller: _cost,
            label: 'Cost (optional)',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: _validateCost,
          ),
          ModuleTextField(
            controller: _notes,
            label: 'Notes (optional)',
            maxLines: 2,
          ),
          ModuleSaveBar(
            saveLabel: 'Add vaccine',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}
