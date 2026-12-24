import 'package:material_ui/material_ui.dart';

import '../domain/logic/cost_tracker.dart';
import '../domain/logic/vet_planner.dart';
import '../domain/models/vet_visit.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'vet_forms.dart';

/// Veterinary appointments, preparation checklists, and cost tracking for one
/// pet.
class VetScreen extends StatelessWidget {
  const VetScreen({super.key, required this.petId});

  final int petId;

  static const _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final pet = controller.petById(petId);
    if (pet == null) {
      return const ModuleScaffold(
        title: 'Vet & costs',
        body: ModuleEmpty(
          title: 'Pet not found',
          message: 'This pet may have been deleted.',
        ),
      );
    }

    final appointments = controller.vetAppointmentsForPet(petId);
    final costEntries = controller.costEntriesForPet(petId);
    final now = controller.now;
    final currencyCode = controller.preferences.currencyCode;
    final monthlyBudget = controller.preferences.monthlyBudget;

    final upcoming = VetPlanner.upcomingAppointments(appointments, now);
    final upcomingIds = {for (final appt in upcoming) appt.id};
    final past = [
      for (final appt in appointments)
        if (!upcomingIds.contains(appt.id)) appt,
    ]..sort((a, b) {
        final cmp = b.scheduledAt.compareTo(a.scheduledAt);
        if (cmp != 0) return cmp;
        return b.id.compareTo(a.id);
      });

    final spentThisMonth = _spentInMonth(appointments, costEntries, now);
    final totalSpent = CostTracker.summarizeVetCosts(appointments).total +
        CostTracker.summarizeCosts(costEntries).total;
    final budgetStanding = monthlyBudget == null
        ? null
        : CostTracker.budgetStatus(
            spentThisMonth: spentThisMonth,
            monthlyBudget: monthlyBudget,
          );
    final monthlyTotals = CostTracker.monthlyTotals(costEntries, now.year);
    final maxMonthlyTotal = monthlyTotals.values.fold<double>(
      0.0,
      (best, value) => value > best ? value : best,
    );

    return ModuleScaffold(
      title: 'Vet & costs — ${pet.name}',
      fabLabel: 'Add visit',
      onFab: () => showVetAppointmentForm(context, pet: pet),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Upcoming',
                  value: upcoming.length,
                  icon: PhosphorIconsRegular.stethoscope,
                  accentBg: PawColors.coralSoft,
                  accentFg: PawColors.coralDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'This month',
                  value: null,
                  valueText: CostTracker.formatMoney(
                    spentThisMonth,
                    currencyCode,
                  ),
                  icon: PhosphorIconsRegular.hospital,
                  accentBg: PawColors.sageSoft,
                  accentFg: PawColors.sageDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: budgetStanding != null
                    ? StatTile(
                        label: 'Budget',
                        value: null,
                        valueText: budgetStanding.label,
                        icon: PhosphorIconsRegular.chartBar,
                        accentBg: PawColors.apricotSoft,
                        accentFg: _budgetColor(budgetStanding),
                        valueColor: _budgetColor(budgetStanding),
                      )
                    : StatTile(
                        label: 'Total spent',
                        value: null,
                        valueText: CostTracker.formatMoney(
                          totalSpent,
                          currencyCode,
                        ),
                        icon: PhosphorIconsRegular.chartBar,
                        accentBg: PawColors.apricotSoft,
                        accentFg: PawColors.navy,
                      ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (upcoming.isEmpty)
            ModuleEmpty(
              title: 'No upcoming vet visits',
              message:
                  'Schedule ${pet.name}\'s next checkup, vaccination, or '
                  'dental visit to keep prep checklists handy.',
              actionLabel: 'Add visit',
              onAction: () => showVetAppointmentForm(context, pet: pet),
            )
          else
            ModuleSection(
              title: 'Upcoming appointments',
              icon: PhosphorIconsRegular.stethoscope,
              child: Column(
                children: [
                  for (var i = 0; i < upcoming.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _UpcomingAppointmentTile(
                      appointment: upcoming[i],
                      index: i,
                      now: now,
                      currencyCode: currencyCode,
                      onComplete: () => _completeAppointment(
                        context,
                        upcoming[i],
                      ),
                      onPrep: () => _showPrepChecklist(context, upcoming[i]),
                      onEdit: () => showVetAppointmentForm(
                        context,
                        pet: pet,
                        existing: upcoming[i],
                      ),
                      onDelete: () => _deleteAppointment(context, upcoming[i]),
                    ),
                  ],
                ],
              ),
            ),
          if (past.isNotEmpty) ...[
            const SizedBox(height: 16),
            ModuleSection(
              title: 'Past appointments',
              icon: PhosphorIconsRegular.clockCounterClockwise,
              index: 1,
              child: Column(
                children: [
                  for (var i = 0; i < past.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _buildPastTile(
                      context,
                      appointment: past[i],
                      index: i,
                      now: now,
                      currencyCode: currencyCode,
                      onEdit: () => showVetAppointmentForm(
                        context,
                        pet: pet,
                        existing: past[i],
                      ),
                      onDelete: () => _deleteAppointment(context, past[i]),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Cost entries',
            icon: PhosphorIconsRegular.chartBar,
            index: 2,
            trailing: TextButton.icon(
              onPressed: () => showCostEntryForm(context, pet: pet),
              icon: const PhosphorIcon(PhosphorIconsBold.plus, size: 16),
              label: const Text('Add cost'),
            ),
            child: costEntries.isEmpty
                ? ModuleEmpty(
                    title: 'No cost entries yet',
                    message:
                        'Track food, medication, and other expenses for '
                        '${pet.name}.',
                    actionLabel: 'Add cost',
                    onAction: () => showCostEntryForm(context, pet: pet),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < costEntries.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        ModuleEntryTile(
                          icon: PhosphorIconsRegular.chartBar,
                          index: i,
                          title: costEntries[i].category,
                          subtitle:
                              '${moduleDateLabel(costEntries[i].spentAt)}'
                              '${costEntries[i].notes != null ? ' · ${costEntries[i].notes}' : ''}',
                          pillLabel: CostTracker.formatMoney(
                            costEntries[i].amount,
                            currencyCode,
                          ),
                          pillColor: PawColors.navy,
                          onDelete: () => _deleteCostEntry(
                            context,
                            costEntries[i],
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Monthly totals (${now.year})',
            icon: PhosphorIconsRegular.chartLineUp,
            index: 3,
            child: maxMonthlyTotal <= 0
                ? Text(
                    'No cost entries recorded in ${now.year} yet.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  )
                : Column(
                    children: [
                      for (var month = 1; month <= 12; month++) ...[
                        if (month > 1) const SizedBox(height: 8),
                        ModuleProgress(
                          label: _monthNames[month - 1],
                          ratio: (monthlyTotals[month] ?? 0.0) /
                              maxMonthlyTotal,
                          valueText: CostTracker.formatMoney(
                            monthlyTotals[month] ?? 0.0,
                            currencyCode,
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  double _spentInMonth(
    List<VetAppointmentRecord> appointments,
    List<CostEntryRecord> costEntries,
    DateTime now,
  ) {
    var total = 0.0;
    for (final appointment in appointments) {
      if (appointment.status != AppointmentStatus.completed) continue;
      if (appointment.scheduledAt.year != now.year ||
          appointment.scheduledAt.month != now.month) {
        continue;
      }
      final cost = appointment.effectiveCost;
      if (cost != null && cost.isFinite) {
        total += cost;
      }
    }
    for (final entry in costEntries) {
      if (entry.spentAt.year != now.year || entry.spentAt.month != now.month) {
        continue;
      }
      if (entry.amount.isFinite) {
        total += entry.amount;
      }
    }
    return total;
  }

  Color _budgetColor(BudgetStatus status) {
    return switch (status) {
      BudgetStatus.under => PawColors.sageDeep,
      BudgetStatus.nearLimit => PawColors.coralDeep,
      BudgetStatus.over => PawColors.clay,
    };
  }

  Widget _buildPastTile(
    BuildContext context, {
    required VetAppointmentRecord appointment,
    required int index,
    required DateTime now,
    required String currencyCode,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    final isOverdue = appointment.status == AppointmentStatus.scheduled &&
        VetPlanner.daysUntil(appointment, now) < 0;
    final pillLabel = isOverdue ? 'Overdue' : appointment.status.label;
    final pillColor = isOverdue
        ? PawColors.clay
        : switch (appointment.status) {
            AppointmentStatus.completed => PawColors.sageDeep,
            AppointmentStatus.cancelled => PawColors.navy,
            AppointmentStatus.missed => PawColors.coralDeep,
            AppointmentStatus.scheduled => PawColors.navy,
          };

    return ModuleEntryTile(
      icon: PhosphorIconsRegular.stethoscope,
      index: index,
      title: appointment.title,
      subtitle: _appointmentSubtitle(appointment, currencyCode),
      pillLabel: pillLabel,
      pillColor: pillColor,
      onTap: onEdit,
      onDelete: onDelete,
    );
  }

  Future<void> _completeAppointment(
    BuildContext context,
    VetAppointmentRecord appointment,
  ) async {
    final controller = PawLogScope.of(context);
    final updated = VetAppointmentRecord(
      id: appointment.id,
      petId: appointment.petId,
      title: appointment.title,
      visitType: appointment.visitType,
      scheduledAt: appointment.scheduledAt,
      clinic: appointment.clinic,
      vetName: appointment.vetName,
      estimatedCost: appointment.estimatedCost,
      actualCost: appointment.actualCost,
      status: AppointmentStatus.completed,
      notes: appointment.notes,
      createdAt: appointment.createdAt,
      updatedAt: controller.now,
    );
    await controller.updateVetAppointment(updated);
    if (context.mounted) {
      showModuleSnack(context, 'Appointment marked completed.');
    }
  }

  Future<void> _showPrepChecklist(
    BuildContext context,
    VetAppointmentRecord appointment,
  ) {
    final items = VetPlanner.preparationChecklist(appointment.visitType);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${appointment.visitType.label} prep checklist'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: PhosphorIcon(
                      PhosphorIconsRegular.checkCircle,
                      size: 18,
                      color: PawColors.sageDeep,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(items[i])),
                ],
              ),
            ],
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAppointment(
    BuildContext context,
    VetAppointmentRecord appointment,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete vet appointment?',
      message: '“${appointment.title}” will be removed. This cannot be undone.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteVetAppointment(appointment.id);
    if (context.mounted) showModuleSnack(context, 'Appointment deleted.');
  }

  Future<void> _deleteCostEntry(
    BuildContext context,
    CostEntryRecord entry,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete cost entry?',
      message: '“${entry.category}” will be removed from cost history.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteCostEntry(entry.id);
    if (context.mounted) showModuleSnack(context, 'Cost entry deleted.');
  }
}

String _appointmentSubtitle(
  VetAppointmentRecord appointment,
  String currencyCode,
) {
  final parts = <String>[
    appointment.visitType.label,
    moduleDateTimeLabel(appointment.scheduledAt),
  ];
  if (appointment.clinic != null) parts.add(appointment.clinic!);
  if (appointment.vetName != null) parts.add(appointment.vetName!);
  final cost = appointment.effectiveCost;
  if (cost != null) {
    parts.add(CostTracker.formatMoney(cost, currencyCode));
  }
  return parts.join(' · ');
}

class _UpcomingAppointmentTile extends StatelessWidget {
  const _UpcomingAppointmentTile({
    required this.appointment,
    required this.index,
    required this.now,
    required this.currencyCode,
    required this.onComplete,
    required this.onPrep,
    required this.onEdit,
    required this.onDelete,
  });

  final VetAppointmentRecord appointment;
  final int index;
  final DateTime now;
  final String currencyCode;
  final VoidCallback onComplete;
  final VoidCallback onPrep;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final days = VetPlanner.daysUntil(appointment, now);
    final pillLabel = days == 0
        ? 'Today'
        : (days == 1 ? 'Tomorrow' : 'In ${days}d');
    final pillColor = days == 0 ? PawColors.coralDeep : PawColors.sageDeep;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ModuleEntryTile(
          icon: PhosphorIconsRegular.stethoscope,
          index: index,
          title: appointment.title,
          subtitle: _appointmentSubtitle(appointment, currencyCode),
          pillLabel: pillLabel,
          pillColor: pillColor,
          onTap: onEdit,
          onDelete: onDelete,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: onComplete,
                icon: const PhosphorIcon(PhosphorIconsBold.check, size: 18),
                label: const Text('Complete'),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: onPrep,
              icon: const PhosphorIcon(
                PhosphorIconsRegular.clipboardText,
                size: 18,
              ),
              label: const Text('Prep'),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Edit appointment',
              onPressed: onEdit,
              icon: const PhosphorIcon(
                PhosphorIconsRegular.pencilSimple,
                size: 20,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
