import 'package:material_ui/material_ui.dart';

/// Locked PawLog palette from DESIGN.md §2.
///
/// Contrast rules:
/// - Coral (#E76F51) and Apricot (#F2B880) are restricted to fills, icons
///   >=20dp, rings, charts, and large display type — never small text on light.
/// - Small text uses Ink, Deep Navy, Coral Deep, Sage Deep, or Clay.
abstract final class PawColors {
  // Core brand tokens
  static const Color navy = Color(0xFF1D3557);
  static const Color coral = Color(0xFFE76F51);
  static const Color coralDeep = Color(0xFFB94A2B);
  static const Color apricot = Color(0xFFF2B880);
  static const Color sand = Color(0xFFF4E9D8);
  static const Color sandDeep = Color(0xFFEADBC4);
  static const Color cream = Color(0xFFFFF8EE);
  static const Color ink = Color(0xFF22303C);
  static const Color inkMuted = Color(0xFF4F5E6B);
  static const Color sage = Color(0xFF588157);
  static const Color sageDeep = Color(0xFF3F6B3E);
  static const Color clay = Color(0xFF9C4221);

  // Subtle borders / washes
  static const Color navyOutline8 = Color(0x141D3557);
  static const Color navyOutline16 = Color(0x291D3557);
  static const Color apricotSoft = Color(0xFFFBE9D4);
  static const Color sageSoft = Color(0xFFE2ECE1);
  static const Color claySoft = Color(0xFFF8E5DD);
  static const Color coralSoft = Color(0xFFFBE6DF);

  // Dark theme tokens (Navy-tinted surfaces, Cream text, Apricot/Coral accents)
  static const Color darkBg = Color(0xFF0F1B2D);
  static const Color darkSurfaceLow = Color(0xFF15243A);
  static const Color darkSurface = Color(0xFF1A2D47);
  static const Color darkSurfaceHigh = Color(0xFF223958);
  static const Color darkSurfaceHighest = Color(0xFF2B466A);
  static const Color darkOnSurface = Color(0xFFFFF8EE);
  static const Color darkOnSurfaceMuted = Color(0xFFC5D0DE);
  static const Color darkOutline = Color(0xFF3C5578);
  static const Color darkOutlineVariant = Color(0xFF293F5E);
  static const Color darkCoralText = Color(0xFFF5A38C);
  static const Color darkSage = Color(0xFF8FB88D);
  static const Color darkClay = Color(0xFFF29C7E);
  static const Color darkClaySoft = Color(0xFF3E2219);
  static const Color darkSageSoft = Color(0xFF203622);
  static const Color darkApricotSoft = Color(0xFF3A3129);
}
