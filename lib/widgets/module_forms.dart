import 'package:material_ui/material_ui.dart';

import 'module_widgets.dart';
import 'phosphor_shim.dart';

/// Form building blocks for care-module bottom sheets: consistent fields,
/// dropdowns, date/time pickers, and a save bar with inline validation.

/// Opens a scrollable modal bottom sheet for a module form.
Future<T?> showModuleSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.88,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: Theme.of(sheetContext).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Builder(builder: builder),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Labelled text field with optional suffix and keyboard type.
class ModuleTextField extends StatelessWidget {
  const ModuleTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.suffix,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? suffix;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        onChanged: onChanged,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          suffixText: suffix,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

/// Labelled dropdown for enum-like choices.
class ModuleDropdown<T> extends StatelessWidget {
  const ModuleDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: items
            .map(
              (item) => DropdownMenuItem<T>(
                value: item,
                child: Text(labelOf(item)),
              ),
            )
            .toList(),
        onChanged: (next) {
          if (next != null) onChanged(next);
        },
      ),
    );
  }
}

/// Date (and optional time) picker row used by module forms.
class ModuleDateField extends StatelessWidget {
  const ModuleDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.includeTime = false,
    this.firstDate,
    this.lastDate,
    this.allowClear = false,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool includeTime;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool allowClear;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? now,
      firstDate: firstDate ?? DateTime(now.year - 30),
      lastDate: lastDate ?? DateTime(now.year + 10),
    );
    if (picked == null || !context.mounted) return;
    var result = DateTime(
      picked.year,
      picked.month,
      picked.day,
      value?.hour ?? now.hour,
      value?.minute ?? now.minute,
    );
    if (includeTime) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(result),
      );
      if (time == null) return;
      result = DateTime(
        picked.year,
        picked.month,
        picked.day,
        time.hour,
        time.minute,
      );
    }
    onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final text = value == null
        ? 'Not set'
        : includeTime
            ? moduleDateTimeLabel(value!)
            : moduleDateLabel(value!);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Semantics(
        button: true,
        label: '$label: $text. Tap to change.',
        child: OutlinedButton.icon(
          onPressed: () => _pick(context),
          icon: const PhosphorIcon(PhosphorIconsRegular.calendarBlank,
              size: 20),
          label: Align(
            alignment: Alignment.centerLeft,
            child: Text('$label: $text'),
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            alignment: Alignment.centerLeft,
          ),
        ),
      ),
    );
  }
}

/// Switch row with title and subtitle for module forms/settings.
class ModuleSwitchTile extends StatelessWidget {
  const ModuleSwitchTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }
}

/// Cancel/save bar pinned at the bottom of a module form sheet.
class ModuleSaveBar extends StatelessWidget {
  const ModuleSaveBar({
    super.key,
    required this.saveLabel,
    required this.onSave,
    this.isSaving = false,
  });

  final String saveLabel;
  final VoidCallback onSave;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed:
                  isSaving ? null : () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: FilledButton.icon(
              onPressed: isSaving ? null : onSave,
              icon: const PhosphorIcon(PhosphorIconsBold.check, size: 18),
              label: Text(isSaving ? 'Saving…' : saveLabel),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Parses a decimal from form text, returning null when blank/invalid.
double? parseModuleDouble(String text) {
  final trimmed = text.trim().replaceAll(',', '');
  if (trimmed.isEmpty) return null;
  return double.tryParse(trimmed);
}

/// Parses an integer from form text, returning null when blank/invalid.
int? parseModuleInt(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  return int.tryParse(trimmed);
}
