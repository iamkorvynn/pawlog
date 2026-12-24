import 'package:material_ui/material_ui.dart';

import '../domain/logic/date_utils.dart';
import '../domain/logic/quiet_hours.dart';
import '../domain/logic/document_vault.dart';
import '../domain/logic/reminder_digest.dart';
import '../domain/logic/vaccination_forecaster.dart';
import '../domain/models/vaccination.dart';
import '../domain/models/reminder_preferences.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'reminder_forms.dart';

/// Daily digest preview, quiet-hours status, upcoming reminder queue, and
/// reminder preferences summary.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final prefs = controller.reminderPreferences;
    final now = controller.now;
    final tasks = controller.activeTasks;
    final digest = ReminderDigest.buildDigest(tasks: tasks, date: now);
    final nextDigest = ReminderDigest.nextDigestTime(prefs: prefs, now: now);
    final isQuietNow = QuietHours.isQuietTime(prefs: prefs, time: now);
    final items = ReminderDigest.digestItems(
      tasks: tasks,
      prefs: prefs,
      date: now,
    );
    final notificationsOn = controller.preferences.notificationsEnabled;
    final vaccineForecasts = VaccinationForecaster.forecastAll(
      controller.vetRecords.where((r) => r.isVaccine).toList(),
      now: now,
    );
    final vaccineAlerts = prefs.vaccineAlertsEnabled
        ? vaccineForecasts.where((f) => f.isActionable).length
        : 0;
    final documentAlerts = prefs.documentAlertsEnabled
        ? DocumentVault.expiringSoon(controller.petDocuments, now).length +
            DocumentVault.expired(controller.petDocuments, now).length
        : 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final mutedColor = Theme.of(context).colorScheme.onSurfaceVariant;

    return ModuleScaffold(
      title: 'Reminders',
      actions: [
        IconButton(
          tooltip: 'Edit reminder preferences',
          onPressed: () => showReminderPreferencesSheet(context),
          icon: const PhosphorIcon(
            PhosphorIconsRegular.slidersHorizontal,
            size: 22,
          ),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Next digest',
                  value: null,
                  valueText: prefs.digestEnabled
                      ? moduleDateTimeLabel(nextDigest)
                      : 'Off',
                  icon: PhosphorIconsRegular.clock,
                  accentBg: isDark
                      ? PawColors.darkApricotSoft
                      : PawColors.apricotSoft,
                  accentFg: isDark ? PawColors.apricot : PawColors.navy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Quiet hours',
                  value: null,
                  valueText: !prefs.quietHoursEnabled
                      ? 'Off'
                      : (isQuietNow ? 'Quiet now' : 'Active'),
                  icon: PhosphorIconsRegular.moon,
                  accentBg: isDark
                      ? (isQuietNow
                          ? PawColors.darkClaySoft
                          : PawColors.darkSageSoft)
                      : (isQuietNow
                          ? PawColors.coralSoft
                          : PawColors.sageSoft),
                  accentFg: isDark
                      ? (isQuietNow ? PawColors.darkClay : PawColors.darkSage)
                      : (isQuietNow
                          ? PawColors.coralDeep
                          : PawColors.sageDeep),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (tasks.isEmpty)
            const ModuleEmpty(
              title: 'No scheduled tasks yet',
              message:
                  'Add care schedules for your pets to preview daily digests '
                  'and upcoming reminders here.',
            )
          else ...[
            ModuleSection(
              title: "Today's digest",
              icon: PhosphorIconsRegular.bell,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    digest.headline,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (digest.bodyLines.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    for (final line in digest.bodyLines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '• $line',
                          style: textTheme.bodyMedium?.copyWith(
                            color: mutedColor,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            ModuleSection(
              title: 'Upcoming reminders',
              icon: PhosphorIconsRegular.calendarCheck,
              index: 1,
              child: items.isEmpty
                  ? Text(
                      'No reminders queued with your current digest and alert '
                      'settings.',
                      style: textTheme.bodyMedium?.copyWith(color: mutedColor),
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < items.length; i++) ...[
                          if (i > 0) const SizedBox(height: 10),
                          ModuleEntryTile(
                            icon: _iconForKind(items[i].kind),
                            index: i,
                            title: items[i].title,
                            subtitle:
                                '${moduleDateTimeLabel(items[i].scheduledFor)}'
                                ' · ${items[i].body.replaceAll('\n', ' · ')}',
                            pillLabel: items[i].kind.label,
                            pillColor: _pillColorForKind(
                              items[i].kind,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Health & document alerts',
            icon: PhosphorIconsRegular.shieldCheck,
            index: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PreferenceRow(
                  label: 'Vaccines due or overdue',
                  value: prefs.vaccineAlertsEnabled
                      ? '$vaccineAlerts'
                      : 'Alerts off',
                ),
                const SizedBox(height: 8),
                _PreferenceRow(
                  label: 'Documents expiring or expired',
                  value: prefs.documentAlertsEnabled
                      ? '$documentAlerts'
                      : 'Alerts off',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Preferences',
            icon: PhosphorIconsRegular.gear,
            index: 2,
            trailing: TextButton.icon(
              onPressed: () => showReminderPreferencesSheet(context),
              icon: const PhosphorIcon(
                PhosphorIconsRegular.pencilSimple,
                size: 16,
              ),
              label: const Text('Edit'),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PreferenceRow(
                  label: 'Daily digest',
                  value: prefs.digestEnabled
                      ? PawDateUtils.formatTime(
                          DateTime(
                            2000,
                            1,
                            1,
                            prefs.digestHour,
                            prefs.digestMinute,
                          ),
                        )
                      : 'Off',
                ),
                const SizedBox(height: 8),
                _PreferenceRow(
                  label: 'Quiet hours',
                  value: prefs.quietHoursEnabled
                      ? '${_formatHour(prefs.quietStartHour)} – '
                          '${_formatHour(prefs.quietEndHour)}'
                      : 'Off',
                ),
                const SizedBox(height: 8),
                _PreferenceRow(
                  label: 'Overdue alerts',
                  value: prefs.overdueAlertsEnabled ? 'On' : 'Off',
                ),
                const SizedBox(height: 8),
                _PreferenceRow(
                  label: 'Vaccine alerts',
                  value: prefs.vaccineAlertsEnabled ? 'On' : 'Off',
                ),
                const SizedBox(height: 8),
                _PreferenceRow(
                  label: 'Document alerts',
                  value: prefs.documentAlertsEnabled ? 'On' : 'Off',
                ),
                const Divider(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PhosphorIcon(
                      notificationsOn
                          ? PhosphorIconsRegular.info
                          : PhosphorIconsRegular.warningCircle,
                      size: 18,
                      color: notificationsOn
                          ? (isDark
                              ? PawColors.darkSage
                              : PawColors.sageDeep)
                          : (isDark
                              ? PawColors.darkCoralText
                              : PawColors.coralDeep),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        notificationsOn
                            ? 'Notifications are enabled in Settings. Keep '
                                'the notifications preference on in Settings '
                                'for reminder delivery.'
                            : 'Notifications are currently off. The '
                                'notifications preference must be turned on in '
                                'Settings for reminder delivery.',
                        style: textTheme.bodySmall?.copyWith(color: mutedColor),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatHour(int hour) =>
      '${hour.toString().padLeft(2, '0')}:00';

  static PhosphorIconData _iconForKind(ReminderKind kind) {
    switch (kind) {
      case ReminderKind.digest:
        return PhosphorIconsRegular.bell;
      case ReminderKind.overdue:
        return PhosphorIconsRegular.warningCircle;
      case ReminderKind.dueToday:
        return PhosphorIconsRegular.calendarCheck;
      case ReminderKind.vaccine:
        return PhosphorIconsRegular.syringe;
      case ReminderKind.document:
        return PhosphorIconsRegular.fileText;
      case ReminderKind.medication:
        return PhosphorIconsRegular.pill;
    }
  }

  static Color _pillColorForKind(ReminderKind kind, {required bool isDark}) {
    switch (kind) {
      case ReminderKind.overdue:
        return isDark ? PawColors.darkClay : PawColors.clay;
      case ReminderKind.dueToday:
      case ReminderKind.medication:
        return isDark ? PawColors.darkCoralText : PawColors.coralDeep;
      case ReminderKind.digest:
        return isDark ? PawColors.darkSage : PawColors.sageDeep;
      case ReminderKind.vaccine:
      case ReminderKind.document:
        return isDark ? PawColors.apricot : PawColors.navy;
    }
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
