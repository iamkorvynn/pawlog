import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/pawlog_repository.dart';
import '../domain/logic/date_utils.dart';
import '../domain/logic/validators.dart';
import '../domain/models/pet_records.dart';
import '../domain/models/pet_sex.dart';
import '../domain/models/species.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/paw_icons.dart';
import '../widgets/pet_photo.dart';
import '../widgets/phosphor_shim.dart';
import 'form_sheets.dart';

/// Full-screen form for adding or editing a pet profile with inline validation.
class AddEditPetScreen extends StatefulWidget {
  const AddEditPetScreen({super.key, this.existing});

  final PetRecord? existing;

  @override
  State<AddEditPetScreen> createState() => _AddEditPetScreenState();
}

class _AddEditPetScreenState extends State<AddEditPetScreen> {
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _weightController = TextEditingController();
  final _targetWeightController = TextEditingController();
  final _microchipController = TextEditingController();
  final _notesController = TextEditingController();

  late PetSpecies _species;
  late PetSex _sex;
  DateTime? _dateOfBirth;
  String? _photoPath;

  String? _nameError;
  String? _breedError;
  String? _weightError;
  String? _targetWeightError;
  String? _microchipError;
  String? _dobError;
  String? _notesError;

  int _shakeCount = 0;
  bool _saving = false;
  bool _weightInitialized = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _species = e?.species ?? PetSpecies.dog;
    _sex = e?.sex ?? PetSex.unknown;
    _dateOfBirth = e?.dateOfBirth;
    _photoPath = e?.photoPath;
    _nameController.text = e?.name ?? '';
    _breedController.text = e?.breed ?? '';
    _microchipController.text = e?.microchip ?? '';
    _notesController.text = e?.notes ?? '';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_weightInitialized) {
      _weightInitialized = true;
      final unit = PawLogScope.of(context).weightUnit;
      final weightKg = widget.existing?.weightKg;
      if (weightKg != null) {
        _weightController.text = unit.format(weightKg, includeUnit: false);
      }
      final targetKg = widget.existing?.targetWeightKg;
      if (targetKg != null) {
        _targetWeightController.text =
            unit.format(targetKg, includeUnit: false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _weightController.dispose();
    _targetWeightController.dispose();
    _microchipController.dispose();
    _notesController.dispose();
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
        setState(() => _photoPath = image.path);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open photo library on this device.'),
        ),
      );
    }
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? now,
      firstDate: DateTime(1970),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _dateOfBirth = PawDateUtils.dateOnly(picked);
        _dobError = PawValidators.dateOfBirth(_dateOfBirth, now: now);
      });
    }
  }

  Future<void> _save() async {
    final controller = PawLogScope.of(context);
    final unit = controller.weightUnit;

    final nameErr = PawValidators.petName(_nameController.text);
    final breedErr = PawValidators.breed(_breedController.text);
    final weightErr =
        PawValidators.optionalWeight(_weightController.text, unit);
    final targetWeightErr =
        PawValidators.optionalWeight(_targetWeightController.text, unit);
    final chipErr = PawValidators.microchip(_microchipController.text);
    final dobErr = PawValidators.dateOfBirth(_dateOfBirth, now: controller.now);
    final notesErr = PawValidators.notes(_notesController.text);

    setState(() {
      _nameError = nameErr;
      _breedError = breedErr;
      _weightError = weightErr;
      _targetWeightError = targetWeightErr;
      _microchipError = chipErr;
      _dobError = dobErr;
      _notesError = notesErr;
    });

    if ([nameErr, breedErr, weightErr, targetWeightErr, chipErr, dobErr, notesErr]
        .any((e) => e != null)) {
      setState(() => _shakeCount += 1);
      return;
    }

    setState(() => _saving = true);
    final draft = PetDraft(
      name: _nameController.text,
      species: _species,
      breed: _breedController.text,
      sex: _sex,
      dateOfBirth: _dateOfBirth,
      weightKg: parseOptionalWeightKg(_weightController.text, unit),
      targetWeightKg:
          parseOptionalWeightKg(_targetWeightController.text, unit),
      microchip: _microchipController.text,
      photoPath: _photoPath,
      notes: _notesController.text,
      isArchived: widget.existing?.isArchived ?? false,
    );

    if (widget.existing == null) {
      final id = await controller.createPet(draft);
      if (!mounted) return;
      Navigator.of(context).pop(id);
    } else {
      await controller.updatePet(widget.existing!.id, draft);
      if (!mounted) return;
      Navigator.of(context).pop(widget.existing!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final unit = PawLogScope.of(context).weightUnit;
    final textTheme = Theme.of(context).textTheme;
    final isEditing = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit pet' : 'Add pet'),
        leading: IconButton(
          tooltip: 'Close',
          icon: const PhosphorIcon(PhosphorIconsRegular.x, size: 22),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: ShakingField(
            triggerCount: _shakeCount,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      PetAvatar(
                        species: _species,
                        photoPath: _photoPath,
                        size: 96,
                      ),
                      Material(
                        color: PawColors.navy,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: _pickPhoto,
                          customBorder: const CircleBorder(),
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: PhosphorIcon(
                              PhosphorIconsRegular.camera,
                              size: 18,
                              color: PawColors.cream,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_photoPath != null)
                  Center(
                    child: TextButton(
                      onPressed: () => setState(() => _photoPath = null),
                      child: const Text('Remove photo'),
                    ),
                  ),
                const SizedBox(height: 18),
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Pet name *',
                    errorText: _nameError,
                  ),
                  onChanged: (_) {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                ),
                const SizedBox(height: 16),
                Text('Species', style: textTheme.labelMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: PetSpecies.values.map((s) {
                    final selected = s == _species;
                    return ChoiceChip(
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
                      onSelected: (_) => setState(() => _species = s),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _breedController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Breed (optional)',
                    errorText: _breedError,
                  ),
                  onChanged: (_) {
                    if (_breedError != null) setState(() => _breedError = null);
                  },
                ),
                const SizedBox(height: 16),
                Text('Sex', style: textTheme.labelMedium),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<PetSex>(
                    segments: PetSex.values
                        .map((s) => ButtonSegment(value: s, label: Text(s.label)))
                        .toList(),
                    selected: {_sex},
                    onSelectionChanged: (s) => setState(() => _sex = s.first),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _pickDob,
                        borderRadius: BorderRadius.circular(14),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Date of birth',
                            errorText: _dobError,
                            suffixIcon: _dateOfBirth == null
                                ? const Center(
                                    widthFactor: 1,
                                    child: PhosphorIcon(
                                      PhosphorIconsRegular.cake,
                                      size: 18,
                                    ),
                                  )
                                : IconButton(
                                    icon: const PhosphorIcon(
                                      PhosphorIconsRegular.x,
                                      size: 16,
                                    ),
                                    onPressed: () => setState(() {
                                      _dateOfBirth = null;
                                      _dobError = null;
                                    }),
                                  ),
                          ),
                          child: Text(
                            _dateOfBirth == null
                                ? 'Optional'
                                : PawDateUtils.formatShortDate(_dateOfBirth!),
                            style: textTheme.bodyLarge,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _weightController,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Weight (${unit.symbol})',
                          errorText: _weightError,
                        ),
                        onChanged: (_) {
                          if (_weightError != null) {
                            setState(() => _weightError = null);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _targetWeightController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Target weight (${unit.symbol}, optional)',
                    errorText: _targetWeightError,
                  ),
                  onChanged: (_) {
                    if (_targetWeightError != null) {
                      setState(() => _targetWeightError = null);
                    }
                  },
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _microchipController,
                  decoration: InputDecoration(
                    labelText: 'Microchip ID (optional)',
                    errorText: _microchipError,
                  ),
                  onChanged: (_) {
                    if (_microchipError != null) {
                      setState(() => _microchipError = null);
                    }
                  },
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Notes (optional)',
                    errorText: _notesError,
                  ),
                  onChanged: (_) {
                    if (_notesError != null) setState(() => _notesError = null);
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const PhosphorIcon(PhosphorIconsBold.check, size: 18),
                    label: Text(isEditing ? 'Save changes' : 'Save pet'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
