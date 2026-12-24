import 'package:material_ui/material_ui.dart';

import '../domain/logic/pet_query.dart';
import '../domain/logic/saved_filter_logic.dart';
import '../domain/models/species.dart';
import '../state/pawlog_controller.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/empty_state.dart';
import '../widgets/paw_icons.dart';
import '../widgets/pet_card.dart';
import '../widgets/phosphor_shim.dart';
import 'add_edit_pet_screen.dart';
import 'pet_detail_screen.dart';

/// Pets list screen with text search, species filter chips, sort menu, and
/// archived toggle.
class PetsScreen extends StatefulWidget {
  const PetsScreen({super.key});

  @override
  State<PetsScreen> createState() => _PetsScreenState();
}

class _PetsScreenState extends State<PetsScreen> {
  final _searchController = TextEditingController();
  PetFilter _filter = const PetFilter();
  bool _onlyOverdue = false;
  int? _appliedFilterId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openSortSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sort pets', style: Theme.of(ctx).textTheme.headlineSmall),
                const SizedBox(height: 10),
                ...PetSortOption.values.map((option) {
                  final selected = _filter.sort == option;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(option.label),
                    trailing: selected
                        ? const PhosphorIcon(
                            PhosphorIconsBold.check,
                            size: 20,
                          )
                        : null,
                    onTap: () {
                      setState(() => _filter = _filter.copyWith(sort: option));
                      Navigator.of(ctx).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    var results = controller.queryPets(_filter);
    if (_onlyOverdue) {
      results = results.where((r) => r.overdueCount > 0).toList();
    }
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pets'),
        actions: [
          IconButton(
            tooltip: _filter.showArchived ? 'Show active pets' : 'Show archived',
            icon: PhosphorIcon(
              PhosphorIconsRegular.archive,
              size: 22,
              color: _filter.showArchived
                  ? Theme.of(context).colorScheme.tertiary
                  : null,
            ),
            onPressed: () => setState(
              () => _filter =
                  _filter.copyWith(showArchived: !_filter.showArchived),
            ),
          ),
          IconButton(
            tooltip: 'Sort pets',
            icon: const PhosphorIcon(
              PhosphorIconsRegular.slidersHorizontal,
              size: 22,
            ),
            onPressed: _openSortSheet,
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search name, breed, microchip…',
                prefixIcon: const Center(
                  widthFactor: 1,
                  child: PhosphorIcon(
                    PhosphorIconsRegular.magnifyingGlass,
                    size: 20,
                  ),
                ),
                suffixIcon: _filter.query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const PhosphorIcon(PhosphorIconsRegular.x, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _filter = _filter.copyWith(query: ''));
                        },
                      ),
              ),
              onChanged: (value) =>
                  setState(() => _filter = _filter.copyWith(query: value)),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    selected: _filter.species == null,
                    showCheckmark: false,
                    label: const Text('All'),
                    onSelected: (_) => setState(
                      () => _filter = _filter.copyWith(clearSpecies: true),
                    ),
                  ),
                ),
                ...PetSpecies.values.map((s) {
                  final selected = _filter.species == s;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: selected,
                      showCheckmark: false,
                      avatar: PhosphorIcon(
                        PawIcons.species(s),
                        size: 16,
                        color: selected
                            ? Theme.of(context).colorScheme.onPrimary
                            : null,
                      ),
                      label: Text(s.label),
                      onSelected: (_) => setState(
                        () => _filter = selected
                            ? _filter.copyWith(clearSpecies: true)
                            : _filter.copyWith(species: s),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          if (controller.savedFilters.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final saved in controller.savedFilters)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: _appliedFilterId == saved.id,
                        showCheckmark: false,
                        avatar: const PhosphorIcon(
                          PhosphorIconsRegular.funnel,
                          size: 16,
                        ),
                        label: Text(saved.name),
                        onSelected: (selected) => setState(() {
                          if (selected) {
                            _appliedFilterId = saved.id;
                            _filter = SavedFilterLogic.toPetFilter(saved);
                            _onlyOverdue = saved.onlyOverdue;
                            _searchController.text = saved.query;
                          } else {
                            _appliedFilterId = null;
                            _filter = const PetFilter();
                            _onlyOverdue = false;
                            _searchController.clear();
                          }
                        }),
                      ),
                    ),
                ],
              ),
            ),
          if (_filter.showArchived)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Showing archived pets',
                  style: textTheme.labelMedium,
                ),
              ),
            ),
          const SizedBox(height: 10),
          Expanded(
            child: results.isEmpty
                ? _buildEmpty(context, controller.pets.isEmpty)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final summary = results[index];
                      return FadeSlideEntrance(
                        delay: Duration(milliseconds: (index * 40).clamp(0, 240)),
                        child: PetCard(
                          summary: summary,
                          weightUnit: controller.weightUnit,
                          now: controller.now,
                          onTap: () => Navigator.of(context).push(
                            PawPageRoute(
                              builder: (_) =>
                                  PetDetailScreen(petId: summary.pet.id),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, bool completelyEmpty) {
    if (completelyEmpty && !_filter.hasActiveFilters) {
      return EmptyState(
        title: 'Add your first pet',
        message:
            'Create a profile with species, birthday, weight, and custom care schedules.',
        actionLabel: 'Add pet',
        onAction: () => Navigator.of(context).push(
          PawPageRoute(
            builder: (_) => const AddEditPetScreen(),
            slideFromBottom: true,
          ),
        ),
      );
    }

    if (_filter.showArchived) {
      return EmptyState(
        title: 'No archived pets',
        message: 'Pets you archive will appear here safely.',
        actionLabel: 'Back to active pets',
        actionIcon: PhosphorIconsRegular.arrowLeft,
        onAction: () =>
            setState(() => _filter = _filter.copyWith(showArchived: false)),
      );
    }

    return EmptyState(
      title: 'No matching pets',
      message: 'Try clearing your search text or species filter.',
      actionLabel: 'Clear filters',
      actionIcon: PhosphorIconsRegular.x,
      onAction: () {
        _searchController.clear();
        setState(() => _filter = const PetFilter());
      },
    );
  }
}
