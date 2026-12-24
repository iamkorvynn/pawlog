import 'package:material_ui/material_ui.dart';

import 'pawlog_colors.dart';

/// Material 3 theme builder for PawLog using Bricolage Grotesque (display /
/// headlines) and Public Sans (body / UI), locked to DESIGN.md §2–§4.
abstract final class PawTheme {
  static const String displayFont = 'BricolageGrotesque';
  static const String bodyFont = 'PublicSans';

  static const double screenPadding = 20.0;
  static const double cardGap = 14.0;
  static const double sectionGap = 24.0;

  static const double radiusInput = 14.0;
  static const double radiusButton = 16.0;
  static const double radiusCard = 20.0;
  static const double radiusSheet = 28.0;

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static BoxDecoration cardDecoration(
    BuildContext context, {
    Color? color,
    double radius = radiusCard,
    Color? borderColor,
    bool elevated = true,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: color ?? scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ??
            (isDark ? PawColors.darkOutlineVariant : PawColors.navyOutline8),
        width: 1,
      ),
      boxShadow: elevated && !isDark
          ? const [
              BoxShadow(
                color: Color(0x0D1D3557),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ]
          : null,
    );
  }

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final colorScheme = isDark
        ? const ColorScheme.dark(
            primary: PawColors.apricot,
            onPrimary: PawColors.navy,
            primaryContainer: PawColors.darkSurfaceHigh,
            onPrimaryContainer: PawColors.cream,
            secondary: PawColors.darkSage,
            onSecondary: PawColors.navy,
            secondaryContainer: PawColors.darkSageSoft,
            onSecondaryContainer: PawColors.cream,
            tertiary: PawColors.coral,
            onTertiary: PawColors.navy,
            tertiaryContainer: PawColors.darkApricotSoft,
            onTertiaryContainer: PawColors.apricot,
            error: PawColors.darkClay,
            onError: Color(0xFF2B1107),
            errorContainer: PawColors.darkClaySoft,
            onErrorContainer: Color(0xFFFADAD0),
            surface: PawColors.darkBg,
            onSurface: PawColors.darkOnSurface,
            onSurfaceVariant: PawColors.darkOnSurfaceMuted,
            surfaceContainerLowest: Color(0xFF0A1422),
            surfaceContainerLow: PawColors.darkSurfaceLow,
            surfaceContainer: PawColors.darkSurface,
            surfaceContainerHigh: PawColors.darkSurfaceHigh,
            surfaceContainerHighest: PawColors.darkSurfaceHighest,
            outline: PawColors.darkOutline,
            outlineVariant: PawColors.darkOutlineVariant,
          )
        : const ColorScheme.light(
            primary: PawColors.navy,
            onPrimary: PawColors.cream,
            primaryContainer: PawColors.apricotSoft,
            onPrimaryContainer: PawColors.navy,
            secondary: PawColors.sageDeep,
            onSecondary: Colors.white,
            secondaryContainer: PawColors.sageSoft,
            onSecondaryContainer: PawColors.sageDeep,
            tertiary: PawColors.coralDeep,
            onTertiary: Colors.white,
            tertiaryContainer: PawColors.coralSoft,
            onTertiaryContainer: PawColors.coralDeep,
            error: PawColors.clay,
            onError: Colors.white,
            errorContainer: PawColors.claySoft,
            onErrorContainer: PawColors.clay,
            surface: PawColors.cream,
            onSurface: PawColors.ink,
            onSurfaceVariant: PawColors.inkMuted,
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: Color(0xFFFBF2E6),
            surfaceContainer: PawColors.sand,
            surfaceContainerHigh: PawColors.sandDeep,
            surfaceContainerHighest: Color(0xFFE0CFB5),
            outline: PawColors.navyOutline16,
            outlineVariant: PawColors.navyOutline8,
          );

    final textColor = colorScheme.onSurface;
    final mutedColor = colorScheme.onSurfaceVariant;

    final textTheme = TextTheme(
      displayLarge: TextStyle(
        fontFamily: displayFont,
        fontSize: 36,
        height: 42 / 36,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: textColor,
      ),
      displayMedium: TextStyle(
        fontFamily: displayFont,
        fontSize: 32,
        height: 40 / 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: textColor,
      ),
      headlineMedium: TextStyle(
        fontFamily: displayFont,
        fontSize: 24,
        height: 32 / 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: textColor,
      ),
      headlineSmall: TextStyle(
        fontFamily: displayFont,
        fontSize: 21,
        height: 28 / 21,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleLarge: TextStyle(
        fontFamily: bodyFont,
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleSmall: TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFont,
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w400,
        color: textColor,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        color: textColor,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        color: mutedColor,
      ),
      labelLarge: TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: mutedColor,
      ),
      labelSmall: TextStyle(
        fontFamily: bodyFont,
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.65,
        color: mutedColor,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      fontFamily: bodyFont,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          backgroundColor: isDark ? PawColors.apricot : PawColors.navy,
          foregroundColor: isDark ? PawColors.navy : PawColors.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusButton),
          ),
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: colorScheme.outline),
          foregroundColor: colorScheme.onSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusButton),
          ),
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 44),
          foregroundColor: isDark ? PawColors.apricot : PawColors.coralDeep,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusButton),
          ),
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark ? PawColors.coral : PawColors.navy,
        foregroundColor: isDark ? PawColors.navy : PawColors.cream,
        elevation: 3,
        focusElevation: 4,
        hoverElevation: 4,
        highlightElevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        extendedTextStyle: const TextStyle(
          fontFamily: bodyFont,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        indicatorColor: isDark ? PawColors.darkSurfaceHighest : PawColors.apricot,
        height: 76,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: bodyFont,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? (isDark ? PawColors.apricot : PawColors.navy)
                : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected
                ? (isDark ? PawColors.apricot : PawColors.navy)
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? PawColors.darkSurfaceLow : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: BorderSide(color: colorScheme.error, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: BorderSide(color: colorScheme.error, width: 1.8),
        ),
        errorStyle: TextStyle(
          fontFamily: bodyFont,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: colorScheme.error,
        ),
        labelStyle: TextStyle(
          fontFamily: bodyFont,
          fontSize: 14,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        selectedColor: isDark ? PawColors.apricot : PawColors.navy,
        checkmarkColor: isDark ? PawColors.navy : PawColors.cream,
        labelStyle: TextStyle(
          fontFamily: bodyFont,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: bodyFont,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isDark ? PawColors.navy : PawColors.cream,
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return isDark ? PawColors.apricot : PawColors.navy;
            }
            return colorScheme.surfaceContainerLow;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return isDark ? PawColors.navy : PawColors.cream;
            }
            return colorScheme.onSurface;
          }),
          side: WidgetStatePropertyAll(
            BorderSide(color: colorScheme.outline),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: bodyFont,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? PawColors.navy : PawColors.cream;
          }
          return colorScheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? PawColors.apricot : PawColors.navy;
          }
          return colorScheme.surfaceContainerHighest;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? PawColors.darkSurfaceHighest : PawColors.navy,
        contentTextStyle: const TextStyle(
          fontFamily: bodyFont,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: PawColors.cream,
        ),
        actionTextColor: PawColors.apricot,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radiusSheet)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
