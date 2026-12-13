import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../core/motion/motion.dart';
import '../core/providers/core_providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root widget wiring localization, ScreenUtilPlus, cached themes, and GoRouter.
class ExecutiveMessHisabApp extends ConsumerStatefulWidget {
  const ExecutiveMessHisabApp({
    super.key,
    this.splashDuration = const Duration(milliseconds: 1200),
  });

  final Duration splashDuration;

  @override
  ConsumerState<ExecutiveMessHisabApp> createState() => _ExecutiveMessHisabAppState();
}

class _ExecutiveMessHisabAppState extends ConsumerState<ExecutiveMessHisabApp> {
  (String, Size)? _themeCacheKey;
  ThemeData? _lightTheme;
  ThemeData? _darkTheme;

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeControllerProvider);
    final router = ref.watch(appRouterProvider(splashDuration: widget.splashDuration));
    final locale = context.locale;

    return ScreenUtilPlusInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, _) {
        final cacheKey = (locale.languageCode, MediaQuery.sizeOf(context));
        if (_themeCacheKey != cacheKey) {
          _themeCacheKey = cacheKey;
          _lightTheme = AppTheme.light(locale);
          _darkTheme = AppTheme.dark(locale);
        }

        return MaterialApp.router(
          onGenerateTitle: (_) => 'app_title'.tr(),
          debugShowCheckedModeBanner: kDebugMode,
          routerConfig: router,
          theme: _lightTheme,
          darkTheme: _darkTheme,
          themeMode: themeMode,
          themeAnimationDuration: Motion.of(context, Motion.slow),
          themeAnimationCurve: Motion.standard,
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...context.localizationDelegates,
          ],
          supportedLocales: context.supportedLocales,
          locale: locale,
        );
      },
    );
  }
}
