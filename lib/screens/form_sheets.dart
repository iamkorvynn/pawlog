import 'package:material_ui/material_ui.dart';

import '../data/pawlog_repository.dart';
import '../domain/logic/date_utils.dart';
import '../domain/logic/validators.dart';
import '../domain/models/app_preferences.dart';
import '../domain/models/care_type.dart';
import '../domain/models/pet_records.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/paw_icons.dart';
import '../widgets/phosphor_shim.dart';

/// Opens modal bottom sheet to add or edit a recurring care schedule.
Future<void> showCareScheduleSheet(
  BuildContext context, {
  required int petId,
  CareScheduleRecord? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _CareScheduleSheet(petId: petId, existing: existing),
  );
}

class _CareScheduleSheet extends StatefulWidget {
  const _CareScheduleSheet({required this.petId, this.existing});

  final int petId;
  final CareScheduleRecord? existing;

  @override
  State<_CareScheduleSheet> createState() => _CareScheduleSheetState();
}

class _CareScheduleSheetState extends State<_CareScheduleSheet> {
  late CareType _careType;
  late TextEditingController _labelController;
  late TextEditingController _intervalController;
  late DateTime _nextDueDate;
  String? _labelError;
  String? _intervalError;
  int _shakeCount = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _careType = e?.careType ?? CareType.feeding;
    _labelController = TextEditingController(text: e?.label ?? '');
    _intervalController = TextEditingController(
      text: (e?.intervalDays ?? _careType.defaultIntervalDays).toString(),
    );
    _nextDueDate = PawDateUtils.dateOnly(e?.nextDueAt ?? DateTime.now());
  }

  @override
  void dispose() {
    _labelController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _nextDueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _nextDueDate = PawDateUtils.dateOnly(picked));
    }
  }

  Future<void> _save() async {
    final labelErr = PawValidators.scheduleLabel(_labelController.text);
    final intervalErr = PawValidators.intervalDays(_intervalController.text);
    setState(() {
      _labelError = labelErr;
      _intervalError = intervalErr;
    });
    if (labelErr != null || intervalErr != null) {
      setState(() => _shakeCount += 1);
      return;
    }

    setState(() => _saving = true);
    final controller = PawLogScope.of(context);
    final draft = CareScheduleDraft(
      petId: widget.petId,
      careType: _careType,
      label: _labelController.text,
      intervalDays: int.parse(_intervalController.text.trim()),
      startDate: widget.existing?.startDate ?? _nextDueDate,
      nextDueAt: _nextDueDate,
      isEnabled: widget.existing?.isEnabled ?? true,
    );

    if (widget.existing == null) {
      await controller.createSchedule(draft);
    } else {
      await controller.updateSchedule(widget.existing!.id, draft);
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: ShakingField(
          triggerCount: _shakeCount,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.existing == null
                    ? 'Add care schedule'
                    : 'Edit care schedule',
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 14),
              Text('Care type', style: textTheme.labelMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: CareType.values.map((type) {
                  final selected = type == _careType;
                  return ChoiceChip(
                    selected: selected,
                    showCheckmark: false,
                    avatar: PhosphorIcon(
                      PawIcons.careType(type),
                      size: 16,
                      color: selected
                          ? Theme.of(context).colorScheme.onPrimary
                          : null,
                    ),
                    label: Text(type.shortLabel),
                    onSelected: (_) {
                      setState(() {
                        _careType = type;
                        if (widget.existing == null) {
                          _intervalController.text =
                              type.defaultIntervalDays.toString();
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _labelController,
                decoration: InputDecoration(
                  labelText: 'Custom label (optional)',
                  hintText: _careType.label,
                  errorText: _labelError,
                ),
                onChanged: (_) {
                  if (_labelError != null) setState(() => _labelError = null);
                },
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _intervalController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Every (days)',
                        errorText: _intervalError,
                      ),
                      onChanged: (_) {
                        if (_intervalError != null) {
                          setState(() => _intervalError = null);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(14),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Next due',
                          suffixIcon: Center(
                            widthFactor: 1,
                            child: PhosphorIcon(
                              PhosphorIconsRegular.calendarBlank,
                              size: 20,
                            ),
                          ),
                        ),
                        child: Text(
                          PawDateUtils.formatMonthDay(_nextDueDate),
                          style: textTheme.bodyLarge,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(
                    widget.existing == null ? 'Save schedule' : 'Update schedule',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens modal bottom sheet to record a new weight measurement.
Future<void> showAddWeightSheet(
  BuildContext context, {
  required int petId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _AddWeightSheet(petId: petId),
  );
}

class _AddWeightSheet extends StatefulWidget {
  const _AddWeightSheet({required this.petId});

  final int petId;

  @override
  State<_AddWeightSheet> createState() => _AddWeightSheetState();
}

class _AddWeightSheetState extends State<_AddWeightSheet> {
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _recordedAt = PawDateUtils.dateOnly(DateTime.now());
  int? _bodyConditionScore;
  String? _weightError;
  int _shakeCount = 0;
  bool _saving = false;

  @override
  void dispose() {
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _recordedAt,
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _recordedAt = PawDateUtils.dateOnly(picked));
    }
  }

  Future<void> _save() async {
    final controller = PawLogScope.of(context);
    final unit = controller.weightUnit;
    final err = PawValidators.requiredWeight(_weightController.text, unit);
    setState(() => _weightError = err);
    if (err != null) {
      setState(() => _shakeCount += 1);
      return;
    }

    final parsed = double.parse(_weightController.text.trim());
    final kg = unit.toKg(parsed);
    setState(() => _saving = true);
    await controller.addWeightEntry(
      petId: widget.petId,
      weightKg: kg,
      recordedAt: _recordedAt,
      notes: _notesController.text,
      bodyConditionScore: _bodyConditionScore,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final unit = PawLogScope.of(context).weightUnit;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: ShakingField(
          triggerCount: _shakeCount,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Log weight', style: textTheme.headlineSmall),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _weightController,
                      autofocus: true,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Weight (${unit.symbol})',
                        errorText: _weightError,
                      ),
                      onChanged: (_) {
                        if (_weightError != null) {
                          setState(() => _weightError = null);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(14),
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Date'),
                        child: Text(
                          PawDateUtils.formatMonthDay(_recordedAt),
                          style: textTheme.bodyLarge,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int?>(
                initialValue: _bodyConditionScore,
                decoration: const InputDecoration(
                  labelText: 'Body condition (1–9, optional)',
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Not recorded'),
                  ),
                  for (var score = 1; score <= 9; score++)
                    DropdownMenuItem<int?>(
                      value: score,
                      child: Text(
                        '$score — ${score <= 3 ? 'Underweight' : score <= 5 ? 'Ideal' : score <= 7 ? 'Overweight' : 'Obese'}',
                      ),
                    ),
                ],
                onChanged: (value) =>
                    setState(() => _bodyConditionScore = value),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: const Text('Save weight'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens modal bottom sheet to add or edit a vet/vaccine record.
Future<void> showVetRecordSheet(
  BuildContext context, {
  required int petId,
  VetRecord? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _VetRecordSheet(petId: petId, existing: existing),
  );
}

class _VetRecordSheet extends StatefulWidget {
  const _VetRecordSheet({required this.petId, this.existing});

  final int petId;
  final VetRecord? existing;

  @override
  State<_VetRecordSheet> createState() => _VetRecordSheetState();
}

class _VetRecordSheetState extends State<_VetRecordSheet> {
  late TextEditingController _titleController;
  late TextEditingController _clinicController;
  late TextEditingController _notesController;
  late TextEditingController _costController;
  late TextEditingController _batchController;
  late TextEditingController _manufacturerController;
  late DateTime _date;
  DateTime? _nextDueDate;
  late bool _isVaccine;
  String? _titleError;
  String? _clinicError;
  String? _dateError;
  int _shakeCount = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleController = TextEditingController(text: e?.title ?? '');
    _clinicController = TextEditingController(text: e?.clinic ?? '');
    _notesController = TextEditingController(text: e?.notes ?? '');
    _costController =
        TextEditingController(text: e?.cost?.toStringAsFixed(0) ?? '');
    _batchController = TextEditingController(text: e?.batchNumber ?? '');
    _manufacturerController =
        TextEditingController(text: e?.manufacturer ?? '');
    _date = PawDateUtils.dateOnly(e?.date ?? DateTime.now());
    _nextDueDate =
        e?.nextDueDate == null ? null : PawDateUtils.dateOnly(e!.nextDueDate!);
    _isVaccine = e?.isVaccine ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _clinicController.dispose();
    _notesController.dispose();
    _costController.dispose();
    _batchController.dispose();
    _manufacturerController.dispose();
    super.dispose();
  }

  Future<void> _pickVisitDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1990),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _date = PawDateUtils.dateOnly(picked);
        _dateError =
            PawValidators.vetDates(date: _date, nextDueDate: _nextDueDate);
      });
    }
  }

  Future<void> _pickNextDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _nextDueDate ?? PawDateUtils.addDays(_date, 365),
      firstDate: DateTime(1990),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _nextDueDate = PawDateUtils.dateOnly(picked);
        _dateError =
            PawValidators.vetDates(date: _date, nextDueDate: _nextDueDate);
      });
    }
  }

  Future<void> _save() async {
    final titleErr = PawValidators.vetTitle(_titleController.text);
    final clinicErr = PawValidators.clinic(_clinicController.text);
    final dateErr =
        PawValidators.vetDates(date: _date, nextDueDate: _nextDueDate);

    setState(() {
      _titleError = titleErr;
      _clinicError = clinicErr;
      _dateError = dateErr;
    });
    if (titleErr != null || clinicErr != null || dateErr != null) {
      setState(() => _shakeCount += 1);
      return;
    }

    setState(() => _saving = true);
    final controller = PawLogScope.of(context);
    final draft = VetRecordDraft(
      petId: widget.petId,
      title: _titleController.text,
      date: _date,
      nextDueDate: _nextDueDate,
      clinic: _clinicController.text,
      notes: _notesController.text,
      isVaccine: _isVaccine,
      cost: double.tryParse(_costController.text.trim()),
      batchNumber: _batchController.text,
      manufacturer: _manufacturerController.text,
    );
    if (widget.existing == null) {
      await controller.createVetRecord(draft);
    } else {
      await controller.updateVetRecord(widget.existing!.id, draft);
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: ShakingField(
          triggerCount: _shakeCount,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.existing == null ? 'Add health record' : 'Edit record',
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 14),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: false,
                    label: Text('Vet visit'),
                    icon: PhosphorIcon(
                      PhosphorIconsRegular.stethoscope,
                      size: 16,
                    ),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Vaccine'),
                    icon: PhosphorIcon(
                      PhosphorIconsRegular.syringe,
                      size: 16,
                    ),
                  ),
                ],
                selected: {_isVaccine},
                onSelectionChanged: (s) =>
                    setState(() => _isVaccine = s.first),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title *',
                  hintText: _isVaccine ? 'e.g. Rabies booster' : 'e.g. Annual checkup',
                  errorText: _titleError,
                ),
                onChanged: (_) {
                  if (_titleError != null) setState(() => _titleError = null);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _clinicController,
                decoration: InputDecoration(
                  labelText: 'Clinic (optional)',
                  errorText: _clinicError,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _pickVisitDate,
                      borderRadius: BorderRadius.circular(14),
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Date'),
                        child: Text(
                          PawDateUtils.formatMonthDay(_date),
                          style: textTheme.bodyLarge,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _pickNextDueDate,
                      borderRadius: BorderRadius.circular(14),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Next due',
                          suffixIcon: _nextDueDate == null
                              ? null
                              : IconButton(
                                  icon: const PhosphorIcon(
                                    PhosphorIconsRegular.x,
                                    size: 16,
                                  ),
                                  onPressed: () => setState(() {
                                    _nextDueDate = null;
                                    _dateError = null;
                                  }),
                                ),
                        ),
                        child: Text(
                          _nextDueDate == null
                              ? 'None'
                              : PawDateUtils.formatMonthDay(_nextDueDate!),
                          style: textTheme.bodyLarge,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_dateError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _dateError!,
                  style: textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _costController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Cost (optional)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _batchController,
                      decoration: const InputDecoration(
                        labelText: 'Batch no. (optional)',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _manufacturerController,
                decoration: const InputDecoration(
                  labelText: 'Manufacturer (optional)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(
                    widget.existing == null ? 'Save record' : 'Update record',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Action sheet for snoozing or skipping a scheduled task (with undo snackbar).
Future<void> showTaskActionsSheet(
  BuildContext context, {
  required ScheduledTask task,
}) async {
  final controller = PawLogScope.of(context);
  final messenger = ScaffoldMessenger.of(context);

  await showModalBottomSheet<void>(
    context: context,
    builder: (ctx) {
      final textTheme = Theme.of(ctx).textTheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(task.schedule.displayTitle, style: textTheme.headlineSmall),
              const SizedBox(height: 2),
              Text(
                task.pet.name,
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text('SNOOZE BY', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [1, 2, 3, 7].map((days) {
                  return OutlinedButton(
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      await controller.snoozeSchedule(
                        scheduleId: task.schedule.id,
                        days: days,
                      );
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            'Snoozed ${task.schedule.displayTitle} by $days ${days == 1 ? 'day' : 'days'}.',
                          ),
                        ),
                      );
                    },
                    child: Text('+$days ${days == 1 ? 'day' : 'days'}'),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const PhosphorIcon(
                  PhosphorIconsRegular.skipForward,
                  size: 22,
                ),
                title: const Text('Skip this occurrence'),
                subtitle: const Text(
                  'Advances next due date and logs a skipped entry (undoable).',
                ),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final logId = await controller.skipSchedule(
                    scheduleId: task.schedule.id,
                  );
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        'Skipped ${task.schedule.displayTitle} for ${task.pet.name}.',
                      ),
                      action: SnackBarAction(
                        label: 'Undo',
                        onPressed: () => controller.undoCareLog(logId),
                      ),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const PhosphorIcon(
                  PhosphorIconsRegular.trash,
                  size: 22,
                  color: PawColors.clay,
                ),
                title: const Text(
                  'Delete schedule',
                  style: TextStyle(color: PawColors.clay),
                ),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await controller.deleteSchedule(task.schedule.id);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Extension helper to convert a raw input weight in the active unit to kg.
double? parseOptionalWeightKg(String raw, WeightUnit unit) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final value = double.tryParse(trimmed);
  if (value == null || !value.isFinite || value <= 0) return null;
  return unit.toKg(value);
}
