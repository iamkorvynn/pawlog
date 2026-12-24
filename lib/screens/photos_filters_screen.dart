import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../domain/logic/photo_timeline.dart';
import '../domain/logic/saved_filter_logic.dart';
import '../domain/models/pet_records.dart';
import '../domain/models/saved_filter.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../theme/pawlog_theme.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'photo_forms.dart';

/// Displays one pet's month-grouped photo timeline alongside global saved
/// pet-list filters that can be created, edited, deleted, and preview-applied.
class PhotosFiltersScreen extends StatelessWidget {
  const PhotosFiltersScreen({super.key, required this.petId});

  final int petId;

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final pet = controller.petById(petId);
    if (pet == null) {
      return const ModuleScaffold(
        title: 'Photos & filters',
        body: ModuleEmpty(
          title: 'Pet not found',
          message: 'This pet may have been deleted.',
        ),
      );
    }

    final photos = controller.photoEntriesForPet(petId);
    final grouped = PhotoTimeline.groupByMonth(photos);
    final milestoneCount = PhotoTimeline.milestones(photos).length;
    final savedFilters = controller.savedFilters;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ModuleScaffold(
      title: 'Photos — ${pet.name}',
      fabLabel: 'Add photo',
      onFab: () => showPhotoEntryForm(context, pet: pet),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Photos',
                  value: photos.length,
                  icon: PhosphorIconsRegular.image,
                  accentBg:
                      isDark ? PawColors.darkApricotSoft : PawColors.apricotSoft,
                  accentFg: isDark ? PawColors.apricot : PawColors.navy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Milestones',
                  value: milestoneCount,
                  icon: PhosphorIconsRegular.sparkle,
                  accentBg:
                      isDark ? PawColors.darkClaySoft : PawColors.coralSoft,
                  accentFg: isDark ? PawColors.darkCoralText : PawColors.coralDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Filters',
                  value: savedFilters.length,
                  icon: PhosphorIconsRegular.funnel,
                  accentBg:
                      isDark ? PawColors.darkSageSoft : PawColors.sageSoft,
                  accentFg: isDark ? PawColors.darkSage : PawColors.sageDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Photo timeline',
            icon: PhosphorIconsRegular.image,
            child: photos.isEmpty
                ? ModuleEmpty(
                    title: 'No photos yet',
                    message:
                        'Capture milestones and everyday moments to build ${pet.name}\'s timeline.',
                    actionLabel: 'Add photo',
                    onAction: () => showPhotoEntryForm(context, pet: pet),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final entry in grouped.entries) ...[
                        Padding(
                          padding: EdgeInsets.only(
                            top: entry.key == grouped.keys.first ? 0 : 14,
                            bottom: 8,
                          ),
                          child: Text(
                            _formatMonthHeading(entry.key),
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ),
                        for (var i = 0; i < entry.value.length; i++) ...[
                          if (i > 0) const SizedBox(height: 10),
                          _PhotoTimelineTile(
                            photo: entry.value[i],
                            pet: pet,
                            index: i,
                            onDelete: () =>
                                _deletePhoto(context, entry.value[i]),
                          ),
                        ],
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Saved filters',
            icon: PhosphorIconsRegular.funnel,
            index: 1,
            trailing: TextButton.icon(
              onPressed: () => showSavedFilterForm(
                context,
                existingFilters: savedFilters,
              ),
              icon: const PhosphorIcon(PhosphorIconsRegular.plus, size: 16),
              label: const Text('Add filter'),
            ),
            child: savedFilters.isEmpty
                ? ModuleEmpty(
                    title: 'No saved filters yet',
                    message:
                        'Save pet search presets to quickly check groups like overdue dogs or archived profiles.',
                    actionLabel: 'Add filter',
                    onAction: () => showSavedFilterForm(
                      context,
                      existingFilters: savedFilters,
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < savedFilters.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _SavedFilterTile(
                          filter: savedFilters[i],
                          index: i,
                          onApply: () => _applyFilter(
                            context,
                            controller,
                            savedFilters[i],
                          ),
                          onEdit: () => showSavedFilterForm(
                            context,
                            existing: savedFilters[i],
                            existingFilters: savedFilters,
                          ),
                          onDelete: () =>
                              _deleteFilter(context, savedFilters[i]),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _deletePhoto(
    BuildContext context,
    PhotoEntryRecord photo,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete photo entry?',
      message: 'This timeline entry will be removed.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deletePhotoEntry(photo.id);
    if (context.mounted) {
      showModuleSnack(context, 'Photo entry deleted.');
    }
  }

  Future<void> _deleteFilter(
    BuildContext context,
    SavedFilterRecord filter,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete saved filter?',
      message: '“${filter.name}” will be removed from your saved filters.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deleteSavedFilter(filter.id);
    if (context.mounted) {
      showModuleSnack(context, 'Saved filter deleted.');
    }
  }

  Future<void> _applyFilter(
    BuildContext context,
    PawLogController controller,
    SavedFilterRecord filter,
  ) async {
    var matches = controller.queryPets(SavedFilterLogic.toPetFilter(filter));
    if (filter.onlyOverdue) {
      matches = matches.where((summary) => summary.overdueCount > 0).toList();
    }
    final count = matches.length;
    final petWord = count == 1 ? 'pet' : 'pets';
    final description = SavedFilterLogic.describe(filter);
    final previewNames = matches.take(5).map((s) => s.pet.name).join(', ');
    final overflow = matches.length > 5 ? ' and ${matches.length - 5} more' : '';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(filter.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              description,
              style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                    color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Matches $count $petWord.',
              style: Theme.of(dialogContext).textTheme.titleSmall,
            ),
            if (matches.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '$previewNames$overflow',
                style: Theme.of(dialogContext).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  String _formatMonthHeading(String monthKey) {
    const months = [
      'JANUARY',
      'FEBRUARY',
      'MARCH',
      'APRIL',
      'MAY',
      'JUNE',
      'JULY',
      'AUGUST',
      'SEPTEMBER',
      'OCTOBER',
      'NOVEMBER',
      'DECEMBER',
    ];
    final parts = monthKey.split('-');
    if (parts.length != 2) return monthKey;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null || month < 1 || month > 12) {
      return monthKey;
    }
    return '${months[month - 1]} $year';
  }
}

class _PhotoTimelineTile extends StatelessWidget {
  const _PhotoTimelineTile({
    required this.photo,
    required this.pet,
    required this.index,
    required this.onDelete,
  });

  final PhotoEntryRecord photo;
  final PetRecord pet;
  final int index;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final caption = photo.caption?.trim();
    final title = (caption != null && caption.isNotEmpty)
        ? caption
        : (photo.hasMilestone ? photo.milestone!.trim() : 'Photo entry');
    final ageLabel = PhotoTimeline.ageAtPhoto(
      dateOfBirth: pet.dateOfBirth,
      takenAt: photo.takenAt,
    );
    final metaParts = <String>[
      moduleDateLabel(photo.takenAt),
      if (ageLabel.isNotEmpty) 'Age $ageLabel',
    ];
    final trimmedPath = photo.photoPath.trim();

    Widget fallbackDisc() => Container(
          width: 56,
          height: 56,
          color: isDark ? PawColors.darkApricotSoft : PawColors.apricotSoft,
          child: Center(
            child: PhosphorIcon(
              PhosphorIconsRegular.image,
              size: 24,
              color: isDark ? PawColors.apricot : PawColors.navy,
            ),
          ),
        );

    return FadeSlideEntrance(
      delay: Duration(milliseconds: 35 * (index > 10 ? 10 : index)),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: PawTheme.cardDecoration(context),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 56,
                height: 56,
                child: trimmedPath.isEmpty
                    ? fallbackDisc()
                    : Image.file(
                        File(trimmedPath),
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => fallbackDisc(),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    metaParts.join(' · '),
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (photo.hasMilestone) ...[
                    const SizedBox(height: 6),
                    StatusPill(
                      label: photo.milestone!.trim(),
                      color: isDark
                          ? PawColors.darkCoralText
                          : PawColors.coralDeep,
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: 'Delete photo',
              onPressed: onDelete,
              icon: const PhosphorIcon(PhosphorIconsRegular.trash, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedFilterTile extends StatelessWidget {
  const _SavedFilterTile({
    required this.filter,
    required this.index,
    required this.onApply,
    required this.onEdit,
    required this.onDelete,
  });

  final SavedFilterRecord filter;
  final int index;
  final VoidCallback onApply;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final description = SavedFilterLogic.describe(filter);

    final card = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: PawTheme.cardDecoration(context),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isDark ? PawColors.darkSageSoft : PawColors.sageSoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsRegular.funnel,
                size: 20,
                color: isDark ? PawColors.darkSage : PawColors.sageDeep,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  filter.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit ${filter.name}',
            onPressed: onEdit,
            icon: const PhosphorIcon(
              PhosphorIconsRegular.pencilSimple,
              size: 19,
            ),
          ),
          IconButton(
            tooltip: 'Delete ${filter.name}',
            onPressed: onDelete,
            icon: const PhosphorIcon(PhosphorIconsRegular.trash, size: 19),
          ),
        ],
      ),
    );

    return FadeSlideEntrance(
      delay: Duration(milliseconds: 35 * (index > 10 ? 10 : index)),
      child: Semantics(
        button: true,
        label: '${filter.name}. $description. Tap to check matching pets.',
        child: BouncyPress(onTap: onApply, child: card),
      ),
    );
  }
}
