import 'package:material_ui/material_ui.dart';

import '../domain/logic/health_alerts.dart';
import '../domain/logic/health_diary_stats.dart';
import '../domain/models/health_diary.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../theme/pawlog_theme.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'health_forms.dart';

/// Health diary observations, summary stats, and symptom frequency for one pet.
///
/// Strictly for personal tracking and sharing notes with a vet; never offers
/// medical diagnoses or treatment advice.
class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key, required this.petId});

  final int petId;

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final pet = controller.petById(petId);
    if (pet == null) {
      return const ModuleScaffold(
        title: 'Health diary',
        body: ModuleEmpty(
          title: 'Pet not found',
          message: 'This pet may have been deleted.',
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final entries = [...controller.symptomEntriesForPet(petId)]
      ..sort((a, b) {
        final cmp = b.observedAt.compareTo(a.observedAt);
        if (cmp != 0) return cmp;
        return b.id.compareTo(a.id);
      });
    final now = controller.now;
    final summary = HealthDiaryStats.summarize(entries, now);
    final alert = HealthAlerts.alertMessage(entries, now);
    final frequency = HealthDiaryStats.symptomFrequency(entries);
    final topFrequency = frequency.entries.toList()
      ..sort((a, b) {
        final cmp = b.value.compareTo(a.value);
        if (cmp != 0) return cmp;
        return a.key.index.compareTo(b.key.index);
      });
    final displayedFrequency = topFrequency.take(5).toList();

    return ModuleScaffold(
      title: 'Health — ${pet.name}',
      fabLabel: 'Log symptom',
      onFab: () => showSymptomEntryForm(context, pet: pet),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          if (alert != null) ...[
            _HealthAlertBanner(message: alert),
            const SizedBox(height: 16),
          ],
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Last 30d',
                  value: summary.last30Days,
                  icon: PhosphorIconsRegular.heartbeat,
                  accentBg: isDark
                      ? PawColors.darkApricotSoft
                      : PawColors.apricotSoft,
                  accentFg: isDark ? PawColors.apricot : PawColors.navy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Free days',
                  value: summary.currentStreakDaysWithoutSymptoms,
                  icon: PhosphorIconsRegular.shieldCheck,
                  accentBg:
                      isDark ? PawColors.darkSageSoft : PawColors.sageSoft,
                  accentFg: isDark ? PawColors.darkSage : PawColors.sageDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Vet logs',
                  value: summary.vetContactedCount,
                  icon: PhosphorIconsRegular.stethoscope,
                  accentBg:
                      isDark ? PawColors.darkClaySoft : PawColors.claySoft,
                  accentFg: isDark ? PawColors.darkClay : PawColors.clay,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (entries.isEmpty)
            ModuleEmpty(
              title: 'No health observations yet',
              message:
                  'Log symptoms to keep a clear timeline for ${pet.name} '
                  'and share observations with your vet.',
              actionLabel: 'Log symptom',
              onAction: () => showSymptomEntryForm(context, pet: pet),
            )
          else ...[
            if (displayedFrequency.isNotEmpty) ...[
              ModuleSection(
                title: 'Symptom frequency',
                icon: PhosphorIconsRegular.chartBar,
                index: 0,
                child: Column(
                  children: [
                    for (var i = 0; i < displayedFrequency.length; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      ModuleProgress(
                        label: displayedFrequency[i].key.label,
                        ratio: displayedFrequency[i].value /
                            displayedFrequency.first.value,
                        valueText: displayedFrequency[i].value == 1
                            ? '1 entry'
                            : '${displayedFrequency[i].value} entries',
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            ModuleSection(
              title: 'Diary',
              icon: PhosphorIconsRegular.clipboardText,
              index: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < entries.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    ModuleEntryTile(
                      icon: entries[i].vetContacted
                          ? PhosphorIconsRegular.stethoscope
                          : entries[i].severity.level >= Severity.severe.level
                              ? PhosphorIconsRegular.warningCircle
                              : PhosphorIconsRegular.heartbeat,
                      index: i,
                      title: entries[i].symptom.label,
                      subtitle: _entrySubtitle(entries[i], pet.species.label),
                      pillLabel: entries[i].severity.label,
                      pillColor: _severityColor(entries[i].severity, isDark),
                      onTap: () => showSymptomEntryForm(
                        context,
                        pet: pet,
                        existing: entries[i],
                      ),
                      onDelete: () => _deleteEntry(context, entries[i]),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    'For tracking only, not medical advice. Contact your vet '
                    'with any concerns about ${pet.name}.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _entrySubtitle(SymptomEntryRecord entry, String speciesLabel) {
    final parts = <String>[
      moduleDateTimeLabel(entry.observedAt),
      'Appetite: ${entry.appetite.label}',
      'Energy: ${entry.energy.label}',
    ];
    if (entry.temperatureC != null) {
      final status =
          HealthAlerts.temperatureStatus(entry.temperatureC!, speciesLabel);
      final tempText = '${entry.temperatureC!.toStringAsFixed(1)} °C';
      parts.add(
        status == TemperatureStatus.unknown
            ? tempText
            : '$tempText (${status.label})',
      );
    }
    if (entry.vetContacted) parts.add('Vet contacted');
    final notes = entry.notes?.trim();
    if (notes != null && notes.isNotEmpty) parts.add(notes);
    return parts.join(' · ');
  }

  Color _severityColor(Severity severity, bool isDark) {
    return switch (severity) {
      Severity.mild => isDark ? PawColors.darkSage : PawColors.sageDeep,
      Severity.moderate => isDark ? PawColors.apricot : PawColors.navy,
      Severity.severe =>
        isDark ? PawColors.darkCoralText : PawColors.coralDeep,
      Severity.critical => isDark ? PawColors.darkClay : PawColors.clay,
    };
  }

  Future<void> _deleteEntry(
    BuildContext context,
    SymptomEntryRecord entry,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete symptom entry?',
      message:
          'This ${entry.symptom.label.toLowerCase()} entry from '
          '${moduleDateLabel(entry.observedAt)} will be removed.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteSymptomEntry(entry.id);
    if (context.mounted) showModuleSnack(context, 'Symptom entry deleted.');
  }
}

class _HealthAlertBanner extends StatelessWidget {
  const _HealthAlertBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? PawColors.darkClay : PawColors.clay;
    final bg = isDark ? PawColors.darkClaySoft : PawColors.claySoft;

    return FadeSlideEntrance(
      child: Semantics(
        liveRegion: true,
        label: 'Vet reminder: $message',
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: PawTheme.cardDecoration(
            context,
            color: bg,
            borderColor: fg.withValues(alpha: isDark ? 0.45 : 0.35),
            elevated: false,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PhosphorIcon(
                PhosphorIconsRegular.warningCircle,
                size: 22,
                color: fg,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Contact your vet',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
