import 'package:material_ui/material_ui.dart';

import '../domain/logic/cost_tracker.dart';
import '../domain/logic/date_utils.dart';
import '../domain/logic/deep_stats.dart';
import '../domain/logic/dosage_calculator.dart';
import '../domain/logic/vaccination_forecaster.dart';
import '../domain/models/care_type.dart';
import '../domain/models/medication.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'deep_stats_forms.dart';

/// Deep analytics screen covering care adherence, activity, costs, medication
/// adherence, vaccination coverage, and weekday completion trends.
class DeepStatsScreen extends StatefulWidget {
  const DeepStatsScreen({super.key});

  @override
  State<DeepStatsScreen> createState() => _DeepStatsScreenState();
}

class _DeepStatsScreenState extends State<DeepStatsScreen> {
  static const List<String> _weekdayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  int _windowDays = 30;
  int? _selectedPetId;

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final activePets = controller.activePets;
    final now = controller.now;
    final today = PawDateUtils.dateOnly(now);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final mutedColor = Theme.of(context).colorScheme.onSurfaceVariant;

    final petId = _selectedPetId != null &&
            activePets.any((pet) => pet.id == _selectedPetId)
        ? _selectedPetId
        : null;

    bool inWindow(DateTime timestamp) {
      final ageDays = PawDateUtils.daysBetween(timestamp, today);
      return ageDays >= 0 && ageDays < _windowDays;
    }

    final filteredLogs = petId == null
        ? controller.logs
        : controller.logs.where((log) => log.petId == petId).toList();
    final windowedLogs =
        filteredLogs.where((log) => inWindow(log.performedAt)).toList();

    final filteredWalks = petId == null
        ? controller.walkLogs
        : controller.walkLogs.where((walk) => walk.petId == petId).toList();

    final filteredCosts = petId == null
        ? controller.costEntries
        : controller.costEntries
            .where((entry) => entry.petId == petId)
            .toList();
    final windowedCosts =
        filteredCosts.where((entry) => inWindow(entry.spentAt)).toList();

    final filteredAppointments = petId == null
        ? controller.vetAppointments
        : controller.vetAppointments
            .where((appt) => appt.petId == petId)
            .toList();
    final windowedAppointments = filteredAppointments
        .where((appt) => inWindow(appt.scheduledAt))
        .toList();

    final filteredDoses = petId == null
        ? controller.medicationDoses
        : controller.medicationDoses
            .where((dose) => dose.petId == petId)
            .toList();
    final windowedDoses =
        filteredDoses.where((dose) => inWindow(dose.givenAt)).toList();

    final vaccineRecords = controller.vetRecords
        .where(
          (record) =>
              record.isVaccine && (petId == null || record.petId == petId),
        )
        .toList();

    final adherence = DeepStats.careAdherence(
      filteredLogs,
      now: now,
      windowDays: _windowDays,
    );
    final adherenceMap = DeepStats.adherenceByType(
      filteredLogs,
      now,
      windowDays: _windowDays,
    );
    final adherenceEntries = adherenceMap.entries.toList()
      ..sort((a, b) => a.key.index.compareTo(b.key.index));

    final activity = DeepStats.activitySummary(
      filteredWalks,
      now,
      windowDays: _windowDays,
    );

    final costSummary = CostTracker.summarizeCosts(windowedCosts);
    final vetCostSummary = CostTracker.summarizeVetCosts(windowedAppointments);
    final currency = controller.preferences.currencyCode;
    final topCategories = costSummary.byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final displayedCategories = topCategories.take(5).toList();

    final medAdherence = DosageCalculator.adherenceRate(windowedDoses);
    final dosesGiven =
        windowedDoses.where((dose) => dose.status == DoseStatus.given).length;
    final dosesMissed =
        windowedDoses.where((dose) => dose.status == DoseStatus.missed).length;
    final dosesSkipped =
        windowedDoses.where((dose) => dose.status == DoseStatus.skipped).length;

    final vaccineForecasts = VaccinationForecaster.forecastAll(
      vaccineRecords,
      now: now,
    );
    final coverage = VaccinationForecaster.coverageSummary(vaccineForecasts);

    final weekdayCounts = DeepStats.completionByWeekday(windowedLogs);
    final maxWeekdayCount =
        weekdayCounts.values.fold<int>(0, (max, count) => count > max ? count : max);

    return ModuleScaffold(
      title: 'Deep stats',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          ModuleSection(
            title: 'Filters',
            icon: PhosphorIconsRegular.slidersHorizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatsRangeSelector(
                  value: _windowDays,
                  onChanged: (days) => setState(() => _windowDays = days),
                ),
                const SizedBox(height: 12),
                PetStatsFilter(
                  pets: activePets,
                  value: petId,
                  onChanged: (next) => setState(() => _selectedPetId = next),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Adherence',
                  value: null,
                  valueText: adherence.scheduled == 0
                      ? '—'
                      : '${(adherence.adherenceRatio * 100).round()}%',
                  icon: PhosphorIconsRegular.checkCircle,
                  accentBg:
                      isDark ? PawColors.darkSageSoft : PawColors.sageSoft,
                  accentFg: isDark ? PawColors.darkSage : PawColors.sageDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Completed',
                  value: adherence.completed,
                  icon: PhosphorIconsRegular.calendarCheck,
                  accentBg: isDark
                      ? PawColors.darkApricotSoft
                      : PawColors.apricotSoft,
                  accentFg: isDark ? PawColors.apricot : PawColors.navy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Skipped',
                  value: adherence.skipped,
                  icon: PhosphorIconsRegular.skipForward,
                  accentBg:
                      isDark ? PawColors.darkClaySoft : PawColors.coralSoft,
                  accentFg:
                      isDark ? PawColors.darkCoralText : PawColors.coralDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (filteredLogs.isEmpty) ...[
            ModuleEmpty(
              title: petId == null
                  ? 'No care logs yet'
                  : 'No care logs for this pet',
              message:
                  'Complete or skip care tasks to unlock adherence ratios, '
                  'streaks, and weekday completion trends.',
            ),
            const SizedBox(height: 16),
          ],
          ModuleSection(
            title: 'Adherence by care type',
            icon: PhosphorIconsRegular.chartBar,
            index: 1,
            child: adherenceEntries.isEmpty
                ? Text(
                    'No care logs in the last $_windowDays days.',
                    style: textTheme.bodyMedium?.copyWith(color: mutedColor),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < adherenceEntries.length; i++) ...[
                        if (i > 0) const SizedBox(height: 12),
                        _CareTypeProgressRow(
                          type: adherenceEntries[i].key,
                          ratio: adherenceEntries[i].value,
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Activity',
            icon: PhosphorIconsRegular.personSimpleWalk,
            index: 2,
            child: activity.walkCount == 0
                ? Text(
                    'No walks logged in the last $_windowDays days.',
                    style: textTheme.bodyMedium?.copyWith(color: mutedColor),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: StatTile(
                              label: 'Distance',
                              value: null,
                              valueText:
                                  '${activity.totalWalkKm.toStringAsFixed(1)} km',
                              icon: PhosphorIconsRegular.personSimpleWalk,
                              accentBg: isDark
                                  ? PawColors.darkSageSoft
                                  : PawColors.sageSoft,
                              accentFg: isDark
                                  ? PawColors.darkSage
                                  : PawColors.sageDeep,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatTile(
                              label: 'Minutes',
                              value: activity.totalWalkMinutes,
                              icon: PhosphorIconsRegular.clock,
                              accentBg: isDark
                                  ? PawColors.darkApricotSoft
                                  : PawColors.apricotSoft,
                              accentFg:
                                  isDark ? PawColors.apricot : PawColors.navy,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${activity.walkCount} '
                        '${activity.walkCount == 1 ? 'walk' : 'walks'} · '
                        '${activity.averageKmPerWeek.toStringAsFixed(1)} km/wk avg',
                        style:
                            textTheme.bodySmall?.copyWith(color: mutedColor),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Costs',
            icon: PhosphorIconsRegular.clipboardText,
            index: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (costSummary.count == 0)
                  Text(
                    'No expenses logged in the last $_windowDays days.',
                    style: textTheme.bodyMedium?.copyWith(color: mutedColor),
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text('Total spent', style: textTheme.bodyMedium),
                      ),
                      Text(
                        CostTracker.formatMoney(costSummary.total, currency),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${costSummary.count} '
                    '${costSummary.count == 1 ? 'entry' : 'entries'} · '
                    '${CostTracker.formatMoney(costSummary.average, currency)} avg',
                    style: textTheme.bodySmall?.copyWith(color: mutedColor),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < displayedCategories.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    ModuleProgress(
                      label: displayedCategories[i].key,
                      ratio: costSummary.total > 0
                          ? displayedCategories[i].value / costSummary.total
                          : 0.0,
                      valueText: CostTracker.formatMoney(
                        displayedCategories[i].value,
                        currency,
                      ),
                    ),
                  ],
                ],
                const Divider(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PhosphorIcon(
                      PhosphorIconsRegular.info,
                      size: 18,
                      color: mutedColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        vetCostSummary.count > 0
                            ? 'Vet appointment costs tracked separately: '
                                '${CostTracker.formatMoney(vetCostSummary.total, currency)} '
                                'across ${vetCostSummary.count} completed '
                                '${vetCostSummary.count == 1 ? 'visit' : 'visits'}.'
                            : 'Completed vet appointment costs are tracked '
                                'separately from general expenses.',
                        style: textTheme.bodySmall?.copyWith(color: mutedColor),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Medication adherence',
            icon: PhosphorIconsRegular.pill,
            index: 4,
            child: windowedDoses.isEmpty
                ? Text(
                    'No medication doses logged in the last $_windowDays days.',
                    style: textTheme.bodyMedium?.copyWith(color: mutedColor),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ModuleProgress(
                        label: 'Doses given',
                        ratio: medAdherence,
                        valueText: '${(medAdherence * 100).round()}%',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$dosesGiven given · $dosesMissed missed · '
                        '$dosesSkipped skipped',
                        style:
                            textTheme.bodySmall?.copyWith(color: mutedColor),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Vaccine coverage',
            icon: PhosphorIconsRegular.syringe,
            index: 5,
            child: coverage.total == 0
                ? Text(
                    'No vaccine records yet.',
                    style: textTheme.bodyMedium?.copyWith(color: mutedColor),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ModuleProgress(
                        label: 'Up to date',
                        ratio: coverage.coverageRatio,
                        valueText:
                            '${coverage.upToDate}/${coverage.total} '
                            '(${(coverage.coverageRatio * 100).round()}%)',
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          StatusPill(
                            label: '${coverage.upToDate} up to date',
                            color: isDark
                                ? PawColors.darkSage
                                : PawColors.sageDeep,
                          ),
                          StatusPill(
                            label: '${coverage.dueSoon} due soon',
                            color: isDark
                                ? PawColors.darkCoralText
                                : PawColors.coralDeep,
                          ),
                          StatusPill(
                            label: '${coverage.overdue} overdue',
                            color: isDark
                                ? PawColors.darkClay
                                : PawColors.clay,
                          ),
                          if (coverage.unknown > 0)
                            StatusPill(
                              label: '${coverage.unknown} unknown',
                              color: mutedColor,
                            ),
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Weekday completions',
            icon: PhosphorIconsRegular.calendarBlank,
            index: 6,
            child: maxWeekdayCount == 0
                ? Text(
                    'No completed care logs in the last $_windowDays days.',
                    style: textTheme.bodyMedium?.copyWith(color: mutedColor),
                  )
                : Column(
                    children: [
                      for (var day = DateTime.monday;
                          day <= DateTime.sunday;
                          day++) ...[
                        if (day > DateTime.monday) const SizedBox(height: 10),
                        ModuleProgress(
                          label: _weekdayLabels[day - 1],
                          ratio: (weekdayCounts[day] ?? 0) / maxWeekdayCount,
                          valueText: '${weekdayCounts[day] ?? 0}',
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _CareTypeProgressRow extends StatelessWidget {
  const _CareTypeProgressRow({
    required this.type,
    required this.ratio,
  });

  final CareType type;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return ModuleProgress(
      label: type.label,
      ratio: ratio,
      valueText: '${(ratio * 100).round()}%',
    );
  }
}
