import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/motion/entrance.dart';

/// Branded entry splash screen routing into the Member shell.
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.duration = const Duration(milliseconds: 1200),
  });

  final Duration duration;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.duration, () {
      if (!mounted) return;
      context.go(AppRoutes.home);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Entrance(
                index: 0,
                scaleFrom: 0.88,
                child: Hero(
                  tag: 'brand-emblem',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24.r),
                    child: Image.asset(
                      AppAssets.appLogo,
                      width: 88.r,
                      height: 88.r,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 18.h),
              Entrance(
                index: 1,
                child: Text('app_title'.tr(), style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
              ),
              SizedBox(height: 8.h),
              Entrance(
                index: 2,
                child: Text('app_tagline'.tr(), style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
