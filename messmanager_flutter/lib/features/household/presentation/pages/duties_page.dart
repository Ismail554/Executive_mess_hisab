import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/state/view_status.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../state/household_notifier.dart';

class DutiesPage extends ConsumerWidget {
  const DutiesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(householdProvider.select((s) => s.status));
    final duties = ref.watch(householdProvider.select((s) => s.duties));

    return Scaffold(
      appBar: AppBar(title: Text('more.duties'.tr())),
      body: RefreshIndicator(
        onRefresh: () => ref.read(householdProvider.notifier).load(),
        child: status == ViewStatus.loading
            ? const AppListShimmer()
            : duties.isEmpty
                ? AppEmptyState(
                    title: 'more.duties'.tr(),
                    subtitle: 'household.duties_empty'.tr(),
                    icon: Icons.checklist_rounded,
                    onAction: () => ref.read(householdProvider.notifier).load(),
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(16.r),
                    itemCount: duties.length,
                    separatorBuilder: (_, _) => SizedBox(height: 10.h),
                    itemBuilder: (context, i) {
                      final d = duties[i];
                      return AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.title, style: context.textTheme.titleMedium),
                            SizedBox(height: 4.h),
                            Text('${d.assigneeName} · ${d.scheduleLabel}', style: context.textTheme.bodySmall),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
