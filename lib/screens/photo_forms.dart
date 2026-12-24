import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/logic/pet_query.dart';
import '../domain/logic/saved_filter_logic.dart';
import '../domain/models/pet_records.dart';
import '../domain/models/saved_filter.dart';
import '../domain/models/species.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../theme/pawlog_theme.dart';
import '../widgets/module_forms.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';

/// Opens a bottom-sheet form to add a new photo timeline entry for [pet].
Future<void> showPhotoEntryForm(
  BuildContext context, {
  required PetRecord pet,
}) {
  return showModuleSheet<void>(
    context,
    title: 'Add photo — ${pet.name}',
    builder: (_) => _PhotoEntryForm(pet: pet),
  );
}

class _PhotoEntryForm extends StatefulWidget {
  const _PhotoEntryForm({required this.pet});

  final PetRecord pet;

  @override
  State<_PhotoEntryForm> createState() => _PhotoEntryFormState();
}

class _PhotoEntryFormState extends State<_PhotoEntryForm> {
  final _formKey = GlobalKey<FormState>();
  final _pathController = TextEditingController();
  final _captionController = TextEditingController();
  final _milestoneController = TextEditingController();
  DateTime _takenAt = DateTime.now();
  bool _showPathField = false;
  String? _pickerNote;
  bool _saving = false;

  @override
  void dispose() {
    _pathController.dispose();
    _captionController.dispose();
    _milestoneController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        setState(() {
          _pathController.text = image.path;
          _pickerNote = null;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _showPathField = true;
        _pickerNote =
            'Photo picker is unavailable on this device. Enter a local file path below instead.';
      });
    }
  }

  Future<void> _save() async {
    final trimmedPath = _pathController.text.trim();
    if (trimmedPath.isEmpty) {
      setState(() => _showPathField = true);
      _formKey.currentState?.validate();
      showModuleSnack(context, 'Choose a photo or enter a file path.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final caption = _captionController.text.trim();
    final milestone = _milestoneController.text.trim();
    try {
      await PawLogScope.of(context).addPhotoEntry(
        PhotoEntryRecord(
          id: 0,
          petId: widget.pet.id,
          photoPath: trimmedPath,
          takenAt: _takenAt,
          caption: caption.isEmpty ? null : caption,
          milestone: milestone.isEmpty ? null : milestone,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the photo entry.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final photoPath = _pathController.text.trim();
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: isDark
                      ? PawColors.darkApricotSoft
                      : PawColors.apricotSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: photoPath.isEmpty
                    ? Center(
                        child: PhosphorIcon(
                          PhosphorIconsRegular.image,
                          size: 28,
                          color: isDark ? PawColors.apricot : PawColors.navy,
                        ),
                      )
                    : Image.file(
                        File(photoPath),
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Center(
                          child: PhosphorIcon(
                            PhosphorIconsRegular.image,
                            size: 28,
                            color: isDark ? PawColors.apricot : PawColors.navy,
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: _pickPhoto,
                      icon: const PhosphorIcon(
                        PhosphorIconsRegular.camera,
                        size: 18,
                      ),
                      label: Text(
                        photoPath.isEmpty ? 'Choose photo' : 'Change photo',
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _showPathField = !_showPathField),
                      child: Text(
                        _showPathField
                            ? 'Hide manual path'
                            : 'Enter path manually',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_pickerNote != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? PawColors.darkApricotSoft : PawColors.apricotSoft,
                borderRadius: BorderRadius.circular(PawTheme.radiusInput),
              ),
              child: Text(
                _pickerNote!,
                style: textTheme.bodySmall?.copyWith(
                  color: isDark ? PawColors.darkOnSurface : PawColors.navy,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (_showPathField)
            ModuleTextField(
              controller: _pathController,
              label: 'Photo path',
              hint: '/path/to/photo.jpg',
              onChanged: (_) => setState(() {}),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please choose a photo or enter a file path.';
                }
                return null;
              },
            ),
          ModuleTextField(
            controller: _captionController,
            label: 'Caption (optional)',
            hint: 'Sunny morning in the park',
            maxLines: 2,
          ),
          ModuleTextField(
            controller: _milestoneController,
            label: 'Milestone (optional)',
            hint: 'First walk, gotcha day, 1st birthday',
          ),
          ModuleDateField(
            label: 'Date taken',
            value: _takenAt,
            onChanged: (value) => setState(() => _takenAt = value ?? _takenAt),
          ),
          ModuleSaveBar(
            saveLabel: 'Add photo',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}

/// Opens a bottom-sheet form to create or edit a global [SavedFilterRecord].
Future<void> showSavedFilterForm(
  BuildContext context, {
  SavedFilterRecord? existing,
  required List<SavedFilterRecord> existingFilters,
}) {
  return showModuleSheet<void>(
    context,
    title: existing == null ? 'New saved filter' : 'Edit saved filter',
    builder: (_) => _SavedFilterForm(
      existing: existing,
      existingFilters: existingFilters,
    ),
  );
}

class _SavedFilterForm extends StatefulWidget {
  const _SavedFilterForm({
    this.existing,
    required this.existingFilters,
  });

  final SavedFilterRecord? existing;
  final List<SavedFilterRecord> existingFilters;

  @override
  State<_SavedFilterForm> createState() => _SavedFilterFormState();
}

class _SavedFilterFormState extends State<_SavedFilterForm> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController =
      TextEditingController(text: widget.existing?.name ?? '');
  late final _queryController =
      TextEditingController(text: widget.existing?.query ?? '');
  late PetSpecies? _species = widget.existing?.species;
  late PetSortOption _sort =
      SavedFilterLogic.parseSortKey(widget.existing?.sortKey);
  late bool _onlyOverdue = widget.existing?.onlyOverdue ?? false;
  late bool _includeArchived = widget.existing?.includeArchived ?? false;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _queryController.dispose();
    super.dispose();
  }

  String _sortKeyFor(PetSortOption sort) {
    switch (sort) {
      case PetSortOption.name:
        return 'name';
      case PetSortOption.nextDue:
        return 'nextDue';
      case PetSortOption.recentlyAdded:
        return 'recentlyAdded';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final controller = PawLogScope.of(context);
    final now = DateTime.now();
    final record = SavedFilterRecord(
      id: widget.existing?.id ?? 0,
      name: _nameController.text.trim(),
      query: _queryController.text.trim(),
      species: _species,
      sortKey: _sortKeyFor(_sort),
      onlyOverdue: _onlyOverdue,
      includeArchived: _includeArchived,
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      if (widget.existing == null) {
        await controller.createSavedFilter(record);
      } else {
        await controller.updateSavedFilter(record);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the filter.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleTextField(
            controller: _nameController,
            label: 'Filter name',
            hint: 'Overdue dogs',
            validator: (value) {
              final error = SavedFilterLogic.validateName(value);
              if (error != null) return error;
              if (SavedFilterLogic.isNameTaken(
                value ?? '',
                widget.existingFilters,
                excludeId: widget.existing?.id,
              )) {
                return 'A filter with this name already exists.';
              }
              return null;
            },
          ),
          ModuleTextField(
            controller: _queryController,
            label: 'Search query (optional)',
            hint: 'Name, breed, microchip, or notes',
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: DropdownButtonFormField<PetSpecies?>(
              initialValue: _species,
              decoration: const InputDecoration(
                labelText: 'Species',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<PetSpecies?>(
                  value: null,
                  child: Text('Any'),
                ),
                for (final species in PetSpecies.values)
                  DropdownMenuItem<PetSpecies?>(
                    value: species,
                    child: Text(species.label),
                  ),
              ],
              onChanged: (next) => setState(() => _species = next),
            ),
          ),
          ModuleDropdown<PetSortOption>(
            label: 'Sort by',
            value: _sort,
            items: PetSortOption.values,
            labelOf: (option) => option.label,
            onChanged: (next) => setState(() => _sort = next),
          ),
          Material(
            color: Colors.transparent,
            child: Column(
              children: [
                ModuleSwitchTile(
                  title: 'Only overdue',
                  subtitle: 'Show only pets with overdue care tasks',
                  value: _onlyOverdue,
                  onChanged: (next) => setState(() => _onlyOverdue = next),
                ),
                ModuleSwitchTile(
                  title: 'Include archived',
                  subtitle: 'Match archived pet profiles',
                  value: _includeArchived,
                  onChanged: (next) => setState(() => _includeArchived = next),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          ModuleSaveBar(
            saveLabel: widget.existing == null ? 'Save filter' : 'Update filter',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}
