import 'package:material_ui/material_ui.dart';

import '../domain/logic/document_reminders.dart';
import '../domain/logic/document_vault.dart';
import '../domain/models/pet_document.dart';
import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/module_widgets.dart';
import '../widgets/phosphor_shim.dart';
import '../widgets/stat_tile.dart';
import 'document_forms.dart';

/// Document vault screen showing core completeness, renewal alerts, search,
/// and CRUD actions for one pet's documents.
class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key, required this.petId});

  final int petId;

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  Color _statusColor(RenewalStatus status, {required bool isDark}) {
    switch (status) {
      case RenewalStatus.expired:
        return isDark ? PawColors.darkClay : PawColors.clay;
      case RenewalStatus.expiringSoon:
        return isDark ? PawColors.darkCoralText : PawColors.coralDeep;
      case RenewalStatus.valid:
        return isDark ? PawColors.darkSage : PawColors.sageDeep;
      case RenewalStatus.noExpiry:
        return isDark ? PawColors.darkOnSurfaceMuted : PawColors.inkMuted;
    }
  }

  String _documentSubtitle(PetDocumentRecord doc, DateTime now) {
    final parts = <String>[
      doc.category.label,
      DocumentReminders.renewalMessage(doc, now),
    ];
    final expiry = doc.expiresAt;
    if (expiry != null) {
      parts.add('Exp. ${moduleDateLabel(expiry)}');
    }
    final issuer = doc.issuer?.trim();
    if (issuer != null && issuer.isNotEmpty) {
      parts.add(issuer);
    }
    return parts.join(' · ');
  }

  Future<void> _deleteDocument(
    BuildContext context,
    PetDocumentRecord doc,
  ) async {
    final confirmed = await confirmModuleDelete(
      context,
      title: 'Delete document?',
      message: '“${doc.title}” will be removed from the vault. This cannot be '
          'undone.',
    );
    if (!confirmed || !context.mounted) return;
    await PawLogScope.of(context).deletePetDocument(doc.id);
    if (context.mounted) {
      showModuleSnack(context, 'Document deleted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PawLogScope.of(context);
    final pet = controller.petById(widget.petId);
    if (pet == null) {
      return const ModuleScaffold(
        title: 'Documents',
        body: ModuleEmpty(
          title: 'Pet not found',
          message: 'This pet may have been deleted.',
        ),
      );
    }

    final now = controller.now;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final docs = controller.petDocumentsForPet(widget.petId);
    final expiringSoonCount = DocumentVault.expiringSoon(docs, now).length;
    final expiredCount = DocumentVault.expired(docs, now).length;
    final completeness = DocumentVault.completeness(
      docs: docs,
      hasMicrochip: pet.microchip != null && pet.microchip!.trim().isNotEmpty,
    );
    final filtered = DocumentVault.search(docs, _query);
    final sorted = DocumentVault.sortForDisplay(filtered, now);

    final coreTotal = DocumentVault.coreCategories.length;
    final corePresent = completeness.presentCategories.length;
    final missingLabels = completeness.missingCategories
        .map((category) => category.label)
        .join(', ');

    return ModuleScaffold(
      title: 'Documents — ${pet.name}',
      fabLabel: 'Add document',
      onFab: () => showPetDocumentForm(context, pet: pet),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Total docs',
                  value: docs.length,
                  icon: PhosphorIconsRegular.fileText,
                  accentBg:
                      isDark ? PawColors.darkApricotSoft : PawColors.apricotSoft,
                  accentFg: isDark ? PawColors.apricot : PawColors.navy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Expiring soon',
                  value: expiringSoonCount,
                  icon: PhosphorIconsRegular.clock,
                  accentBg:
                      isDark ? PawColors.darkApricotSoft : PawColors.coralSoft,
                  accentFg:
                      isDark ? PawColors.darkCoralText : PawColors.coralDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Expired',
                  value: expiredCount,
                  icon: PhosphorIconsRegular.warningCircle,
                  accentBg: isDark ? PawColors.darkClaySoft : PawColors.claySoft,
                  accentFg: isDark ? PawColors.darkClay : PawColors.clay,
                  valueColor: expiredCount > 0
                      ? (isDark ? PawColors.darkClay : PawColors.clay)
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ModuleSection(
            title: 'Vault completeness',
            icon: PhosphorIconsRegular.shieldCheck,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ModuleProgress(
                  label: 'Core documents',
                  ratio: completeness.ratio,
                  valueText: '$corePresent / $coreTotal',
                ),
                const SizedBox(height: 10),
                Text(
                  completeness.missingCategories.isEmpty
                      ? 'All core documents are on file for ${pet.name}.'
                      : 'Missing: $missingLabels',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search title, issuer, reference, or category',
              prefixIcon: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: PhosphorIcon(
                  PhosphorIconsRegular.magnifyingGlass,
                  size: 20,
                ),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 44,
                minHeight: 44,
              ),
              suffixIcon: _query.trim().isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: _clearSearch,
                      icon: const PhosphorIcon(
                        PhosphorIconsRegular.x,
                        size: 18,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          if (docs.isEmpty)
            ModuleEmpty(
              title: 'No documents yet',
              message:
                  'Store ${pet.name}\'s vaccination certificates, insurance, '
                  'registration, and microchip records in one place.',
              actionLabel: 'Add document',
              onAction: () => showPetDocumentForm(context, pet: pet),
            )
          else if (sorted.isEmpty)
            ModuleEmpty(
              title: 'No matching documents',
              message: 'No documents match “${_query.trim()}”.',
              actionLabel: 'Clear search',
              onAction: _clearSearch,
            )
          else
            ModuleSection(
              title: 'Records (${sorted.length})',
              icon: PhosphorIconsRegular.fileText,
              index: 1,
              child: Column(
                children: [
                  for (var i = 0; i < sorted.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    Builder(
                      builder: (context) {
                        final doc = sorted[i];
                        final status = DocumentVault.renewalStatus(doc, now);
                        return ModuleEntryTile(
                          icon: PhosphorIconsRegular.fileText,
                          index: i,
                          title: doc.title,
                          subtitle: _documentSubtitle(doc, now),
                          pillLabel: status.label,
                          pillColor: _statusColor(status, isDark: isDark),
                          onTap: () => showPetDocumentForm(
                            context,
                            pet: pet,
                            existing: doc,
                          ),
                          onDelete: () => _deleteDocument(context, doc),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
