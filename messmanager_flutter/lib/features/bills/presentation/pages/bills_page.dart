import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/motion/motion_kit.dart';
import '../../../../core/state/view_status.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../../core/widgets/fund_badge.dart';
import '../state/bills_notifier.dart';
import '../widgets/housing_payment_sheet.dart';

/// Member Bills tab showing housing & utility allocations (isolated from Meal Fund).
class BillsPage extends ConsumerWidget {
  const BillsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(billsProvider.select((s) => s.status));
    final bills = ref.watch(billsProvider.select((s) => s.bills));
    final errorKey = ref.watch(billsProvider.select((s) => s.errorKey));

    return Scaffold(
      appBar: AppBar(title: Text('bills.title'.tr())),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: GlassNavBar.reservedHeight(context) - 16),
        child: FloatingActionButton.extended(
          onPressed: () {
            Haptics.tap();
            showAppSheet<void>(context: context, builder: (_) => const HousingPaymentSheet());
          },
          icon: const Icon(Icons.payment_rounded),
          label: Text('bills.pay_housing'.tr()),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(billsProvider.notifier).load(),
        child: StateSwitcher(
          stateKey: status,
          child: switch (status) {
            ViewStatus.initial || ViewStatus.loading => const AppListShimmer(),
            ViewStatus.error => AppErrorState(
                message: (errorKey ?? 'errors.unknown').tr(),
                onRetry: () => ref.read(billsProvider.notifier).load(),
              ),
            ViewStatus.empty => AppEmptyState(
                title: 'bills.empty_title'.tr(),
                subtitle: 'bills.empty_subtitle'.tr(),
                svgAsset: AppAssets.emptyBillsSvg,
                onAction: () => ref.read(billsProvider.notifier).load(),
              ),
            _ => ListView.separated(
                padding: EdgeInsets.fromLTRB(16.r, 16.r, 16.r, GlassNavBar.reservedHeight(context) + 72.h),
                itemCount: bills.length,
                separatorBuilder: (_, _) => SizedBox(height: 10.h),
                itemBuilder: (context, index) {
                  final bill = bills[index];
                  return Entrance(
                    index: index,
                    child: AppCard(
                      onTap: bill.isSettled
                          ? null
                          : () => showAppSheet<void>(
                                context: context,
                                builder: (_) => HousingPaymentSheet(
                                  billId: bill.id,
                                  suggestedPoisha: bill.remainingPoisha,
                                ),
                              ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(bill.title, style: context.textTheme.titleMedium),
                                SizedBox(height: 4.h),
                                Text(bill.servicePeriodLabel, style: context.textTheme.bodySmall),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const FundBadge(fundType: FundType.housing),
                              SizedBox(height: 6.h),
                              Text(
                                BdtMoneyFormatter.formatMinor(bill.remainingPoisha, banglaDigits: context.isBangla),
                                style: context.textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          },
        ),
      ),
    );
  }
}
