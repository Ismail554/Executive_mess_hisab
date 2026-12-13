import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/motion/entrance.dart';
import '../../../../core/motion/glass_nav_bar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/fund_badge.dart';
import '../../domain/entities/bazar_advance.dart';
import '../../domain/entities/shared_bazar_item.dart';
import '../../domain/entities/wallet_submission.dart';

class SubmissionsList extends StatelessWidget {
  const SubmissionsList({super.key, required this.items, required this.onRefresh});

  final List<WalletSubmission> items;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return AppEmptyState(
        title: 'wallet.empty_title'.tr(),
        subtitle: 'wallet.empty_subtitle'.tr(),
        svgAsset: AppAssets.emptyWalletSvg,
        onAction: onRefresh,
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(16.r, 16.r, 16.r, GlassNavBar.reservedHeight(context)),
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(height: 10.h),
        itemBuilder: (context, i) {
          final item = items[i];
          return Entrance(
            index: i,
            child: AppCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FundBadge(fundType: item.fundType),
                        SizedBox(height: 6.h),
                        Text(item.type.name, style: context.textTheme.titleMedium),
                        Text(item.status.name, style: context.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Text(
                    BdtMoneyFormatter.formatMinor(
                      item.approvedAmountPoisha ?? item.originalAmountPoisha,
                      banglaDigits: context.isBangla,
                    ),
                    style: context.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class AdvancesList extends StatelessWidget {
  const AdvancesList({super.key, required this.items, required this.onRefresh});

  final List<BazarAdvance> items;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return AppEmptyState(
        title: 'wallet.bazar_advances'.tr(),
        subtitle: 'wallet.empty_subtitle'.tr(),
        svgAsset: AppAssets.emptyWalletSvg,
        onAction: onRefresh,
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(16.r, 16.r, 16.r, GlassNavBar.reservedHeight(context)),
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(height: 10.h),
        itemBuilder: (context, i) {
          final adv = items[i];
          return Entrance(
            index: i,
            child: AppCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(adv.status.name, style: context.textTheme.titleMedium),
                        Text(
                          '${'wallet.advance_outstanding'.tr()}: ${BdtMoneyFormatter.formatMinor(adv.outstandingPoisha, banglaDigits: context.isBangla)}',
                          style: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    BdtMoneyFormatter.formatMinor(adv.issuedAmountPoisha, banglaDigits: context.isBangla),
                    style: context.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class SharedBazarList extends StatelessWidget {
  const SharedBazarList({super.key, required this.items, required this.onRefresh});

  final List<SharedBazarItem> items;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return AppEmptyState(
        title: 'wallet.shared_bazar'.tr(),
        subtitle: 'wallet.empty_subtitle'.tr(),
        svgAsset: AppAssets.emptyWalletSvg,
        onAction: onRefresh,
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(16.r, 16.r, 16.r, GlassNavBar.reservedHeight(context)),
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(height: 10.h),
        itemBuilder: (context, i) {
          final item = items[i];
          return Entrance(
            index: i,
            child: AppCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.summaryTitle, style: context.textTheme.titleMedium),
                        Text(item.purchaseDateIso, style: context.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Text(
                    BdtMoneyFormatter.formatMinor(item.approvedTotalPoisha, banglaDigits: context.isBangla),
                    style: context.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
