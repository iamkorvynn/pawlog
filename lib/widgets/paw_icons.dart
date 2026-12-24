import 'package:material_ui/material_ui.dart';

import '../domain/models/care_type.dart';
import '../domain/models/species.dart';
import '../theme/pawlog_colors.dart';
import 'phosphor_shim.dart';

/// Semantic mapping from PawLog domain enums to bundled Phosphor icons and
/// palette-locked accent colours.
abstract final class PawIcons {
  static PhosphorIconData species(PetSpecies species, {bool duotone = false}) {
    switch (species) {
      case PetSpecies.dog:
        return duotone ? PhosphorIconsDuotone.dog : PhosphorIconsRegular.dog;
      case PetSpecies.cat:
        return duotone ? PhosphorIconsDuotone.cat : PhosphorIconsRegular.cat;
      case PetSpecies.bird:
        return duotone ? PhosphorIconsDuotone.bird : PhosphorIconsRegular.bird;
      case PetSpecies.fish:
        return duotone ? PhosphorIconsDuotone.fish : PhosphorIconsRegular.fish;
      case PetSpecies.smallPet:
        return duotone
            ? PhosphorIconsDuotone.rabbit
            : PhosphorIconsRegular.rabbit;
      case PetSpecies.other:
        return duotone
            ? PhosphorIconsDuotone.pawPrint
            : PhosphorIconsRegular.pawPrint;
    }
  }

  static PhosphorIconData careType(CareType type, {bool duotone = false}) {
    switch (type) {
      case CareType.feeding:
        return duotone
            ? PhosphorIconsDuotone.bowlFood
            : PhosphorIconsRegular.bowlFood;
      case CareType.walk:
        return duotone
            ? PhosphorIconsDuotone.personSimpleWalk
            : PhosphorIconsRegular.personSimpleWalk;
      case CareType.grooming:
        return duotone
            ? PhosphorIconsDuotone.scissors
            : PhosphorIconsRegular.scissors;
      case CareType.medication:
        return duotone ? PhosphorIconsDuotone.pill : PhosphorIconsRegular.pill;
      case CareType.vet:
        return duotone
            ? PhosphorIconsDuotone.stethoscope
            : PhosphorIconsRegular.stethoscope;
      case CareType.vaccine:
        return duotone
            ? PhosphorIconsDuotone.syringe
            : PhosphorIconsRegular.syringe;
      case CareType.fleaTick:
        return duotone ? PhosphorIconsDuotone.bug : PhosphorIconsRegular.bug;
    }
  }

  /// Chart/icon fill accent per care type (never used as small text on light).
  static Color careColor(CareType type) {
    switch (type) {
      case CareType.feeding:
        return PawColors.coral;
      case CareType.walk:
        return PawColors.sage;
      case CareType.grooming:
        return PawColors.apricot;
      case CareType.medication:
        return PawColors.clay;
      case CareType.vet:
        return PawColors.navy;
      case CareType.vaccine:
        return PawColors.coralDeep;
      case CareType.fleaTick:
        return PawColors.sageDeep;
    }
  }

  /// Accessible foreground tint for icons placed inside tinted badges.
  static Color careForeground(CareType type, {required bool isDark}) {
    if (isDark) {
      switch (type) {
        case CareType.feeding:
        case CareType.vaccine:
          return PawColors.darkCoralText;
        case CareType.walk:
        case CareType.fleaTick:
          return PawColors.darkSage;
        case CareType.grooming:
        case CareType.vet:
          return PawColors.apricot;
        case CareType.medication:
          return PawColors.darkClay;
      }
    }
    switch (type) {
      case CareType.feeding:
      case CareType.vaccine:
        return PawColors.coralDeep;
      case CareType.walk:
      case CareType.fleaTick:
        return PawColors.sageDeep;
      case CareType.grooming:
      case CareType.vet:
        return PawColors.navy;
      case CareType.medication:
        return PawColors.clay;
    }
  }
}
