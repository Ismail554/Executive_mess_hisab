import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../motion/motion.dart';

/// Primary action button with loading state, haptics, and accessible touch target.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.isOutlined = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool isOutlined;

  @override
  Widget build(BuildContext context) {
    final effectivePressed = (isLoading || onPressed == null)
        ? null
        : () {
            Haptics.tap();
            onPressed!();
          };
    final child = isLoading
        ? SizedBox(
            height: 18.r,
            width: 18.r,
            child: const CircularProgressIndicator(strokeWidth: 2),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18.r),
                SizedBox(width: 8.w),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    if (isOutlined) {
      return SizedBox(
        width: double.infinity,
        height: 48.h,
        child: OutlinedButton(onPressed: effectivePressed, child: child),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: FilledButton(onPressed: effectivePressed, child: child),
    );
  }
}
