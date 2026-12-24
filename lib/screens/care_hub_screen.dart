import 'package:material_ui/material_ui.dart';

import '../state/pawlog_controller.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/module_widgets.dart';
import '../widgets/paw_icons.dart';
import '../widgets/phosphor_shim.dart';
import 'deep_stats_screen.dart';
import 'documents_screen.dart';
import 'export_screen.dart';
import 'feeding_screen.dart';
import 'grooming_screen.dart';
import 'health_screen.dart';
import 'household_screen.dart';
import 'medication_screen.dart';
import 'photos_filters_screen.dart';
import 'reminders_screen.dart';
import 'training_screen.dart';
import 'vaccination_screen.dart';
import 'vet_screen.dart';
import 'walk_screen.dart';
import 'weight_goal_screen.dart';

/// Care hub: one entry point to every care-expansion module. Per-pet modules
/// open scoped to the selected pet; household modules span all pets.
class CareHubScreen extends StatefulWidget {
  const CareHubScreen({super.key, this.initialPetId});

  final int? initialPetId;

  @override
  State<CareHubScreen> createState() => _CareHubScreenState();
}

class _CareHubScreenState extends State<CareHubScreen> {
  int? _petId;

  @override
  void initState() {
    super.initState();
    _petId = widget.initialPetId;
  }

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final pets = controller.activePets;
    final selectedId = _petId != null &&
            pets.any((pet) => pet.id == _petId)
        ? _petId
        : (pets.isEmpty ? null : pets.first.id);
    final selectedPet =
        selectedId == null ? null : controller.petById(selectedId);

    if (!controller.isLoaded) {
      return const ModuleScaffold(
        title: 'Care hub',
        body: ModuleLoading(),
      );
    }

    return ModuleScaffold(
      title: 'Care hub',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          if (pets.isEmpty)
            const ModuleEmpty(
              title: 'Add a pet to unlock care tools',
              message:
                  'Medication, feeding, walks, grooming, health, training, '
                  'and more will appear here once you add your first pet.',
            )
          else ...[
            Text(
              'FOR ${selectedPet!.name.toUpperCase()}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final pet in pets) ...[
                    ChoiceChip(
                      avatar: PhosphorIcon(
                        PawIcons.species(pet.species),
                        size: 16,
                      ),
                      label: Text(pet.name),
                      selected: pet.id == selectedId,
                      onSelected: (_) => setState(() => _petId = pet.id),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (final (index, entry) in _petModules(selectedId!).indexed) ...[
              if (index > 0) const SizedBox(height: 10),
              ModuleEntryTile(
                icon: entry.icon,
                index: index,
                title: entry.title,
                subtitle: entry.subtitle,
                pillLabel: entry.badge?.call(controller, selectedId),
                onTap: () => Navigator.of(context).push(
                  PawPageRoute(builder: (_) => entry.screen),
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
          Text(
            'HOUSEHOLD',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 8),
          for (final (index, entry) in _householdModules.indexed) ...[
            if (index > 0) const SizedBox(height: 10),
            ModuleEntryTile(
              icon: entry.icon,
              index: index,
              title: entry.title,
              subtitle: entry.subtitle,
              onTap: () => Navigator.of(context).push(
                PawPageRoute(builder: (_) => entry.screen),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<_HubEntry> _petModules(int petId) => [
        _HubEntry(
          icon: PhosphorIconsRegular.pill,
          title: 'Medication',
          subtitle: 'Dosage calculator and administration log',
          screen: MedicationScreen(petId: petId),
          badge: (c, id) {
            final active = c
                .medicationPlansForPet(id)
                .where((plan) => plan.isActive)
                .length;
            return active == 0 ? null : '$active active';
          },
        ),
        _HubEntry(
          icon: PhosphorIconsRegular.syringe,
          title: 'Vaccinations',
          subtitle: 'Booster forecasting and overdue escalation',
          screen: VaccinationScreen(petId: petId),
          badge: (c, id) {
            final count = c
                .vetRecordsForPet(id)
                .where((record) => record.isVaccine)
                .length;
            return count == 0 ? null : '$count records';
          },
        ),
        _HubEntry(
          icon: PhosphorIconsRegular.scales,
          title: 'Weight & body condition',
          subtitle: 'Goal tracking and 9-point condition trends',
          screen: WeightGoalScreen(petId: petId),
          badge: (c, id) =>
              c.activeWeightGoalForPet(id) == null ? null : 'Goal set',
        ),
        _HubEntry(
          icon: PhosphorIconsRegular.bowlFood,
          title: 'Feeding',
          subtitle: 'Portion calculator and meal log',
          screen: FeedingScreen(petId: petId),
          badge: (c, id) {
            final count = c.mealLogsForPet(id).length;
            return count == 0 ? null : '$count meals';
          },
        ),
        _HubEntry(
          icon: PhosphorIconsRegular.personSimpleWalk,
          title: 'Walks & exercise',
          subtitle: 'Distance and duration goals',
          screen: WalkScreen(petId: petId),
          badge: (c, id) {
            final count = c.walkLogsForPet(id).length;
            return count == 0 ? null : '$count walks';
          },
        ),
        _HubEntry(
          icon: PhosphorIconsRegular.scissors,
          title: 'Grooming',
          subtitle: 'Coat-aware planner and session history',
          screen: GroomingScreen(petId: petId),
          badge: (c, id) {
            final overdue = c
                .groomingPlansForPet(id)
                .where((plan) =>
                    plan.isActive && plan.isOverdueOn(c.now))
                .length;
            return overdue == 0 ? null : '$overdue overdue';
          },
        ),
        _HubEntry(
          icon: PhosphorIconsRegular.stethoscope,
          title: 'Vet visits & costs',
          subtitle: 'Appointment planner, budgets, and spending',
          screen: VetScreen(petId: petId),
          badge: (c, id) {
            final upcoming = c
                .vetAppointmentsForPet(id)
                .where((appt) => appt.isUpcomingOn(c.now))
                .length;
            return upcoming == 0 ? null : '$upcoming upcoming';
          },
        ),
        _HubEntry(
          icon: PhosphorIconsRegular.heartbeat,
          title: 'Health diary',
          subtitle: 'Symptoms, severity, and vet-contact prompts',
          screen: HealthScreen(petId: petId),
          badge: (c, id) {
            final count = c.symptomEntriesForPet(id).length;
            return count == 0 ? null : '$count entries';
          },
        ),
        _HubEntry(
          icon: PhosphorIconsRegular.trophy,
          title: 'Training',
          subtitle: 'Skills, milestones, and session log',
          screen: TrainingScreen(petId: petId),
          badge: (c, id) {
            final milestones = c
                .trainingEntriesForPet(id)
                .where((entry) => entry.isMilestone)
                .length;
            return milestones == 0 ? null : '$milestones milestones';
          },
        ),
        _HubEntry(
          icon: PhosphorIconsRegular.identificationCard,
          title: 'Documents vault',
          subtitle: 'Certificates, insurance, and renewal dates',
          screen: DocumentsScreen(petId: petId),
          badge: (c, id) {
            final expired = c
                .petDocumentsForPet(id)
                .where((doc) => doc.isExpiredOn(c.now))
                .length;
            return expired == 0 ? null : '$expired expired';
          },
        ),
        _HubEntry(
          icon: PhosphorIconsRegular.image,
          title: 'Photos & saved filters',
          subtitle: 'Photo timeline and reusable pet filters',
          screen: PhotosFiltersScreen(petId: petId),
          badge: (c, id) {
            final count = c.photoEntriesForPet(id).length;
            return count == 0 ? null : '$count photos';
          },
        ),
      ];

  List<_HubEntry> get _householdModules => [
        _HubEntry(
          icon: PhosphorIconsRegular.house,
          title: 'Household dashboard',
          subtitle: 'All pets, workload, and bulk care actions',
          screen: const HouseholdScreen(),
        ),
        _HubEntry(
          icon: PhosphorIconsRegular.bell,
          title: 'Reminder digest',
          subtitle: 'Daily digest preview and quiet hours',
          screen: const RemindersScreen(),
        ),
        _HubEntry(
          icon: PhosphorIconsRegular.chartLineUp,
          title: 'Deep stats',
          subtitle: 'Adherence, activity, costs, and coverage',
          screen: const DeepStatsScreen(),
        ),
        _HubEntry(
          icon: PhosphorIconsRegular.export,
          title: 'Export data',
          subtitle: 'CSV tables and JSON backup',
          screen: const ExportScreen(),
        ),
      ];
}

class _HubEntry {
  const _HubEntry({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.screen,
    this.badge,
  });

  final PhosphorIconData icon;
  final String title;
  final String subtitle;
  final Widget screen;
  final String? Function(PawLogController controller, int petId)? badge;
}
