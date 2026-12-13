import 'package:material_ui/material_ui.dart';

/// Centralized snackbar presentation helper.
abstract final class SnackbarService {
  static void showSuccess(BuildContext context, String message) {
    final scheme = Theme.of(context).colorScheme;
    _show(context, message, backgroundColor: scheme.primary, foregroundColor: scheme.onPrimary);
  }

  static void showError(BuildContext context, String message) {
    final scheme = Theme.of(context).colorScheme;
    _show(context, message, backgroundColor: scheme.error, foregroundColor: scheme.onError);
  }

  static void showInfo(BuildContext context, String message) {
    final scheme = Theme.of(context).colorScheme;
    _show(context, message, backgroundColor: scheme.inverseSurface, foregroundColor: scheme.onInverseSurface);
  }

  static void _show(
    BuildContext context,
    String message, {
    required Color backgroundColor,
    required Color foregroundColor,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: backgroundColor,
          content: Text(message, style: TextStyle(color: foregroundColor)),
        ),
      );
  }
}
