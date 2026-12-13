import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/motion/motion_kit.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/presentation/state/auth_notifier.dart';

/// Member More tab linking to household tools, preferences, and role-adaptive Manager Workspace.
class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membership = ref.watch(authProvider.select((s) => s.membership));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text('more.title'.tr())),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.r, 16.r, 16.r, GlassNavBar.reservedHeight(context)),
        children: [
          if (membership?.hasOperationalWorkspace ?? false) ...[
            Entrance(
              index: 0,
              child: AppCard(
                onTap: () => context.push(AppRoutes.managerWorkspace),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.admin_panel_settings_outlined),
                  title: Text('more.manager_workspace'.tr()),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ),
            ),
            SizedBox(height: 12.h),
          ],
          Entrance(
            index: 1,
            child: AppCard(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.campaign_outlined),
                    title: Text('more.notices'.tr()),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Haptics.tap();
                      context.push(AppRoutes.notices);
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.checklist_rounded),
                    title: Text('more.duties'.tr()),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Haptics.tap();
                      context.push(AppRoutes.duties);
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.gavel_outlined),
                    title: Text('more.disputes'.tr()),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Haptics.tap();
                      context.push(AppRoutes.disputes);
                    },
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Entrance(
            index: 2,
            child: AppCard(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.translate_rounded),
                    title: Text('common.language'.tr()),
                    trailing: Text(context.isBangla ? 'বাংলা' : 'English'),
                    onTap: () {
                      Haptics.selection();
                      context.setLocale(context.isBangla ? AppConstants.enLocale : AppConstants.bnLocale);
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: Icon(isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined),
                    title: Text('common.dark_mode'.tr()),
                    value: isDark,
                    onChanged: (value) {
                      Haptics.selection();
                      ref.read(themeModeControllerProvider.notifier).setThemeMode(
                            value ? ThemeMode.dark : ThemeMode.light,
                          );
                    },
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Entrance(
            index: 3,
            child: AppCard(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(membership == null ? Icons.login_rounded : Icons.logout_rounded),
                title: Text(membership == null ? 'auth.login_button'.tr() : 'common.sign_out'.tr()),
                onTap: () async {
                  Haptics.tap();
                  if (membership == null) {
                    context.push(AppRoutes.login);
                  } else {
                    await ref.read(authProvider.notifier).signOut();
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
