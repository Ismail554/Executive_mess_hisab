import 'package:material_ui/material_ui.dart';

/// Centralized color tokens for Executive Mess Hisab (light and dark surfaces).
abstract final class AppColors {
  // Brand & Meal Fund (Emerald)
  static const Color primary = Color(0xFF0F766E);
  static const Color primarySoft = Color(0xFFCCFBF1);
  static const Color primaryDarkContainer = Color(0xFF134E4A);

  // Housing Fund (Indigo)
  static const Color housing = Color(0xFF1D4ED8);
  static const Color housingSoft = Color(0xFFDBEAFE);
  static const Color housingDarkContainer = Color(0xFF1E3A8A);

  // Operational Gap / Provisional Accent (Amber)
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color warningDarkContainer = Color(0xFF78350F);

  // Discrepancy / Error (Crimson)
  static const Color error = Color(0xFFDC2626);
  static const Color errorSoft = Color(0xFFFEE2E2);
  static const Color errorDarkContainer = Color(0xFF7F1D1D);

  // Light Surfaces & Text
  static const Color lightScaffold = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightMuted = Color(0xFF475569);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightSkeletonBase = Color(0xFFE2E8F0);
  static const Color lightSkeletonHighlight = Color(0xFFF1F5F9);

  // Dark Surfaces & Text
  static const Color darkScaffold = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkText = Color(0xFFF8FAFC);
  static const Color darkMuted = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF1E293B);
  static const Color darkSkeletonBase = Color(0xFF1E293B);
  static const Color darkSkeletonHighlight = Color(0xFF334155);
}
