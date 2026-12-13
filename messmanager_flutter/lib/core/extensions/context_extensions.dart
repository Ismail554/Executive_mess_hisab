import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Convenience getters on [BuildContext] for theme and locale inspection.
extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
  bool get isDark => theme.brightness == Brightness.dark;
  bool get isBangla => locale.languageCode == 'bn';
}
