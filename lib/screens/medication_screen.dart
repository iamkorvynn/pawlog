import 'package:material_ui/material_ui.dart';

import '../domain/logic/dosage_calculator.dart';
import '../domain/models/medication.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'medication_forms.dart';

/// Medication plans, dosage calculator summary, and administration log for
/// one pet.
class MedicationScreen extends StatelessWidget {
  const MedicationScreen({super.key, required this.petId});

  final int petId;

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final pet = controller.petById(petId);
    if (pet == null) {
      return const ModuleScaffold(
        title: 'Medication',
        body: ModuleEmpty(
          title: 'Pet not found',
          message: 'This pet may have been deleted.',
        ),
      );
    }
    final plans = controller.medicationPlansForPet(petId);
    final doses = controller.medicationDosesForPet(petId);
    final activePlans = plans.where((plan) => plan.isActive).length;
    final adherence = DosageCalculator.adherenceRate(doses);
    final planNames = {for (final plan in plans) plan.id: plan.name};

    return ModuleScaffold(
      title: 'Medication — ${pet.name}',
      fabLabel: 'Add plan',
      onFab: () => showMedicationPlanForm(context, pet: pet),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Active plans',
                  value: activePlans,
                  icon: PhosphorIconsRegular.pill,
                  accentBg: PawColors.coralSoft,
                  accentFg: PawColors.coralDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Adherence',
                  value: null,
                  valueText: doses.isEmpty
                      ? '—'
                      : '${(adherence * 100).round()}%',
                  icon: PhosphorIconsRegular.checkCircle,
                  accentBg: PawColors.sageSoft,
                  accentFg: PawColors.sageDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Doses logged',
                  value: doses.length,
                  icon: PhosphorIconsRegular.clipboardText,
                  accentBg: PawColors.apricotSoft,
                  accentFg: PawColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (plans.isEmpty)
            ModuleEmpty(
              title: 'No medication plans yet',
              message:
                  'Add a plan to calculate doses from ${pet.name}\'s weight '
                  'and log every administration.',
              actionLabel: 'Add medication plan',
              onAction: () => showMedicationPlanForm(context, pet: pet),
            )
          else ...[
            ModuleSection(
              title: 'Plans',
              icon: PhosphorIconsRegular.pill,
              child: Column(
                children: [
                  for (var i = 0; i < plans.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _PlanTile(
                      plan: plans[i],
                      index: i,
                      subtitle: _planSubtitle(context, plans[i], doses),
                      onLogDose: () => showDoseLogForm(
                        context,
                        pet: pet,
                        plan: plans[i],
                      ),
                      onEdit: () => showMedicationPlanForm(
                        context,
                        pet: pet,
                        existing: plans[i],
                      ),
                      onDelete: () => _deletePlan(context, plans[i]),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            ModuleSection(
              title: 'Administration log',
              icon: PhosphorIconsRegular.clockCounterClockwise,
              index: 1,
              child: doses.isEmpty
                  ? const Text(
                      'No doses logged yet. Use “Log dose” on a plan to '
                      'record the first administration.',
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < doses.length; i++) ...[
                          if (i > 0) const SizedBox(height: 10),
                          ModuleEntryTile(
                            icon: PhosphorIconsRegular.pill,
                            index: i,
                            title:
                                '${planNames[doses[i].planId] ?? 'Medication'}'
                                ' · ${doses[i].doseMg.toStringAsFixed(2)} mg'
                                '${doses[i].volumeMl != null ? ' · ${doses[i].volumeMl!.toStringAsFixed(2)} ml' : ''}',
                            subtitle:
                                '${moduleDateTimeLabel(doses[i].givenAt)}'
                                '${doses[i].notes != null ? ' · ${doses[i].notes}' : ''}',
                            pillLabel: doses[i].status.label,
                            pillColor: switch (doses[i].status) {
                              DoseStatus.given => PawColors.sageDeep,
                              DoseStatus.missed => PawColors.clay,
                              DoseStatus.skipped => PawColors.coralDeep,
                            },
                            onDelete: () => _deleteDose(context, doses[i]),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }

  String _planSubtitle(
    BuildContext context,
    MedicationPlanRecord plan,
    List<MedicationDoseRecord> doses,
  ) {
    final controller = PawLogScope.of(context);
    final pet = controller.petById(petId);
    final parts = <String>[
      '${plan.doseMgPerKg} mg/kg every ${plan.frequencyHours}h',
    ];
    final weight = pet?.weightKg;
    if (weight != null) {
      final doseMg =
          DosageCalculator.doseMg(weightKg: weight, mgPerKg: plan.doseMgPerKg);
      parts.add('${doseMg.toStringAsFixed(2)} mg per dose');
    }
    final planDoses = doses.where((dose) => dose.planId == plan.id).toList();
    final given = planDoses.where((dose) => dose.wasGiven).toList();
    if (given.isNotEmpty) {
      final next = DosageCalculator.nextDoseAt(
        lastGivenAt: given.first.givenAt,
        frequencyHours: plan.frequencyHours,
      );
      parts.add('next ${moduleDateTimeLabel(next)}');
    } else {
      parts.add('starts ${moduleDateLabel(plan.startDate)}');
    }
    final remaining = DosageCalculator.remainingDoses(
      plan: plan,
      dosesGiven: given.length,
    );
    if (remaining != null) parts.add('$remaining doses left');
    if (!plan.isActive) parts.add('inactive');
    return parts.join(' · ');
  }

  Future<void> _deletePlan(
    BuildContext context,
    MedicationPlanRecord plan,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete medication plan?',
      message:
          '“${plan.name}” and its dose log will be removed. This cannot be '
          'undone.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteMedicationPlan(plan.id);
    if (context.mounted) {
      showModuleSnack(context, 'Medication plan deleted.');
    }
  }

  Future<void> _deleteDose(
    BuildContext context,
    MedicationDoseRecord dose,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete dose log?',
      message: 'This administration entry will be removed.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteMedicationDose(dose.id);
    if (context.mounted) showModuleSnack(context, 'Dose log deleted.');
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.plan,
    required this.index,
    required this.subtitle,
    required this.onLogDose,
    required this.onEdit,
    required this.onDelete,
  });

  final MedicationPlanRecord plan;
  final int index;
  final String subtitle;
  final VoidCallback onLogDose;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ModuleEntryTile(
          icon: PhosphorIconsRegular.pill,
          index: index,
          title: plan.name,
          subtitle: subtitle,
          pillLabel: plan.isActive ? 'Active' : 'Inactive',
          onTap: onEdit,
          onDelete: onDelete,
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: onLogDose,
          icon: const PhosphorIcon(PhosphorIconsBold.check, size: 18),
          label: const Text('Log dose'),
        ),
      ],
    );
  }
}
