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

class NoticesPage extends ConsumerWidget {
  const NoticesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(householdProvider.select((s) => s.status));
    final notices = ref.watch(householdProvider.select((s) => s.notices));

    return Scaffold(
      appBar: AppBar(title: Text('more.notices'.tr())),
      body: RefreshIndicator(
        onRefresh: () => ref.read(householdProvider.notifier).load(),
        child: status == ViewStatus.loading
            ? const AppListShimmer()
            : notices.isEmpty
                ? AppEmptyState(
                    title: 'more.notices'.tr(),
                    subtitle: 'household.notices_empty'.tr(),
                    icon: Icons.campaign_outlined,
                    onAction: () => ref.read(householdProvider.notifier).load(),
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(16.r),
                    itemCount: notices.length,
                    separatorBuilder: (_, _) => SizedBox(height: 10.h),
                    itemBuilder: (context, i) {
                      final n = notices[i];
                      return AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n.title, style: context.textTheme.titleMedium),
                            SizedBox(height: 6.h),
                            Text(n.body, style: context.textTheme.bodyMedium),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
