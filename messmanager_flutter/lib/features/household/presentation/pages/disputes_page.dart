import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/motion/page_routes.dart';
import '../../../../core/state/view_status.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../state/household_notifier.dart';
import '../widgets/create_dispute_sheet.dart';

class DisputesPage extends ConsumerWidget {
  const DisputesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(householdProvider.select((s) => s.status));
    final disputes = ref.watch(householdProvider.select((s) => s.disputes));

    return Scaffold(
      appBar: AppBar(title: Text('more.disputes'.tr())),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showAppSheet<void>(
            context: context,
            builder: (_) => const CreateDisputeSheet(),
          );
        },
        icon: const Icon(Icons.add_comment_outlined),
        label: Text('household.raise_dispute'.tr()),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(householdProvider.notifier).load(),
        child: status == ViewStatus.loading
            ? const AppListShimmer()
            : disputes.isEmpty
                ? AppEmptyState(
                    title: 'more.disputes'.tr(),
                    subtitle: 'household.disputes_empty'.tr(),
                    icon: Icons.gavel_outlined,
                    onAction: () => ref.read(householdProvider.notifier).load(),
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(16.r),
                    itemCount: disputes.length,
                    separatorBuilder: (_, _) => SizedBox(height: 10.h),
                    itemBuilder: (context, i) {
                      final d = disputes[i];
                      return AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.subject, style: context.textTheme.titleMedium),
                            SizedBox(height: 4.h),
                            Text(d.description, style: context.textTheme.bodyMedium),
                            SizedBox(height: 4.h),
                            Text(d.status, style: context.textTheme.bodySmall),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
