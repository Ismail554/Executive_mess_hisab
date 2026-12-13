import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/motion/glass_nav_bar.dart';

/// Persistent 5-tab Member shell with a floating liquid-glass [GlassNavBar].
class AppShellPage extends StatelessWidget {
  const AppShellPage({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: false,
      body: navigationShell,
      bottomNavigationBar: GlassNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        items: [
          GlassNavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'nav.home'.tr()),
          GlassNavItem(icon: Icons.restaurant_outlined, activeIcon: Icons.restaurant_rounded, label: 'nav.meals'.tr()),
          GlassNavItem(
            icon: Icons.account_balance_wallet_outlined,
            activeIcon: Icons.account_balance_wallet_rounded,
            label: 'nav.wallet'.tr(),
          ),
          GlassNavItem(
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long_rounded,
            label: 'nav.bills'.tr(),
          ),
          GlassNavItem(icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view_rounded, label: 'nav.more'.tr()),
        ],
      ),
    );
  }
}
