import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/state/view_status.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../state/manager_notifier.dart';
import '../widgets/manager_approvals_tab.dart';
import '../widgets/manager_operations_tab.dart';
import '../widgets/manager_overview_tab.dart';

/// Role-adaptive Manager Workspace with Overview, Approvals, and Operations tabs.
class ManagerWorkspacePage extends ConsumerWidget {
  const ManagerWorkspacePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(managerProvider.select((s) => s.status));
    final summary = ref.watch(managerProvider.select((s) => s.summary));
    final alerts = ref.watch(managerProvider.select((s) => s.alerts));
    final pending = ref.watch(managerProvider.select((s) => s.pendingSubmissions));
    final cookCounts = ref.watch(managerProvider.select((s) => s.cookCounts));
    final errorKey = ref.watch(managerProvider.select((s) => s.errorKey));

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('manager.title'.tr()),
          bottom: TabBar(
            tabs: [
              Tab(text: 'manager.tab_overview'.tr()),
              Tab(text: 'manager.tab_approvals'.tr()),
              Tab(text: 'manager.tab_operations'.tr()),
            ],
          ),
        ),
        body: switch (status) {
          ViewStatus.initial || ViewStatus.loading => const AppListShimmer(),
          ViewStatus.error => AppErrorState(
              message: (errorKey ?? 'errors.unknown').tr(),
              onRetry: () => ref.read(managerProvider.notifier).load(),
            ),
          _ => TabBarView(
              children: [
                ManagerOverviewTab(
                  summary: summary,
                  alerts: alerts,
                  onRefresh: () => ref.read(managerProvider.notifier).load(),
                ),
                ManagerApprovalsTab(
                  submissions: pending,
                  onRefresh: () => ref.read(managerProvider.notifier).load(),
                ),
                ManagerOperationsTab(cookCounts: cookCounts),
              ],
            ),
        },
      ),
    );
  }
}
