import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/bills/presentation/pages/bills_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/household/presentation/pages/disputes_page.dart';
import '../../features/household/presentation/pages/duties_page.dart';
import '../../features/household/presentation/pages/notices_page.dart';
import '../../features/manager/presentation/pages/manager_workspace_page.dart';
import '../../features/meals/presentation/pages/meals_page.dart';
import '../../features/more/presentation/pages/more_page.dart';
import '../../features/shell/presentation/pages/app_shell_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/wallet/presentation/pages/wallet_page.dart';
import '../theme/app_motion.dart';
import 'app_routes.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref, {Duration splashDuration = const Duration(milliseconds: 1200)}) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _fadePage(
          key: state.pageKey,
          child: SplashPage(duration: splashDuration),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => _fadePage(
          key: state.pageKey,
          child: const LoginPage(),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShellPage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.meals, builder: (_, _) => const MealsPage())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.wallet, builder: (_, _) => const WalletPage())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.bills, builder: (_, _) => const BillsPage())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (_, _) => const MorePage(),
                routes: [
                  GoRoute(path: 'notices', builder: (_, _) => const NoticesPage()),
                  GoRoute(path: 'duties', builder: (_, _) => const DutiesPage()),
                  GoRoute(path: 'disputes', builder: (_, _) => const DisputesPage()),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.managerWorkspace,
        pageBuilder: (context, state) => _fadePage(
          key: state.pageKey,
          child: const ManagerWorkspacePage(),
        ),
      ),
    ],
  );
}

CustomTransitionPage<void> _fadePage({required LocalKey key, required Widget child}) {
  return CustomTransitionPage<void>(
    key: key,
    transitionDuration: AppMotion.medium,
    reverseTransitionDuration: AppMotion.fast,
    child: child,
    transitionsBuilder: (context, animation, _, child) {
      if (context.reduceMotion) return child;
      return FadeTransition(
        opacity: animation.drive(CurveTween(curve: AppMotion.enter)),
        child: child,
      );
    },
  );
}
