import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/motion/page_routes.dart';
import 'app_colors.dart';
import 'app_dimensions.dart';

/// Material 3 light and dark theme factory with Bangla/English typography.
abstract final class AppTheme {
  static ThemeData light(Locale locale) {
    const scheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primarySoft,
      onPrimaryContainer: AppColors.lightText,
      secondary: AppColors.housing,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.housingSoft,
      onSecondaryContainer: AppColors.lightText,
      tertiary: AppColors.warning,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.warningSoft,
      onTertiaryContainer: AppColors.lightText,
      surface: AppColors.lightSurface,
      surfaceContainerHigh: AppColors.lightSkeletonHighlight,
      surfaceContainerHighest: AppColors.lightSkeletonBase,
      onSurface: AppColors.lightText,
      onSurfaceVariant: AppColors.lightMuted,
      outlineVariant: AppColors.lightBorder,
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: AppColors.errorSoft,
      inverseSurface: AppColors.lightText,
      onInverseSurface: Colors.white,
    );
    return _build(locale: locale, scheme: scheme, scaffoldColor: AppColors.lightScaffold);
  }

  static ThemeData dark(Locale locale) {
    const scheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primaryDarkContainer,
      onPrimaryContainer: AppColors.darkText,
      secondary: AppColors.housing,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.housingDarkContainer,
      onSecondaryContainer: AppColors.darkText,
      tertiary: AppColors.warning,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.warningDarkContainer,
      onTertiaryContainer: AppColors.darkText,
      surface: AppColors.darkSurface,
      surfaceContainerHigh: AppColors.darkSkeletonHighlight,
      surfaceContainerHighest: AppColors.darkSkeletonBase,
      onSurface: AppColors.darkText,
      onSurfaceVariant: AppColors.darkMuted,
      outlineVariant: AppColors.darkBorder,
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: AppColors.errorDarkContainer,
      inverseSurface: AppColors.darkText,
      onInverseSurface: AppColors.darkScaffold,
    );
    return _build(locale: locale, scheme: scheme, scaffoldColor: AppColors.darkScaffold);
  }

  static ThemeData _build({
    required Locale locale,
    required ColorScheme scheme,
    required Color scaffoldColor,
  }) {
    final textTheme = _buildTextTheme(locale, scheme.onSurface, scheme.onSurfaceVariant);
    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldColor,
      textTheme: textTheme,
      dividerColor: scheme.outlineVariant,
      pageTransitionsTheme: AppPageTransitions.theme(),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldColor,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd.r),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd.r),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd.r),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMd.r)),
      ),
    );
  }

  static TextTheme _buildTextTheme(Locale locale, Color primaryText, Color mutedText) {
    final isBangla = locale.languageCode == 'bn';
    TextStyle font(double size, FontWeight weight, Color color, double height) {
      final base = TextStyle(fontSize: size.sp, fontWeight: weight, color: color, height: height);
      return isBangla ? GoogleFonts.notoSansBengali(textStyle: base) : GoogleFonts.inter(textStyle: base);
    }

    return TextTheme(
      headlineSmall: font(22, FontWeight.w700, primaryText, 1.25),
      titleLarge: font(18, FontWeight.w700, primaryText, 1.3),
      titleMedium: font(15, FontWeight.w600, primaryText, 1.35),
      bodyLarge: font(15, FontWeight.w400, primaryText, 1.45),
      bodyMedium: font(13.5, FontWeight.w400, mutedText, 1.45),
      bodySmall: font(12, FontWeight.w400, mutedText, 1.35),
      labelLarge: font(13.5, FontWeight.w600, primaryText, 1.2),
      labelSmall: font(11, FontWeight.w600, mutedText, 1.2),
    );
  }
}
