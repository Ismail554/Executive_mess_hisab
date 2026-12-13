import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/motion/page_routes.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/bills/presentation/pages/bills_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/household/presentation/pages/disputes_page.dart';
import '../../features/household/presentation/pages/duties_page.dart';
import '../../features/household/presentation/pages/notices_page.dart';
import '../../features/manager/presentation/pages/manager_workspace_page.dart';
import '../../features/meals/presentation/pages/meals_page.dart';
import '../../features/more/presentation/pages/more_page.dart';
import '../../features/settlement/presentation/pages/settlement_matrix_page.dart';
import '../../features/shell/presentation/pages/app_shell_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/wallet/presentation/pages/wallet_page.dart';
import 'app_routes.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref, {Duration splashDuration = const Duration(milliseconds: 1200)}) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => buildMotionPage(
          key: state.pageKey,
          transition: AppTransition.fadeThrough,
          child: SplashPage(duration: splashDuration),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => buildMotionPage(
          key: state.pageKey,
          transition: AppTransition.fadeThrough,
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
                  GoRoute(
                    path: 'notices',
                    pageBuilder: (_, state) => buildMotionPage(
                      key: state.pageKey,
                      transition: AppTransition.sharedAxisX,
                      child: const NoticesPage(),
                    ),
                  ),
                  GoRoute(
                    path: 'duties',
                    pageBuilder: (_, state) => buildMotionPage(
                      key: state.pageKey,
                      transition: AppTransition.sharedAxisX,
                      child: const DutiesPage(),
                    ),
                  ),
                  GoRoute(
                    path: 'disputes',
                    pageBuilder: (_, state) => buildMotionPage(
                      key: state.pageKey,
                      transition: AppTransition.sharedAxisX,
                      child: const DisputesPage(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.managerWorkspace,
        pageBuilder: (context, state) => buildMotionPage(
          key: state.pageKey,
          transition: AppTransition.sharedAxisY,
          child: const ManagerWorkspacePage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.settlementMatrix,
        pageBuilder: (context, state) => buildMotionPage(
          key: state.pageKey,
          transition: AppTransition.sharedAxisY,
          child: const SettlementMatrixPage(),
        ),
      ),
    ],
  );
}
