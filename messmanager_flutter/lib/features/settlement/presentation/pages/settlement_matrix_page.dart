import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/motion/motion_kit.dart';
import '../../../../core/state/view_status.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../auth/presentation/state/auth_notifier.dart';
import '../state/settlement_notifier.dart';
import '../widgets/events_exits_tab.dart';
import '../widgets/food_matrix_tab.dart';
import '../widgets/housing_matrix_tab.dart';

/// Mess-wide Monthly Settlement Sheet screen (Foods Calculation, All Calculation, Events & Exits).
class SettlementMatrixPage extends ConsumerWidget {
  const SettlementMatrixPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(settlementProvider.select((s) => s.status));
    final matrix = ref.watch(settlementProvider.select((s) => s.matrix));
    final errorKey = ref.watch(settlementProvider.select((s) => s.errorKey));
    final isManager = ref.watch(authProvider.select((s) => s.membership?.hasOperationalWorkspace ?? false));

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('settlement.title'.tr()),
          actions: [
            IconButton(
              tooltip: 'common.refresh'.tr(),
              icon: const Icon(Icons.sync_rounded),
              onPressed: () {
                Haptics.selection();
                ref.read(settlementProvider.notifier).load(recompute: true);
              },
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: 'settlement.tab_foods'.tr()),
              Tab(text: 'settlement.tab_housing'.tr()),
              Tab(text: 'settlement.tab_events'.tr()),
            ],
          ),
        ),
        body: StateSwitcher(
          stateKey: status,
          child: switch (status) {
            ViewStatus.initial || ViewStatus.loading => const AppListShimmer(itemCount: 4),
            ViewStatus.error => AppErrorState(
                message: (errorKey ?? 'errors.unknown').tr(),
                onRetry: () => ref.read(settlementProvider.notifier).load(recompute: true),
              ),
            ViewStatus.empty when matrix == null => AppEmptyState(
                title: 'common.empty_title'.tr(),
                subtitle: 'common.empty_subtitle'.tr(),
                onAction: () => ref.read(settlementProvider.notifier).load(recompute: true),
              ),
            _ when matrix != null => TabBarView(
                children: [
                  FoodMatrixTab(matrix: matrix, onRefresh: () => ref.read(settlementProvider.notifier).load(recompute: true)),
                  HousingMatrixTab(matrix: matrix, onRefresh: () => ref.read(settlementProvider.notifier).load(recompute: true)),
                  EventsExitsTab(matrix: matrix, isManager: isManager, onRefresh: () => ref.read(settlementProvider.notifier).load(recompute: true)),
                ],
              ),
            _ => const SizedBox.shrink(),
          },
        ),
      ),
    );
  }
}
