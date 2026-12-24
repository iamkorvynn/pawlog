import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../domain/logic/date_utils.dart';
import '../domain/logic/reminder_validators.dart';
import '../domain/models/reminder_preferences.dart';
import '../state/pawlog_controller.dart';
import '../widgets/module_forms.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';

/// Opens a bottom sheet to edit reminder digest, quiet hours, and alert
/// preferences persisted on [PawLogController].
Future<void> showReminderPreferencesSheet(BuildContext context) {
  final controller = PawLogScope.of(context);
  return showModuleSheet<void>(
    context,
    title: 'Reminder preferences',
    builder: (sheetContext) => ReminderPreferencesForm(
      initial: controller.reminderPreferences,
      onSave: (prefs) async {
        await controller.setReminderPreferences(prefs);
        if (sheetContext.mounted) {
          Navigator.of(sheetContext).pop();
        }
        if (context.mounted) {
          showModuleSnack(context, 'Reminder preferences saved.');
        }
      },
    ),
  );
}

/// Stateful form for editing [ReminderPreferences] with inline quiet-hours
/// validation.
class ReminderPreferencesForm extends StatefulWidget {
  const ReminderPreferencesForm({
    super.key,
    required this.initial,
    required this.onSave,
  });

  final ReminderPreferences initial;
  final FutureOr<void> Function(ReminderPreferences preferences) onSave;

  @override
  State<ReminderPreferencesForm> createState() =>
      _ReminderPreferencesFormState();
}

class _ReminderPreferencesFormState extends State<ReminderPreferencesForm> {
  static final List<int> _hours = List<int>.generate(24, (index) => index);

  late bool _digestEnabled = widget.initial.digestEnabled;
  late int _digestHour = widget.initial.digestHour;
  late int _digestMinute = widget.initial.digestMinute;
  late bool _quietHoursEnabled = widget.initial.quietHoursEnabled;
  late int _quietStartHour = widget.initial.quietStartHour;
  late int _quietEndHour = widget.initial.quietEndHour;
  late bool _overdueAlertsEnabled = widget.initial.overdueAlertsEnabled;
  late bool _vaccineAlertsEnabled = widget.initial.vaccineAlertsEnabled;
  late bool _documentAlertsEnabled = widget.initial.documentAlertsEnabled;
  bool _saving = false;

  String? get _quietWindowError => _quietHoursEnabled
      ? ReminderValidators.validateQuietWindow(
          _quietStartHour,
          _quietEndHour,
        )
      : null;

  String _formatDigestTime() {
    return PawDateUtils.formatTime(
      DateTime(2000, 1, 1, _digestHour, _digestMinute),
    );
  }

  String _formatHour(int hour) => '${hour.toString().padLeft(2, '0')}:00';

  Future<void> _pickDigestTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _digestHour, minute: _digestMinute),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _digestHour = picked.hour;
      _digestMinute = picked.minute;
    });
  }

  Future<void> _save() async {
    if (_quietWindowError != null) return;
    setState(() => _saving = true);
    final updated = widget.initial.copyWith(
      digestEnabled: _digestEnabled,
      digestHour: _digestHour,
      digestMinute: _digestMinute,
      quietHoursEnabled: _quietHoursEnabled,
      quietStartHour: _quietStartHour,
      quietEndHour: _quietEndHour,
      overdueAlertsEnabled: _overdueAlertsEnabled,
      vaccineAlertsEnabled: _vaccineAlertsEnabled,
      documentAlertsEnabled: _documentAlertsEnabled,
    );
    try {
      await widget.onSave(updated);
      if (mounted) {
        setState(() => _saving = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save reminder preferences.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quietError = _quietWindowError;
    final digestTimeText = _formatDigestTime();
    final textTheme = Theme.of(context).textTheme;
    final errorColor = Theme.of(context).colorScheme.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ModuleSwitchTile(
          title: 'Daily digest',
          subtitle: 'Combine overdue and due-today tasks into one summary.',
          value: _digestEnabled,
          onChanged: (value) => setState(() => _digestEnabled = value),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Semantics(
            button: true,
            label: 'Digest time: $digestTimeText. Tap to change.',
            child: OutlinedButton.icon(
              onPressed: _digestEnabled ? _pickDigestTime : null,
              icon: const PhosphorIcon(PhosphorIconsRegular.clock, size: 20),
              label: Align(
                alignment: Alignment.centerLeft,
                child: Text('Digest time: $digestTimeText'),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                alignment: Alignment.centerLeft,
              ),
            ),
          ),
        ),
        ModuleSwitchTile(
          title: 'Quiet hours',
          subtitle: 'Defer non-urgent reminders until the quiet window ends.',
          value: _quietHoursEnabled,
          onChanged: (value) => setState(() => _quietHoursEnabled = value),
        ),
        if (_quietHoursEnabled) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ModuleDropdown<int>(
                  label: 'Start hour',
                  value: _quietStartHour,
                  items: _hours,
                  labelOf: _formatHour,
                  onChanged: (value) =>
                      setState(() => _quietStartHour = value),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ModuleDropdown<int>(
                  label: 'End hour',
                  value: _quietEndHour,
                  items: _hours,
                  labelOf: _formatHour,
                  onChanged: (value) => setState(() => _quietEndHour = value),
                ),
              ),
            ],
          ),
          if (quietError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PhosphorIcon(
                    PhosphorIconsRegular.warningCircle,
                    size: 18,
                    color: errorColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      quietError,
                      style: textTheme.bodySmall?.copyWith(color: errorColor),
                    ),
                  ),
                ],
              ),
            ),
        ],
        const Divider(height: 24),
        Text('Alert categories', style: textTheme.titleSmall),
        const SizedBox(height: 4),
        ModuleSwitchTile(
          title: 'Overdue alerts',
          subtitle: 'Send urgent reminders for overdue care tasks.',
          value: _overdueAlertsEnabled,
          onChanged: (value) =>
              setState(() => _overdueAlertsEnabled = value),
        ),
        ModuleSwitchTile(
          title: 'Vaccine alerts',
          subtitle: 'Include overdue vaccine schedules in reminders.',
          value: _vaccineAlertsEnabled,
          onChanged: (value) =>
              setState(() => _vaccineAlertsEnabled = value),
        ),
        ModuleSwitchTile(
          title: 'Document alerts',
          subtitle: 'Remind before stored pet documents expire.',
          value: _documentAlertsEnabled,
          onChanged: (value) =>
              setState(() => _documentAlertsEnabled = value),
        ),
        ModuleSaveBar(
          saveLabel: 'Save preferences',
          isSaving: _saving,
          onSave: _save,
        ),
      ],
    );
  }
}
