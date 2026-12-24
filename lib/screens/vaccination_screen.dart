import 'package:material_ui/material_ui.dart';

import '../domain/logic/vaccination_escalation.dart';
import '../domain/logic/vaccination_forecaster.dart';
import '../domain/models/pet_records.dart';
import '../domain/models/vaccination.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'vaccination_forms.dart';

/// Vaccination coverage, overdue escalation alerts, booster projections, and
/// record list for one pet.
class VaccinationScreen extends StatelessWidget {
  const VaccinationScreen({super.key, required this.petId});

  final int petId;

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final pet = controller.petById(petId);
    if (pet == null) {
      return const ModuleScaffold(
        title: 'Vaccinations',
        body: ModuleEmpty(
          title: 'Pet not found',
          message: 'This pet may have been deleted.',
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final vaccines = controller
        .vetRecordsForPet(petId)
        .where((record) => record.isVaccine)
        .toList();
    final now = controller.now;
    final forecasts = VaccinationForecaster.forecastAll(vaccines, now: now);
    final VaccinationCoverage coverage =
        VaccinationForecaster.coverageSummary(forecasts);
    final mostUrgent = VaccinationEscalation.mostUrgent(forecasts);
    final items = _pairRecords(vaccines, forecasts);

    return ModuleScaffold(
      title: 'Vaccinations — ${pet.name}',
      fabLabel: 'Add vaccine',
      onFab: () => showVaccineRecordForm(context, pet: pet),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Up to date',
                  value: coverage.upToDate,
                  icon: PhosphorIconsRegular.shieldCheck,
                  accentBg:
                      isDark ? PawColors.darkSageSoft : PawColors.sageSoft,
                  accentFg: isDark ? PawColors.darkSage : PawColors.sageDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Due soon',
                  value: coverage.dueSoon,
                  icon: PhosphorIconsRegular.calendarBlank,
                  accentBg: isDark
                      ? PawColors.darkApricotSoft
                      : PawColors.coralSoft,
                  accentFg:
                      isDark ? PawColors.darkCoralText : PawColors.coralDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Overdue',
                  value: coverage.overdue,
                  icon: PhosphorIconsRegular.warningCircle,
                  accentBg:
                      isDark ? PawColors.darkClaySoft : PawColors.claySoft,
                  accentFg: isDark ? PawColors.darkClay : PawColors.clay,
                ),
              ),
            ],
          ),
          if (mostUrgent != null &&
              (mostUrgent.status == VaccineStatus.overdue ||
                  mostUrgent.status == VaccineStatus.criticalOverdue)) ...[
            const SizedBox(height: 16),
            _EscalationBanner(
              message: VaccinationEscalation.escalationMessage(mostUrgent),
            ),
          ],
          const SizedBox(height: 16),
          if (items.isEmpty)
            ModuleEmpty(
              title: 'No vaccines recorded yet',
              message:
                  'Add ${pet.name}\'s vaccination history to forecast upcoming '
                  'boosters and spot overdue doses early.',
              actionLabel: 'Add vaccine',
              onAction: () => showVaccineRecordForm(context, pet: pet),
            )
          else
            ModuleSection(
              title: 'Vaccine forecasts',
              icon: PhosphorIconsRegular.syringe,
              child: Column(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _ForecastRow(
                      record: items[i].record,
                      forecast: items[i].forecast,
                      index: i,
                      onDelete: () => _deleteRecord(context, items[i].record),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<({VetRecord record, VaccinationForecast forecast})> _pairRecords(
    List<VetRecord> vaccines,
    List<VaccinationForecast> forecasts,
  ) {
    final remaining = List<VetRecord>.from(vaccines);
    final paired = <({VetRecord record, VaccinationForecast forecast})>[];
    for (final forecast in forecasts) {
      final matchIndex = remaining.indexWhere(
        (record) =>
            record.petId == forecast.petId &&
            record.title == forecast.title &&
            record.date == forecast.lastGivenAt &&
            record.nextDueDate == forecast.nextDueAt,
      );
      if (matchIndex != -1) {
        final record = remaining.removeAt(matchIndex);
        paired.add((record: record, forecast: forecast));
      }
    }
    return paired;
  }

  Future<void> _deleteRecord(
    BuildContext context,
    VetRecord record,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete vaccine record?',
      message: '“${record.title}” will be removed from this pet\'s records. '
          'This cannot be undone.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteVetRecord(record.id);
    if (context.mounted) {
      showModuleSnack(context, 'Vaccine record deleted.');
    }
  }
}

class _EscalationBanner extends StatelessWidget {
  const _EscalationBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? PawColors.darkClaySoft : PawColors.claySoft;
    final fg = isDark ? PawColors.darkClay : PawColors.clay;

    return Semantics(
      liveRegion: true,
      label: 'Overdue vaccine alert: $message',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: fg.withValues(alpha: 0.3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PhosphorIcon(
              PhosphorIconsRegular.warningCircle,
              size: 22,
              color: fg,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ForecastRow extends StatelessWidget {
  const _ForecastRow({
    required this.record,
    required this.forecast,
    required this.index,
    required this.onDelete,
  });

  final VetRecord record;
  final VaccinationForecast forecast;
  final int index;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pillColor = switch (forecast.status) {
      VaccineStatus.overdue ||
      VaccineStatus.criticalOverdue =>
        isDark ? PawColors.darkClay : PawColors.clay,
      VaccineStatus.dueSoon ||
      VaccineStatus.dueToday =>
        isDark ? PawColors.darkCoralText : PawColors.coralDeep,
      VaccineStatus.upToDate => isDark ? PawColors.darkSage : PawColors.sageDeep,
      VaccineStatus.unknown =>
        isDark ? PawColors.darkOnSurfaceMuted : PawColors.navy,
    };

    final subtitleParts = <String>[
      _daysLabel(forecast),
      'Given ${moduleDateLabel(record.date)}',
      if (forecast.nextDueAt != null)
        'Due ${moduleDateLabel(forecast.nextDueAt!)}',
      if (record.clinic != null && record.clinic!.isNotEmpty) record.clinic!,
      if (record.batchNumber != null && record.batchNumber!.isNotEmpty)
        'Batch ${record.batchNumber!}',
      if (record.manufacturer != null && record.manufacturer!.isNotEmpty)
        record.manufacturer!,
    ];

    final boosters = VaccinationForecaster.boosterSeries(
      title: record.title,
      firstGivenAt: forecast.lastGivenAt ?? record.date,
    );
    final boosterText = boosters.map(moduleDateLabel).join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ModuleEntryTile(
          icon: PhosphorIconsRegular.syringe,
          index: index,
          title: forecast.title,
          subtitle: subtitleParts.join(' · '),
          pillLabel: forecast.status.label,
          pillColor: pillColor,
          onDelete: onDelete,
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PhosphorIcon(
                PhosphorIconsRegular.calendarPlus,
                size: 14,
                color: isDark
                    ? PawColors.darkOnSurfaceMuted
                    : PawColors.inkMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Booster series: $boosterText',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? PawColors.darkOnSurfaceMuted
                            : PawColors.inkMuted,
                      ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _daysLabel(VaccinationForecast forecast) {
    final days = forecast.daysUntilDue;
    if (days == null) return 'No due date';
    if (days < 0) {
      final overdue = -days;
      return overdue == 1 ? '1 day overdue' : '$overdue days overdue';
    }
    if (days == 0) return 'Due today';
    return days == 1 ? 'Due in 1 day' : 'Due in $days days';
  }
}
