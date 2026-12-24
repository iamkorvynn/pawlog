import 'package:material_ui/material_ui.dart';

import '../domain/models/pet_records.dart';

/// Compact rolling-window selector chips for deep analytics screens.
class StatsRangeSelector extends StatelessWidget {
  const StatsRangeSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.options = const [7, 30, 90],
  });

  final int value;
  final ValueChanged<int> onChanged;
  final List<int> options;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final days in options)
          ChoiceChip(
            label: Text('$days days'),
            selected: value == days,
            onSelected: (selected) {
              if (selected) onChanged(days);
            },
          ),
      ],
    );
  }
}

/// Dropdown filter selecting either all pets (`null`) or one active pet ID.
class PetStatsFilter extends StatelessWidget {
  const PetStatsFilter({
    super.key,
    required this.pets,
    required this.value,
    required this.onChanged,
  });

  final List<PetRecord> pets;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final effectiveValue =
        value != null && pets.any((pet) => pet.id == value) ? value : null;

    return DropdownButtonFormField<int?>(
      key: ValueKey<int?>(effectiveValue),
      initialValue: effectiveValue,
      decoration: const InputDecoration(
        labelText: 'Pet',
        border: OutlineInputBorder(),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('All pets'),
        ),
        for (final pet in pets)
          DropdownMenuItem<int?>(
            value: pet.id,
            child: Text(pet.name),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
