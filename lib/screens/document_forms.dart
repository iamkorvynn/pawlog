import 'package:material_ui/material_ui.dart';

import '../domain/logic/document_validators.dart';
import '../domain/models/pet_document.dart';
import '../domain/models/pet_records.dart';
import '../state/pawlog_controller.dart';
import '../widgets/module_forms.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';

/// Opens a bottom-sheet form to create or edit a [PetDocumentRecord] for [pet].
Future<void> showPetDocumentForm(
  BuildContext context, {
  required PetRecord pet,
  PetDocumentRecord? existing,
}) {
  return showModuleSheet<void>(
    context,
    title: existing == null ? 'Add document' : 'Edit document',
    builder: (_) => _PetDocumentForm(pet: pet, existing: existing),
  );
}

class _PetDocumentForm extends StatefulWidget {
  const _PetDocumentForm({required this.pet, this.existing});

  final PetRecord pet;
  final PetDocumentRecord? existing;

  @override
  State<_PetDocumentForm> createState() => _PetDocumentFormState();
}

class _PetDocumentFormState extends State<_PetDocumentForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title ?? '');
  late final _reference = TextEditingController(
    text: widget.existing?.referenceNumber ?? '',
  );
  late final _issuer = TextEditingController(
    text: widget.existing?.issuer ?? '',
  );
  late final _notes = TextEditingController(
    text: widget.existing?.notes ?? '',
  );
  late DocumentCategory _category =
      widget.existing?.category ?? DocumentCategory.vaccinationCertificate;
  late DateTime? _issuedAt = widget.existing?.issuedAt;
  late DateTime? _expiresAt = widget.existing?.expiresAt;
  String? _dateError;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _reference.dispose();
    _issuer.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? _nullIfBlank(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _save() async {
    final formValid = _formKey.currentState!.validate();
    final dateError = DocumentValidators.validateDates(_issuedAt, _expiresAt);
    setState(() => _dateError = dateError);
    if (!formValid || dateError != null) return;

    setState(() => _saving = true);
    final controller = PawLogScope.of(context);
    final now = controller.now;
    final existing = widget.existing;
    final record = PetDocumentRecord(
      id: existing?.id ?? 0,
      petId: widget.pet.id,
      title: _title.text.trim(),
      category: _category,
      issuedAt: _issuedAt,
      expiresAt: _expiresAt,
      referenceNumber: _nullIfBlank(_reference.text),
      issuer: _nullIfBlank(_issuer.text),
      filePath: existing?.filePath,
      notes: _nullIfBlank(_notes.text),
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      if (existing == null) {
        await controller.createPetDocument(record);
      } else {
        await controller.updatePetDocument(record);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showModuleSnack(context, 'Could not save the document.');
      }
    }
  }

  Widget _buildOptionalDateRow({
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime?> onChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ModuleDateField(
            label: label,
            value: value,
            allowClear: true,
            onChanged: (next) {
              setState(() {
                onChanged(next);
                _dateError =
                    DocumentValidators.validateDates(_issuedAt, _expiresAt);
              });
            },
          ),
        ),
        if (value != null) ...[
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Clear $label',
            onPressed: () {
              setState(() {
                onChanged(null);
                _dateError =
                    DocumentValidators.validateDates(_issuedAt, _expiresAt);
              });
            },
            icon: const PhosphorIcon(PhosphorIconsRegular.x, size: 18),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleTextField(
            controller: _title,
            label: 'Document title',
            hint: 'e.g. Rabies vaccination certificate',
            validator: DocumentValidators.validateTitle,
          ),
          ModuleDropdown<DocumentCategory>(
            label: 'Category',
            value: _category,
            items: DocumentCategory.values,
            labelOf: (category) => category.label,
            onChanged: (category) => setState(() => _category = category),
          ),
          _buildOptionalDateRow(
            label: 'Issued date (optional)',
            value: _issuedAt,
            onChanged: (next) => _issuedAt = next,
          ),
          _buildOptionalDateRow(
            label: 'Expiry date (optional)',
            value: _expiresAt,
            onChanged: (next) => _expiresAt = next,
          ),
          if (_dateError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _dateError!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.error,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ModuleTextField(
            controller: _reference,
            label: 'Reference number (optional)',
            hint: 'Policy, certificate, or chip ID',
            validator: DocumentValidators.validateReferenceNumber,
          ),
          ModuleTextField(
            controller: _issuer,
            label: 'Issuer (optional)',
            hint: 'Clinic, insurer, or authority',
            validator: DocumentValidators.validateIssuer,
          ),
          ModuleTextField(
            controller: _notes,
            label: 'Notes (optional)',
            maxLines: 2,
          ),
          ModuleSaveBar(
            saveLabel: widget.existing == null ? 'Add document' : 'Save changes',
            isSaving: _saving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}
