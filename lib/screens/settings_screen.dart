import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/logic/backup_serializer.dart';
import '../domain/models/app_preferences.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../theme/pawlog_theme.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/phosphor_shim.dart';
import 'about_licences_screen.dart';
import 'export_screen.dart';
import 'reminder_forms.dart';
import 'reminders_screen.dart';

/// Settings screen: theme mode, weight units, notification preference toggle,
/// JSON export/import with strict validation, clear-all confirmation, and
/// licences/version links.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String appVersion = '1.0.0';

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final prefs = controller.preferences;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        children: [
          Text('APPEARANCE', style: textTheme.labelSmall),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: PawTheme.cardDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Theme', style: textTheme.titleSmall),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<AppThemeChoice>(
                    segments: AppThemeChoice.values
                        .map(
                          (m) => ButtonSegment(
                            value: m,
                            label: Text(m.label),
                          ),
                        )
                        .toList(),
                    selected: {prefs.themeMode},
                    onSelectionChanged: (s) => controller.setThemeMode(s.first),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Text('UNITS & REMINDERS', style: textTheme.labelSmall),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: PawTheme.cardDecoration(context),
            child: Material(
              color: Colors.transparent,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Weight units', style: textTheme.titleSmall),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<WeightUnit>(
                      segments: const [
                        ButtonSegment(
                          value: WeightUnit.kg,
                          label: Text('Kilograms (kg)'),
                        ),
                        ButtonSegment(
                          value: WeightUnit.lb,
                          label: Text('Pounds (lb)'),
                        ),
                      ],
                      selected: {prefs.weightUnit},
                      onSelectionChanged: (s) =>
                          controller.setWeightUnit(s.first),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Reminder preference'),
                    subtitle: const Text(
                      'Saved locally. System notifications are not scheduled in v1.0.',
                    ),
                    value: prefs.notificationsEnabled,
                    onChanged: controller.setNotificationsEnabled,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          Text('CARE & REMINDERS', style: textTheme.labelSmall),
          const SizedBox(height: 8),
          Container(
            decoration: PawTheme.cardDecoration(context),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: Column(
                children: [
                  ListTile(
                    leading: const PhosphorIcon(
                      PhosphorIconsRegular.bell,
                      size: 22,
                    ),
                    title: const Text('Reminder digest & quiet hours'),
                    subtitle: Text(
                      prefs.digestEnabled
                          ? 'Digest at ${prefs.digestHour.toString().padLeft(2, '0')}:${prefs.digestMinute.toString().padLeft(2, '0')}'
                              '${prefs.quietHoursEnabled ? ' · quiet ${prefs.quietStartHour}:00–${prefs.quietEndHour}:00' : ''}'
                          : 'Digest off — tap to configure',
                    ),
                    trailing: const PhosphorIcon(
                      PhosphorIconsRegular.caretRight,
                      size: 18,
                    ),
                    onTap: () => Navigator.of(context).push(
                      PawPageRoute(builder: (_) => const RemindersScreen()),
                    ),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  ListTile(
                    leading: const PhosphorIcon(
                      PhosphorIconsRegular.moon,
                      size: 22,
                    ),
                    title: const Text('Edit reminder preferences'),
                    subtitle: const Text(
                      'Digest time, quiet hours, and alert types',
                    ),
                    trailing: const PhosphorIcon(
                      PhosphorIconsRegular.caretRight,
                      size: 18,
                    ),
                    onTap: () => showReminderPreferencesSheet(context),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Currency', style: textTheme.titleSmall),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        for (final code in const [
                          'INR',
                          'USD',
                          'EUR',
                          'GBP',
                        ])
                          ChoiceChip(
                            label: Text(code),
                            selected: prefs.currencyCode == code,
                            onSelected: (_) =>
                                controller.setCurrencyCode(code),
                          ),
                      ],
                    ),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  ListTile(
                    leading: const PhosphorIcon(
                      PhosphorIconsRegular.chartBar,
                      size: 22,
                    ),
                    title: const Text('Monthly pet budget'),
                    subtitle: Text(
                      prefs.monthlyBudget == null
                          ? 'Not set — used for vet and cost tracking'
                          : '${prefs.currencyCode} ${prefs.monthlyBudget!.toStringAsFixed(0)} per month',
                    ),
                    trailing: const PhosphorIcon(
                      PhosphorIconsRegular.caretRight,
                      size: 18,
                    ),
                    onTap: () => _showBudgetDialog(context, controller),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          Text('ACCESSIBILITY', style: textTheme.labelSmall),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: PawTheme.cardDecoration(context),
            child: Material(
              color: Colors.transparent,
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Reduce motion'),
                    subtitle: const Text(
                      'Minimise animations across the app',
                    ),
                    value: prefs.reduceMotion,
                    onChanged: controller.setReduceMotion,
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Large text'),
                    subtitle: const Text('Scale text to 125%'),
                    value: prefs.largeText,
                    onChanged: controller.setLargeText,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          Text('DATA & BACKUP', style: textTheme.labelSmall),
          const SizedBox(height: 8),
          Container(
            decoration: PawTheme.cardDecoration(context),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: Column(
                children: [
                  ListTile(
                    leading: const PhosphorIcon(
                      PhosphorIconsRegular.clipboardText,
                      size: 22,
                    ),
                    title: const Text('Export CSV tables'),
                    subtitle: const Text(
                      'Pets, care logs, meals, walks, costs, and more',
                    ),
                    trailing: const PhosphorIcon(
                      PhosphorIconsRegular.caretRight,
                      size: 18,
                    ),
                    onTap: () => Navigator.of(context).push(
                      PawPageRoute(builder: (_) => const ExportScreen()),
                    ),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  ListTile(
                    leading: const PhosphorIcon(
                      PhosphorIconsRegular.export,
                      size: 22,
                    ),
                    title: const Text('Export JSON backup'),
                    subtitle: const Text('Copy or review all PawLog data'),
                    trailing: const PhosphorIcon(
                      PhosphorIconsRegular.caretRight,
                      size: 18,
                    ),
                    onTap: () => _showExportSheet(context),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  ListTile(
                    leading: const PhosphorIcon(
                      PhosphorIconsRegular.downloadSimple,
                      size: 22,
                    ),
                    title: const Text('Import JSON backup'),
                    subtitle: const Text('Validated before replacing local data'),
                    trailing: const PhosphorIcon(
                      PhosphorIconsRegular.caretRight,
                      size: 18,
                    ),
                    onTap: () => _showImportSheet(context),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  ListTile(
                    leading: const PhosphorIcon(
                      PhosphorIconsRegular.trash,
                      size: 22,
                      color: PawColors.clay,
                    ),
                    title: const Text(
                      'Clear all data',
                      style: TextStyle(color: PawColors.clay),
                    ),
                    subtitle: const Text(
                      'Remove all pets, schedules, logs, weights, and records',
                    ),
                    onTap: () => _confirmClearAll(context),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          Text('ABOUT', style: textTheme.labelSmall),
          const SizedBox(height: 8),
          Container(
            decoration: PawTheme.cardDecoration(context),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                leading: const PhosphorIcon(
                  PhosphorIconsRegular.fileText,
                  size: 22,
                ),
                title: const Text('Open-source licences'),
                subtitle: const Text('Bricolage Grotesque, Public Sans, Phosphor'),
                trailing: const PhosphorIcon(
                  PhosphorIconsRegular.caretRight,
                  size: 18,
                ),
                onTap: () => Navigator.of(context).push(
                  PawPageRoute(builder: (_) => const AboutLicencesScreen()),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'PawLog v$appVersion · Offline-first',
              style: textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }


  Future<void> _showBudgetDialog(
    BuildContext context,
    PawLogController controller,
  ) async {
    final prefs = controller.preferences;
    final textController = TextEditingController(
      text: prefs.monthlyBudget?.toStringAsFixed(0) ?? '',
    );
    final result = await showDialog<double?>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Monthly pet budget'),
        content: TextField(
          controller: textController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Budget (${prefs.currencyCode})',
            hintText: 'Leave empty for no budget',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await controller.setMonthlyBudget(null);
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            },
            child: const Text('Clear'),
          ),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(textController.text.trim());
              Navigator.of(dialogContext).pop(value);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    textController.dispose();
    if (result != null && result > 0) {
      await controller.setMonthlyBudget(result);
    }
  }

  Future<void> _showExportSheet(BuildContext context) async {
    final controller = PawLogScope.of(context);
    final json = await controller.exportBackupJson();
    if (!context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Export JSON backup',
                  style: Theme.of(ctx).textTheme.headlineSmall,
                ),
                const SizedBox(height: 10),
                Container(
                  constraints: const BoxConstraints(maxHeight: 240),
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      json,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: json));
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Backup JSON copied to clipboard.'),
                        ),
                      );
                    },
                    icon: const PhosphorIcon(
                      PhosphorIconsRegular.copy,
                      size: 18,
                    ),
                    label: const Text('Copy JSON'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showImportSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => const _ImportJsonSheet(),
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final controller = PawLogScope.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'This permanently removes all pets, schedules, care logs, weights, and vet records from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: PawColors.clay,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await controller.clearAllData();
    messenger.showSnackBar(
      const SnackBar(content: Text('All local data cleared.')),
    );
  }
}

class _ImportJsonSheet extends StatefulWidget {
  const _ImportJsonSheet();

  @override
  State<_ImportJsonSheet> createState() => _ImportJsonSheetState();
}

class _ImportJsonSheetState extends State<_ImportJsonSheet> {
  final _textController = TextEditingController();
  String? _error;
  bool _importing = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    final controller = PawLogScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _error = null;
      _importing = true;
    });
    try {
      final backup = await controller.importBackupJson(_textController.text);
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Imported ${backup.pets.length} pet(s) and ${backup.schedules.length} schedule(s).',
          ),
        ),
      );
    } on BackupValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.summary;
        _importing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Import failed: $e';
        _importing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Import JSON backup',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              'Paste a PawLog backup JSON below. Data is strictly validated before replacing existing records.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _textController,
              maxLines: 6,
              decoration: const InputDecoration(
                hintText: '{"app": "pawlog", "schemaVersion": 1, ...}',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: PawColors.claySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    fontFamily: 'PublicSans',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: PawColors.clay,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _importing ? null : _import,
                child: const Text('Validate & import'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
