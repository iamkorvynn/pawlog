import 'package:material_ui/material_ui.dart';

import '../domain/logic/date_utils.dart';
import '../domain/models/app_preferences.dart';
import '../domain/models/pet_records.dart';
import '../theme/pawlog_theme.dart';
import 'animated_primitives.dart';
import 'due_badge.dart';
import 'pet_photo.dart';
import 'phosphor_shim.dart';

/// Stagger-ready card representing a pet in the Pets list screen.
class PetCard extends StatelessWidget {
  const PetCard({
    super.key,
    required this.summary,
    required this.weightUnit,
    required this.now,
    required this.onTap,
  });

  final PetWithSummary summary;
  final WeightUnit weightUnit;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pet = summary.pet;
    final textTheme = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    final metaParts = <String>[
      pet.breed?.trim().isNotEmpty == true ? pet.breed!.trim() : pet.species.label,
      if (pet.dateOfBirth != null) PawDateUtils.formatAge(pet.dateOfBirth, now: now),
      if (pet.weightKg != null) weightUnit.format(pet.weightKg!),
    ];

    return BouncyPress(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: PawTheme.cardDecoration(context),
        child: Row(
          children: [
            PetAvatar(
              species: pet.species,
              photoPath: pet.photoPath,
              size: 56,
              heroTag: 'pet-avatar-${pet.id}',
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          pet.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      if (pet.isArchived) ...[
                        const SizedBox(width: 6),
                        Text(
                          'Archived',
                          style: textTheme.labelSmall,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    metaParts.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  if (summary.nextDueTask != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        DueBadge(
                          status: summary.nextDueTask!.status,
                          daysDelta: summary.nextDueTask!.daysDelta,
                          compact: true,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            summary.nextDueTask!.schedule.displayTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            PhosphorIcon(
              PhosphorIconsRegular.caretRight,
              size: 18,
              color: muted,
            ),
          ],
        ),
      ),
    );
  }
}
