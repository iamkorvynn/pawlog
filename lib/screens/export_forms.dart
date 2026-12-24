import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/models/export_bundle.dart';
import '../theme/pawlog_colors.dart';
import '../theme/pawlog_theme.dart';
import '../widgets/phosphor_shim.dart';

/// Checkbox list controlling which PawLog tables are included in a CSV export.
class ExportOptionsForm extends StatelessWidget {
  const ExportOptionsForm({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ExportOptions value;
  final ValueChanged<ExportOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final allSelected = value.selectedCount == 8;

    return Material(
      color: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${value.selectedCount} of 8 tables selected',
                  style: textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => onChanged(
                  allSelected
                      ? const ExportOptions(
                          includePets: false,
                          includeCareLogs: false,
                          includeWeights: false,
                          includeVetRecords: false,
                          includeMedications: false,
                          includeMeals: false,
                          includeWalks: false,
                          includeCosts: false,
                          includeGrooming: false,
                          includeTraining: false,
                          includeSymptoms: false,
                          includeDocuments: false,
                          includeVetAppointments: false,
                        )
                      : const ExportOptions(),
                ),
                child: Text(allSelected ? 'Clear all' : 'Select all'),
              ),
            ],
          ),
          _TableCheckboxTile(
            title: 'Pets',
            subtitle: 'Profiles, species, breed, microchip, and notes',
            value: value.includePets,
            onChanged: (checked) =>
                onChanged(value.copyWith(includePets: checked)),
          ),
          const Divider(),
          _TableCheckboxTile(
            title: 'Care logs',
            subtitle: 'Completed and skipped care tasks',
            value: value.includeCareLogs,
            onChanged: (checked) =>
                onChanged(value.copyWith(includeCareLogs: checked)),
          ),
          const Divider(),
          _TableCheckboxTile(
            title: 'Weights',
            subtitle: 'Dated weight measurements in kilograms',
            value: value.includeWeights,
            onChanged: (checked) =>
                onChanged(value.copyWith(includeWeights: checked)),
          ),
          const Divider(),
          _TableCheckboxTile(
            title: 'Vet records',
            subtitle: 'Visits, vaccines, clinics, and next-due dates',
            value: value.includeVetRecords,
            onChanged: (checked) =>
                onChanged(value.copyWith(includeVetRecords: checked)),
          ),
          const Divider(),
          _TableCheckboxTile(
            title: 'Medication doses',
            subtitle: 'Administration history with plan names',
            value: value.includeMedications,
            onChanged: (checked) =>
                onChanged(value.copyWith(includeMedications: checked)),
          ),
          const Divider(),
          _TableCheckboxTile(
            title: 'Meal logs',
            subtitle: 'Meals, food names, grams, and calories',
            value: value.includeMeals,
            onChanged: (checked) =>
                onChanged(value.copyWith(includeMeals: checked)),
          ),
          const Divider(),
          _TableCheckboxTile(
            title: 'Walk logs',
            subtitle: 'Walk duration, distance, intensity, and routes',
            value: value.includeWalks,
            onChanged: (checked) =>
                onChanged(value.copyWith(includeWalks: checked)),
          ),
          const Divider(),
          _TableCheckboxTile(
            title: 'Cost entries',
            subtitle: 'Care expenses, categories, dates, and amounts',
            value: value.includeCosts,
            onChanged: (checked) =>
                onChanged(value.copyWith(includeCosts: checked)),
          ),
          const Divider(),
          _TableCheckboxTile(
            title: 'Grooming sessions',
            subtitle: 'Services, groomers, costs, and next due dates',
            value: value.includeGrooming,
            onChanged: (checked) =>
                onChanged(value.copyWith(includeGrooming: checked)),
          ),
          const Divider(),
          _TableCheckboxTile(
            title: 'Training sessions',
            subtitle: 'Skills, duration, success rates, and milestones',
            value: value.includeTraining,
            onChanged: (checked) =>
                onChanged(value.copyWith(includeTraining: checked)),
          ),
          const Divider(),
          _TableCheckboxTile(
            title: 'Health diary',
            subtitle: 'Symptoms, severity, appetite, and energy',
            value: value.includeSymptoms,
            onChanged: (checked) =>
                onChanged(value.copyWith(includeSymptoms: checked)),
          ),
          const Divider(),
          _TableCheckboxTile(
            title: 'Documents',
            subtitle: 'Certificates, insurance, and expiry dates',
            value: value.includeDocuments,
            onChanged: (checked) =>
                onChanged(value.copyWith(includeDocuments: checked)),
          ),
          const Divider(),
          _TableCheckboxTile(
            title: 'Vet appointments',
            subtitle: 'Planned visits, clinics, and estimated costs',
            value: value.includeVetAppointments,
            onChanged: (checked) =>
                onChanged(value.copyWith(includeVetAppointments: checked)),
          ),
        ],
      ),
    );
  }
}

class _TableCheckboxTile extends StatelessWidget {
  const _TableCheckboxTile({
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
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: (checked) => onChanged(checked ?? false),
    );
  }
}

/// Formats a byte count into a compact human-readable string (`B`, `KB`, `MB`).
String formatExportSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Maximum characters rendered inside the preview sheet before truncating.
/// Copying always places the complete content on the clipboard.
const int _maxPreviewChars = 12000;

/// Opens a modal bottom sheet previewing [csv] with metadata and a full
/// copy-to-clipboard button.
Future<void> showCsvPreviewSheet(
  BuildContext context, {
  required String title,
  required String csv,
  required String filename,
  int? rowCount,
  String copyLabel = 'Copy CSV',
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final resolvedRows = rowCount ?? _countCsvDataRows(csv);
  final byteSize = utf8.encode(csv).length;
  final isTruncated = csv.length > _maxPreviewChars;
  final previewText = isTruncated ? csv.substring(0, _maxPreviewChars) : csv;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      final textTheme = Theme.of(ctx).textTheme;
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final rowLabel = '$resolvedRows ${resolvedRows == 1 ? 'row' : 'rows'}';

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.headlineSmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    filename,
                    style: textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? PawColors.darkSageSoft
                          : PawColors.sageSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      rowLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: isDark ? PawColors.darkSage : PawColors.sageDeep,
                      ),
                    ),
                  ),
                  Text(
                    formatExportSize(byteSize),
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(maxHeight: 280),
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(PawTheme.radiusInput),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    previewText,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
              if (isTruncated) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    PhosphorIcon(
                      PhosphorIconsRegular.info,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Showing first $_maxPreviewChars characters. Copying includes the full file.',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: csv));
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text('$filename copied to clipboard.'),
                          ),
                        );
                      },
                      icon: const PhosphorIcon(
                        PhosphorIconsRegular.copy,
                        size: 18,
                      ),
                      label: Text(copyLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Counts RFC 4180 data rows in [csv], excluding the header row.
int _countCsvDataRows(String csv) {
  if (csv.trim().isEmpty) return 0;
  var records = 0;
  var inQuotes = false;
  var hasContentInRecord = false;

  for (var i = 0; i < csv.length; i++) {
    final ch = csv[i];
    if (ch == '"') {
      hasContentInRecord = true;
      if (inQuotes && i + 1 < csv.length && csv[i + 1] == '"') {
        i++;
      } else {
        inQuotes = !inQuotes;
      }
    } else if ((ch == '\n' || ch == '\r') && !inQuotes) {
      if (ch == '\r' && i + 1 < csv.length && csv[i + 1] == '\n') {
        i++;
      }
      if (hasContentInRecord) {
        records++;
        hasContentInRecord = false;
      }
    } else {
      hasContentInRecord = true;
    }
  }
  if (hasContentInRecord) {
    records++;
  }
  return records > 0 ? records - 1 : 0;
}
