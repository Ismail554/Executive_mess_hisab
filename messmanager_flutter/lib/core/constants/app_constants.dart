import 'package:material_ui/material_ui.dart';

/// Application-wide non-sensitive defaults for Executive Mess Hisab V4.
abstract final class AppConstants {
  static const String defaultAppName = 'Executive Mess Hisab';
  static const String defaultCurrency = 'BDT';
  static const String defaultTimeZone = 'Asia/Dhaka';

  /// Integer scaling factor for meal weights (e.g., 50 = 0.5 meal, 100 = 1.0 meal).
  static const int mealWeightScale = 100;
  static const int defaultPageSize = 20;

  static const Locale enLocale = Locale('en');
  static const Locale bnLocale = Locale('bn');
  static const List<Locale> supportedLocales = <Locale>[enLocale, bnLocale];
}
