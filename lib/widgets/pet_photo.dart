import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../domain/models/species.dart';
import '../theme/pawlog_colors.dart';
import 'paw_icons.dart';
import 'phosphor_shim.dart';

/// Displays a pet's stored photo file with a graceful Apricot species avatar
/// fallback if no photo is set or the file no longer exists on disk.
class PetAvatar extends StatelessWidget {
  const PetAvatar({
    super.key,
    required this.species,
    this.photoPath,
    this.size = 52,
    this.heroTag,
  });

  final PetSpecies species;
  final String? photoPath;
  final double size;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final path = photoPath?.trim();
    final hasFile = path != null && path.isNotEmpty && File(path).existsSync();

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? PawColors.darkApricotSoft : PawColors.apricot,
        border: Border.all(
          color: isDark ? PawColors.darkOutline : PawColors.navyOutline8,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasFile
          ? Image.file(
              File(path),
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _fallback(isDark),
            )
          : _fallback(isDark),
    );

    if (heroTag == null) return avatar;
    return Hero(tag: heroTag!, child: avatar);
  }

  Widget _fallback(bool isDark) {
    return Center(
      child: PhosphorIcon(
        PawIcons.species(species, duotone: true),
        size: size * 0.54,
        color: isDark ? PawColors.apricot : PawColors.navy,
      ),
    );
  }
}
