import 'package:material_ui/material_ui.dart';

/// Flutter 3.50-compatible Phosphor icon descriptor that composes `IconData`
/// instead of extending the now-`final` `IconData` class.
class PhosphorIconData {
  const PhosphorIconData(this.primary, {this.secondary});

  final IconData primary;
  final IconData? secondary;

  bool get isDuotone => secondary != null;
}

/// Renders a Phosphor icon (including two-layer duotone icons) using the
/// bundled MIT-licensed Phosphor TTF fonts.
class PhosphorIcon extends StatelessWidget {
  const PhosphorIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.duotoneSecondaryColor,
    this.duotoneSecondaryOpacity = 0.25,
    this.semanticLabel,
  });

  final PhosphorIconData icon;
  final double? size;
  final Color? color;
  final Color? duotoneSecondaryColor;
  final double duotoneSecondaryOpacity;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final resolvedSize = size ?? iconTheme.size ?? 24.0;
    final resolvedColor = color ?? iconTheme.color;

    if (!icon.isDuotone) {
      return Icon(
        icon.primary,
        size: resolvedSize,
        color: resolvedColor,
        semanticLabel: semanticLabel,
      );
    }

    final secondaryBase = duotoneSecondaryColor ?? resolvedColor;
    final secondaryColor = secondaryBase?.withValues(
      alpha: duotoneSecondaryOpacity,
    );

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          width: resolvedSize,
          height: resolvedSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                icon.secondary!,
                size: resolvedSize,
                color: secondaryColor,
              ),
              Icon(
                icon.primary,
                size: resolvedSize,
                color: resolvedColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Regular-weight Phosphor icons (MIT License, exact codepoints verified against
/// bundled `assets/fonts/Phosphor.ttf`).
abstract final class PhosphorIconsRegular {
  static const _family = 'PhosphorRegular';

  static const archive = PhosphorIconData(IconData(0xe00c, fontFamily: _family));
  static const arrowCounterClockwise = PhosphorIconData(IconData(0xe038, fontFamily: _family));
  static const arrowLeft = PhosphorIconData(IconData(0xe058, fontFamily: _family));
  static const arrowRight = PhosphorIconData(IconData(0xe06c, fontFamily: _family));
  static const bell = PhosphorIconData(IconData(0xe0ce, fontFamily: _family));
  static const bird = PhosphorIconData(IconData(0xe72c, fontFamily: _family));
  static const bone = PhosphorIconData(IconData(0xe7f2, fontFamily: _family));
  static const bowlFood = PhosphorIconData(IconData(0xeaa4, fontFamily: _family));
  static const boxArrowUp = PhosphorIconData(IconData(0xee54, fontFamily: _family));
  static const bug = PhosphorIconData(IconData(0xe5f4, fontFamily: _family));
  static const cake = PhosphorIconData(IconData(0xe780, fontFamily: _family));
  static const calendarBlank = PhosphorIconData(IconData(0xe10a, fontFamily: _family));
  static const calendarCheck = PhosphorIconData(IconData(0xe712, fontFamily: _family));
  static const calendarPlus = PhosphorIconData(IconData(0xe714, fontFamily: _family));
  static const camera = PhosphorIconData(IconData(0xe10e, fontFamily: _family));
  static const caretDown = PhosphorIconData(IconData(0xe136, fontFamily: _family));
  static const caretRight = PhosphorIconData(IconData(0xe13a, fontFamily: _family));
  static const caretUp = PhosphorIconData(IconData(0xe13c, fontFamily: _family));
  static const cat = PhosphorIconData(IconData(0xe748, fontFamily: _family));
  static const chartBar = PhosphorIconData(IconData(0xe150, fontFamily: _family));
  static const chartLineUp = PhosphorIconData(IconData(0xe156, fontFamily: _family));
  static const check = PhosphorIconData(IconData(0xe182, fontFamily: _family));
  static const checkCircle = PhosphorIconData(IconData(0xe184, fontFamily: _family));
  static const clipboardText = PhosphorIconData(IconData(0xe198, fontFamily: _family));
  static const clock = PhosphorIconData(IconData(0xe19a, fontFamily: _family));
  static const clockCounterClockwise = PhosphorIconData(IconData(0xe1a0, fontFamily: _family));
  static const copy = PhosphorIconData(IconData(0xe1ca, fontFamily: _family));
  static const cpu = PhosphorIconData(IconData(0xe610, fontFamily: _family));
  static const dog = PhosphorIconData(IconData(0xe74a, fontFamily: _family));
  static const dotsThreeVertical = PhosphorIconData(IconData(0xe208, fontFamily: _family));
  static const downloadSimple = PhosphorIconData(IconData(0xe20c, fontFamily: _family));
  static const export = PhosphorIconData(IconData(0xeaf0, fontFamily: _family));
  static const fileText = PhosphorIconData(IconData(0xe23a, fontFamily: _family));
  static const fire = PhosphorIconData(IconData(0xe242, fontFamily: _family));
  static const firstAidKit = PhosphorIconData(IconData(0xe570, fontFamily: _family));
  static const fish = PhosphorIconData(IconData(0xe728, fontFamily: _family));
  static const funnel = PhosphorIconData(IconData(0xe266, fontFamily: _family));
  static const gear = PhosphorIconData(IconData(0xe270, fontFamily: _family));
  static const heart = PhosphorIconData(IconData(0xe2a8, fontFamily: _family));
  static const heartbeat = PhosphorIconData(IconData(0xe2ac, fontFamily: _family));
  static const hospital = PhosphorIconData(IconData(0xe844, fontFamily: _family));
  static const house = PhosphorIconData(IconData(0xe2c2, fontFamily: _family));
  static const identificationCard = PhosphorIconData(IconData(0xe2c8, fontFamily: _family));
  static const image = PhosphorIconData(IconData(0xe2ca, fontFamily: _family));
  static const info = PhosphorIconData(IconData(0xe2ce, fontFamily: _family));
  static const list = PhosphorIconData(IconData(0xe2f0, fontFamily: _family));
  static const magnifyingGlass = PhosphorIconData(IconData(0xe30c, fontFamily: _family));
  static const minus = PhosphorIconData(IconData(0xe32a, fontFamily: _family));
  static const moon = PhosphorIconData(IconData(0xe330, fontFamily: _family));
  static const notePencil = PhosphorIconData(IconData(0xe34c, fontFamily: _family));
  static const pawPrint = PhosphorIconData(IconData(0xe648, fontFamily: _family));
  static const pencilSimple = PhosphorIconData(IconData(0xe3b4, fontFamily: _family));
  static const personSimpleWalk = PhosphorIconData(IconData(0xe73a, fontFamily: _family));
  static const pill = PhosphorIconData(IconData(0xe700, fontFamily: _family));
  static const plus = PhosphorIconData(IconData(0xe3d4, fontFamily: _family));
  static const rabbit = PhosphorIconData(IconData(0xeac2, fontFamily: _family));
  static const scales = PhosphorIconData(IconData(0xe750, fontFamily: _family));
  static const scissors = PhosphorIconData(IconData(0xeae0, fontFamily: _family));
  static const shieldCheck = PhosphorIconData(IconData(0xe40c, fontFamily: _family));
  static const skipForward = PhosphorIconData(IconData(0xe5a6, fontFamily: _family));
  static const slidersHorizontal = PhosphorIconData(IconData(0xe434, fontFamily: _family));
  static const sortAscending = PhosphorIconData(IconData(0xe444, fontFamily: _family));
  static const sparkle = PhosphorIconData(IconData(0xe6a2, fontFamily: _family));
  static const stethoscope = PhosphorIconData(IconData(0xe7ea, fontFamily: _family));
  static const sun = PhosphorIconData(IconData(0xe472, fontFamily: _family));
  static const syringe = PhosphorIconData(IconData(0xe968, fontFamily: _family));
  static const trash = PhosphorIconData(IconData(0xe4a6, fontFamily: _family));
  static const trendDown = PhosphorIconData(IconData(0xe4ac, fontFamily: _family));
  static const trendUp = PhosphorIconData(IconData(0xe4ae, fontFamily: _family));
  static const trophy = PhosphorIconData(IconData(0xe67e, fontFamily: _family));
  static const uploadSimple = PhosphorIconData(IconData(0xe4c0, fontFamily: _family));
  static const warningCircle = PhosphorIconData(IconData(0xe4e2, fontFamily: _family));
  static const x = PhosphorIconData(IconData(0xe4f6, fontFamily: _family));
}

/// Fill-weight Phosphor icons (MIT License).
abstract final class PhosphorIconsFill {
  static const _family = 'PhosphorFill';

  static const bird = PhosphorIconData(IconData(0xe72c, fontFamily: _family));
  static const bowlFood = PhosphorIconData(IconData(0xeaa4, fontFamily: _family));
  static const bug = PhosphorIconData(IconData(0xe5f4, fontFamily: _family));
  static const calendarCheck = PhosphorIconData(IconData(0xe712, fontFamily: _family));
  static const cat = PhosphorIconData(IconData(0xe748, fontFamily: _family));
  static const chartBar = PhosphorIconData(IconData(0xe150, fontFamily: _family));
  static const checkCircle = PhosphorIconData(IconData(0xe184, fontFamily: _family));
  static const clockCounterClockwise = PhosphorIconData(IconData(0xe1a0, fontFamily: _family));
  static const dog = PhosphorIconData(IconData(0xe74a, fontFamily: _family));
  static const fire = PhosphorIconData(IconData(0xe242, fontFamily: _family));
  static const fish = PhosphorIconData(IconData(0xe728, fontFamily: _family));
  static const gear = PhosphorIconData(IconData(0xe270, fontFamily: _family));
  static const house = PhosphorIconData(IconData(0xe2c2, fontFamily: _family));
  static const pawPrint = PhosphorIconData(IconData(0xe648, fontFamily: _family));
  static const personSimpleWalk = PhosphorIconData(IconData(0xe73a, fontFamily: _family));
  static const pill = PhosphorIconData(IconData(0xe700, fontFamily: _family));
  static const rabbit = PhosphorIconData(IconData(0xeac2, fontFamily: _family));
  static const scissors = PhosphorIconData(IconData(0xeae0, fontFamily: _family));
  static const stethoscope = PhosphorIconData(IconData(0xe7ea, fontFamily: _family));
  static const syringe = PhosphorIconData(IconData(0xe968, fontFamily: _family));
  static const warningCircle = PhosphorIconData(IconData(0xe4e2, fontFamily: _family));
}

/// Bold-weight Phosphor icons (MIT License).
abstract final class PhosphorIconsBold {
  static const _family = 'PhosphorBold';

  static const check = PhosphorIconData(IconData(0xe182, fontFamily: _family));
  static const plus = PhosphorIconData(IconData(0xe3d4, fontFamily: _family));
  static const x = PhosphorIconData(IconData(0xe4f6, fontFamily: _family));
  static const arrowRight = PhosphorIconData(IconData(0xe06c, fontFamily: _family));
  static const pawPrint = PhosphorIconData(IconData(0xe648, fontFamily: _family));
}

/// Duotone-weight Phosphor icons (MIT License).
abstract final class PhosphorIconsDuotone {
  static const _family = 'PhosphorDuotone';

  static const bell = PhosphorIconData(
    IconData(0xe0ce, fontFamily: _family),
    secondary: IconData(0xe0cf, fontFamily: _family),
  );
  static const bellSlash = PhosphorIconData(
    IconData(0xe0d4, fontFamily: _family),
    secondary: IconData(0xe0d5, fontFamily: _family),
  );
  static const bird = PhosphorIconData(
    IconData(0xe72c, fontFamily: _family),
    secondary: IconData(0xe72d, fontFamily: _family),
  );
  static const bowlFood = PhosphorIconData(
    IconData(0xeaa4, fontFamily: _family),
    secondary: IconData(0xeaa5, fontFamily: _family),
  );
  static const bug = PhosphorIconData(
    IconData(0xe5f4, fontFamily: _family),
    secondary: IconData(0xe5f5, fontFamily: _family),
  );
  static const calendarCheck = PhosphorIconData(
    IconData(0xe712, fontFamily: _family),
    secondary: IconData(0xe713, fontFamily: _family),
  );
  static const cat = PhosphorIconData(
    IconData(0xe748, fontFamily: _family),
    secondary: IconData(0xe749, fontFamily: _family),
  );
  static const chartBar = PhosphorIconData(
    IconData(0xe150, fontFamily: _family),
    secondary: IconData(0xe151, fontFamily: _family),
  );
  static const chartLineUp = PhosphorIconData(
    IconData(0xe156, fontFamily: _family),
    secondary: IconData(0xe157, fontFamily: _family),
  );
  static const checkCircle = PhosphorIconData(
    IconData(0xe184, fontFamily: _family),
    secondary: IconData(0xe185, fontFamily: _family),
  );
  static const clockCounterClockwise = PhosphorIconData(
    IconData(0xe1a0, fontFamily: _family),
    secondary: IconData(0xe1a1, fontFamily: _family),
  );
  static const dog = PhosphorIconData(
    IconData(0xe74a, fontFamily: _family),
    secondary: IconData(0xe74b, fontFamily: _family),
  );
  static const fire = PhosphorIconData(
    IconData(0xe242, fontFamily: _family),
    secondary: IconData(0xe243, fontFamily: _family),
  );
  static const firstAidKit = PhosphorIconData(
    IconData(0xe570, fontFamily: _family),
    secondary: IconData(0xe571, fontFamily: _family),
  );
  static const fish = PhosphorIconData(
    IconData(0xe728, fontFamily: _family),
    secondary: IconData(0xe729, fontFamily: _family),
  );
  static const hospital = PhosphorIconData(
    IconData(0xe844, fontFamily: _family),
    secondary: IconData(0xe845, fontFamily: _family),
  );
  static const pawPrint = PhosphorIconData(
    IconData(0xe648, fontFamily: _family),
    secondary: IconData(0xe649, fontFamily: _family),
  );
  static const personSimpleWalk = PhosphorIconData(
    IconData(0xe73a, fontFamily: _family),
    secondary: IconData(0xe73b, fontFamily: _family),
  );
  static const pill = PhosphorIconData(
    IconData(0xe700, fontFamily: _family),
    secondary: IconData(0xe701, fontFamily: _family),
  );
  static const rabbit = PhosphorIconData(
    IconData(0xeac2, fontFamily: _family),
    secondary: IconData(0xeac3, fontFamily: _family),
  );
  static const scales = PhosphorIconData(
    IconData(0xe750, fontFamily: _family),
    secondary: IconData(0xe751, fontFamily: _family),
  );
  static const scissors = PhosphorIconData(
    IconData(0xeae0, fontFamily: _family),
    secondary: IconData(0xeae1, fontFamily: _family),
  );
  static const shieldCheck = PhosphorIconData(
    IconData(0xe40c, fontFamily: _family),
    secondary: IconData(0xe40f, fontFamily: _family),
  );
  static const sparkle = PhosphorIconData(
    IconData(0xe6a2, fontFamily: _family),
    secondary: IconData(0xe6a3, fontFamily: _family),
  );
  static const stethoscope = PhosphorIconData(
    IconData(0xe7ea, fontFamily: _family),
    secondary: IconData(0xe7eb, fontFamily: _family),
  );
  static const syringe = PhosphorIconData(
    IconData(0xe968, fontFamily: _family),
    secondary: IconData(0xe969, fontFamily: _family),
  );
  static const trophy = PhosphorIconData(
    IconData(0xe67e, fontFamily: _family),
    secondary: IconData(0xe67f, fontFamily: _family),
  );
  static const warningCircle = PhosphorIconData(
    IconData(0xe4e2, fontFamily: _family),
    secondary: IconData(0xe4e3, fontFamily: _family),
  );
}
