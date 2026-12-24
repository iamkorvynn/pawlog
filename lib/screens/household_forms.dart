import 'package:material_ui/material_ui.dart';

import '../domain/logic/bulk_care.dart';
import '../domain/logic/household_validators.dart';
import '../domain/models/household.dart';
import '../domain/models/pet_records.dart';
import '../state/pawlog_controller.dart';
import '../widgets/module_forms.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';

/// Opens a bottom sheet to apply a [BulkAction] across [tasks].
Future<void> showBulkCareSheet(
  BuildContext context, {
  required List<ScheduledTask> tasks,
  BulkAction initialAction = BulkAction.complete,
}) {
  return showModuleSheet<void>(
    context,
    title: 'Bulk care (${tasks.length})',
    builder: (_) => _BulkCareSheet(
      tasks: tasks,
      initialAction: initialAction,
    ),
  );
}

/// Compact row of quick triggers for starting a bulk care action.
class BulkActionButtons extends StatelessWidget {
  const BulkActionButtons({
    super.key,
    required this.count,
    required this.onAction,
  });

  final int count;
  final ValueChanged<BulkAction> onAction;

  @override
  Widget build(BuildContext context) {
    final enabled = count > 0;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: enabled ? () => onAction(BulkAction.complete) : null,
          icon: const PhosphorIcon(PhosphorIconsBold.check, size: 16),
          label: Text(enabled ? 'Complete ($count)' : 'Complete'),
        ),
        OutlinedButton.icon(
          onPressed: enabled ? () => onAction(BulkAction.snooze) : null,
          icon: const PhosphorIcon(PhosphorIconsRegular.clock, size: 16),
          label: const Text('Snooze'),
        ),
        OutlinedButton.icon(
          onPressed: enabled ? () => onAction(BulkAction.skip) : null,
          icon: const PhosphorIcon(PhosphorIconsRegular.skipForward, size: 16),
          label: const Text('Skip'),
        ),
      ],
    );
  }
}

class _BulkCareSheet extends StatefulWidget {
  const _BulkCareSheet({
    required this.tasks,
    required this.initialAction,
  });

  final List<ScheduledTask> tasks;
  final BulkAction initialAction;

  @override
  State<_BulkCareSheet> createState() => _BulkCareSheetState();
}

class _BulkCareSheetState extends State<_BulkCareSheet> {
  final _formKey = GlobalKey<FormState>();
  final _snoozeDays = TextEditingController(text: '1');
  late BulkAction _action = widget.initialAction;
  bool _saving = false;

  @override
  void dispose() {
    _snoozeDays.dispose();
    super.dispose();
  }

  Future<void> _execute() async {
    final selectionError = BulkCare.validateBulkSelection(widget.tasks);
    if (selectionError != null) {
      showModuleSnack(context, selectionError);
      return;
    }

    int? snoozeDays;
    if (_action == BulkAction.snooze) {
      if (!_formKey.currentState!.validate()) return;
      snoozeDays = parseModuleInt(_snoozeDays.text);
      final snoozeError =
          HouseholdValidators.validateBulkSnoozeDays(snoozeDays);
      if (snoozeError != null) {
        showModuleSnack(context, snoozeError);
        return;
      }
    }

    setState(() => _saving = true);
    final controller = PawLogScope.of(context);
    final scheduleIds =
        widget.tasks.map((task) => task.schedule.id).toList(growable: false);

    try {
      final ({List<int> succeeded, List<int> failed}) outcome;
      switch (_action) {
        case BulkAction.complete:
          outcome = await controller.bulkCompleteSchedules(scheduleIds);
        case BulkAction.snooze:
          outcome = await controller.bulkSnoozeSchedules(
            scheduleIds,
            days: snoozeDays!,
          );
        case BulkAction.skip:
          outcome = await controller.bulkSkipSchedules(scheduleIds);
      }

      if (!mounted) return;
      final summary = BulkCareResult(
        action: _action,
        succeededScheduleIds: outcome.succeeded,
        failedScheduleIds: outcome.failed,
      ).summary;
      showModuleSnack(context, summary);
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not run bulk action.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectionError = BulkCare.validateBulkSelection(widget.tasks);
    if (selectionError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            selectionError,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ),
        ],
      );
    }

    final saveLabel = switch (_action) {
      BulkAction.complete => 'Complete all',
      BulkAction.snooze => 'Snooze all',
      BulkAction.skip => 'Skip all',
    };

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Action',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<BulkAction>(
              showSelectedIcon: false,
              segments: [
                for (final action in BulkAction.values)
                  ButtonSegment<BulkAction>(
                    value: action,
                    label: Text(action.label),
                  ),
              ],
              selected: {_action},
              onSelectionChanged: (selection) {
                if (selection.isNotEmpty) {
                  setState(() => _action = selection.first);
                }
              },
            ),
          ),
          const SizedBox(height: 16),
          if (_action == BulkAction.snooze)
            ModuleTextField(
              controller: _snoozeDays,
              label: 'Snooze by how many days?',
              suffix: 'days',
              hint:
                  '${HouseholdValidators.minBulkSnoozeDays}–${HouseholdValidators.maxBulkSnoozeDays}',
              keyboardType: TextInputType.number,
              validator: (value) => HouseholdValidators.validateBulkSnoozeDays(
                parseModuleInt(value ?? ''),
              ),
            ),
          Text(
            BulkCare.describeBulkAction(_action, widget.tasks.length),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'This will apply to ${widget.tasks.length} selected '
            '${widget.tasks.length == 1 ? 'task' : 'tasks'}.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8),
          ModuleSaveBar(
            saveLabel: saveLabel,
            isSaving: _saving,
            onSave: _execute,
          ),
        ],
      ),
    );
  }
}
