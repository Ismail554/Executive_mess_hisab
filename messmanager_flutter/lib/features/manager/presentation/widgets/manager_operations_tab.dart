import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bangla_numerals.dart';
import '../../../../core/utils/snackbar_service.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../state/manager_notifier.dart';
import 'issue_advance_sheet.dart';
import 'reconciliation_sheet.dart';

class ManagerOperationsTab extends ConsumerWidget {
  const ManagerOperationsTab({super.key, required this.cookCounts});

  final Map<MealSlot, int> cookCounts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSubmitting = ref.watch(managerProvider.select((s) => s.isSubmitting));
    return ListView(
      padding: EdgeInsets.all(16.r),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('manager.cook_counts'.tr(), style: context.textTheme.titleMedium),
              SizedBox(height: 10.h),
              for (final slot in MealSlot.values)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: Row(
                    children: [
                      Expanded(child: Text('meals.${slot.name}'.tr())),
                      Text(
                        BanglaNumerals.format(cookCounts[slot] ?? 0, bangla: context.isBangla),
                        style: context.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        AppButton(
          label: 'manager.issue_advance'.tr(),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => const IssueAdvanceSheet(),
          ),
        ),
        SizedBox(height: 10.h),
        AppButton(
          label: 'manager.record_reconciliation'.tr(),
          isOutlined: true,
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => const ReconciliationSheet(),
          ),
        ),
        SizedBox(height: 10.h),
        AppButton(
          label: 'manager.close_cycle'.tr(),
          isOutlined: true,
          isLoading: isSubmitting,
          onPressed: () async {
            final err = await ref.read(managerProvider.notifier).transitionCycle(CycleStatus.closing);
            if (!context.mounted) return;
            if (err != null) {
              SnackbarService.showError(context, err.tr());
            } else {
              SnackbarService.showSuccess(context, 'common.updated_success'.tr());
            }
          },
        ),
      ],
    );
  }
}
