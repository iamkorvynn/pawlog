import 'package:material_ui/material_ui.dart';

import '../domain/logic/csv_exporter.dart';
import '../domain/logic/export_filename.dart';
import '../domain/models/export_bundle.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../theme/pawlog_theme.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'export_forms.dart';

/// Export center for generating table-level CSV documents and full JSON
/// backups, previewing content, and copying files to the clipboard.
class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  ExportOptions _options = const ExportOptions();
  bool _preparingBackup = false;

  List<_ExportEntry> _buildEntries(PawLogController controller) {
    final date = controller.now;
    final petNameById = {
      for (final pet in controller.pets) pet.id: pet.name,
    };
    final planNameById = {
      for (final plan in controller.medicationPlans) plan.id: plan.name,
    };

    final entries = <_ExportEntry>[];

    void add({
      required bool include,
      required String table,
      required String title,
      required PhosphorIconData icon,
      required int rowCount,
      required String Function() buildCsv,
    }) {
      if (!include) return;
      entries.add(
        _ExportEntry(
          title: title,
          icon: icon,
          file: ExportFile(
            name: ExportFilename.forTable(table, date),
            content: buildCsv(),
            format: ExportFormat.csv,
            rowCount: rowCount,
          ),
        ),
      );
    }

    add(
      include: _options.includePets,
      table: 'pets',
      title: 'Pets',
      icon: PhosphorIconsRegular.pawPrint,
      rowCount: controller.pets.length,
      buildCsv: () => CsvExporter.petsCsv(controller.pets),
    );
    add(
      include: _options.includeCareLogs,
      table: 'care-logs',
      title: 'Care logs',
      icon: PhosphorIconsRegular.clipboardText,
      rowCount: controller.logs.length,
      buildCsv: () => CsvExporter.careLogsCsv(controller.logs, petNameById),
    );
    add(
      include: _options.includeWeights,
      table: 'weights',
      title: 'Weights',
      icon: PhosphorIconsRegular.scales,
      rowCount: controller.weights.length,
      buildCsv: () => CsvExporter.weightsCsv(controller.weights, petNameById),
    );
    add(
      include: _options.includeVetRecords,
      table: 'vet-records',
      title: 'Vet records',
      icon: PhosphorIconsRegular.stethoscope,
      rowCount: controller.vetRecords.length,
      buildCsv: () =>
          CsvExporter.vetRecordsCsv(controller.vetRecords, petNameById),
    );
    add(
      include: _options.includeMedications,
      table: 'medication-doses',
      title: 'Medication doses',
      icon: PhosphorIconsRegular.pill,
      rowCount: controller.medicationDoses.length,
      buildCsv: () => CsvExporter.medicationDosesCsv(
        controller.medicationDoses,
        petNameById,
        planNameById,
      ),
    );
    add(
      include: _options.includeMeals,
      table: 'meals',
      title: 'Meal logs',
      icon: PhosphorIconsRegular.bowlFood,
      rowCount: controller.mealLogs.length,
      buildCsv: () => CsvExporter.mealsCsv(controller.mealLogs, petNameById),
    );
    add(
      include: _options.includeWalks,
      table: 'walks',
      title: 'Walk logs',
      icon: PhosphorIconsRegular.personSimpleWalk,
      rowCount: controller.walkLogs.length,
      buildCsv: () => CsvExporter.walksCsv(controller.walkLogs, petNameById),
    );
    add(
      include: _options.includeCosts,
      table: 'costs',
      title: 'Cost entries',
      icon: PhosphorIconsRegular.chartBar,
      rowCount: controller.costEntries.length,
      buildCsv: () =>
          CsvExporter.costsCsv(controller.costEntries, petNameById),
    );
    add(
      include: _options.includeGrooming,
      table: 'grooming',
      title: 'Grooming sessions',
      icon: PhosphorIconsRegular.scissors,
      rowCount: controller.groomingLogs.length,
      buildCsv: () =>
          CsvExporter.groomingCsv(controller.groomingLogs, petNameById),
    );
    add(
      include: _options.includeTraining,
      table: 'training',
      title: 'Training sessions',
      icon: PhosphorIconsRegular.trophy,
      rowCount: controller.trainingEntries.length,
      buildCsv: () =>
          CsvExporter.trainingCsv(controller.trainingEntries, petNameById),
    );
    add(
      include: _options.includeSymptoms,
      table: 'health-diary',
      title: 'Health diary',
      icon: PhosphorIconsRegular.heartbeat,
      rowCount: controller.symptomEntries.length,
      buildCsv: () =>
          CsvExporter.symptomsCsv(controller.symptomEntries, petNameById),
    );
    add(
      include: _options.includeDocuments,
      table: 'documents',
      title: 'Documents',
      icon: PhosphorIconsRegular.identificationCard,
      rowCount: controller.petDocuments.length,
      buildCsv: () =>
          CsvExporter.documentsCsv(controller.petDocuments, petNameById),
    );
    add(
      include: _options.includeVetAppointments,
      table: 'vet-appointments',
      title: 'Vet appointments',
      icon: PhosphorIconsRegular.calendarPlus,
      rowCount: controller.vetAppointments.length,
      buildCsv: () => CsvExporter.vetAppointmentsCsv(
        controller.vetAppointments,
        petNameById,
      ),
    );

    return entries;
  }

  Future<void> _previewJsonBackup(PawLogController controller) async {
    setState(() => _preparingBackup = true);
    try {
      final json = await controller.exportBackupJson();
      if (!mounted) return;
      final totalRows = controller.pets.length +
          controller.schedules.length +
          controller.logs.length +
          controller.weights.length +
          controller.vetRecords.length;
      await showCsvPreviewSheet(
        context,
        title: 'JSON backup',
        csv: json,
        filename: ExportFilename.backupFilename(controller.now),
        rowCount: totalRows,
        copyLabel: 'Copy JSON',
      );
    } catch (_) {
      if (mounted) {
        showModuleSnack(context, 'Could not generate the JSON backup.');
      }
    } finally {
      if (mounted) {
        setState(() => _preparingBackup = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final entries = _buildEntries(controller);
    final bundle = ExportBundle(
      generatedAt: controller.now,
      files: [for (final entry in entries) entry.file],
    );
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ModuleScaffold(
      title: 'Export data',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Tables',
                  value: bundle.files.length,
                  icon: PhosphorIconsRegular.fileText,
                  accentBg:
                      isDark ? PawColors.darkApricotSoft : PawColors.apricotSoft,
                  accentFg: isDark ? PawColors.apricot : PawColors.navy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Rows',
                  value: bundle.totalRows,
                  icon: PhosphorIconsRegular.list,
                  accentBg:
                      isDark ? PawColors.darkSageSoft : PawColors.sageSoft,
                  accentFg: isDark ? PawColors.darkSage : PawColors.sageDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Size',
                  value: null,
                  valueText: formatExportSize(bundle.totalBytes),
                  icon: PhosphorIconsRegular.export,
                  accentBg:
                      isDark ? PawColors.darkClaySoft : PawColors.coralSoft,
                  accentFg: isDark ? PawColors.darkCoralText : PawColors.coralDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (controller.pets.isEmpty) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: PawTheme.cardDecoration(
                context,
                color: isDark ? PawColors.darkApricotSoft : PawColors.apricotSoft,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PhosphorIcon(
                    PhosphorIconsRegular.info,
                    size: 20,
                    color: isDark ? PawColors.apricot : PawColors.navy,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'No pets added yet. Exported CSV files will contain column headers only until you log data.',
                      style: textTheme.bodySmall?.copyWith(
                        color: isDark ? PawColors.darkOnSurface : PawColors.navy,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          Container(
            padding: const EdgeInsets.all(14),
            decoration: PawTheme.cardDecoration(context),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PhosphorIcon(
                  PhosphorIconsRegular.copy,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Export files are copied to your clipboard so you can paste them into a file, email, or notes app to save and share.',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Include tables',
            icon: PhosphorIconsRegular.slidersHorizontal,
            index: 1,
            child: ExportOptionsForm(
              value: _options,
              onChanged: (next) => setState(() => _options = next),
            ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'CSV export files',
            icon: PhosphorIconsRegular.fileText,
            index: 2,
            child: entries.isEmpty
                ? Text(
                    'Select at least one table above to generate CSV files for preview.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < entries.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        ModuleEntryTile(
                          icon: entries[i].icon,
                          index: i,
                          title: entries[i].file.name,
                          subtitle:
                              '${entries[i].title} · ${formatExportSize(entries[i].file.sizeBytes)}',
                          pillLabel:
                              '${entries[i].file.rowCount} ${entries[i].file.rowCount == 1 ? 'row' : 'rows'}',
                          onTap: () => showCsvPreviewSheet(
                            context,
                            title: '${entries[i].title} CSV',
                            csv: entries[i].file.content,
                            filename: entries[i].file.name,
                            rowCount: entries[i].file.rowCount,
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'JSON backup',
            icon: PhosphorIconsRegular.downloadSimple,
            index: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Generate a full backup snapshot in JSON format for archiving or restoring inside Settings. Copied to clipboard for saving or sharing.',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _preparingBackup
                      ? null
                      : () => _previewJsonBackup(controller),
                  icon: const PhosphorIcon(
                    PhosphorIconsRegular.export,
                    size: 18,
                  ),
                  label: Text(
                    _preparingBackup
                        ? 'Preparing backup…'
                        : 'Preview JSON backup',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExportEntry {
  const _ExportEntry({
    required this.title,
    required this.icon,
    required this.file,
  });

  final String title;
  final PhosphorIconData icon;
  final ExportFile file;
}
