import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import '../motion/entrance.dart';
import 'app_button.dart';

/// Standard empty state view with optional vector illustration and entrance motion.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.svgAsset,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? svgAsset;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.r),
        child: Entrance(
          scaleFrom: 0.96,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (svgAsset != null)
                SvgPicture.asset(svgAsset!, height: 112.r, width: 112.r)
              else
                Icon(icon, size: 52.r, color: theme.colorScheme.primary),
              SizedBox(height: 16.h),
              Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
              SizedBox(height: 8.h),
              Text(subtitle, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
              if (onAction != null) ...[
                SizedBox(height: 20.h),
                SizedBox(
                  width: 180.w,
                  child: AppButton(
                    label: actionLabel ?? 'common.refresh'.tr(),
                    onPressed: onAction,
                    isOutlined: true,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
