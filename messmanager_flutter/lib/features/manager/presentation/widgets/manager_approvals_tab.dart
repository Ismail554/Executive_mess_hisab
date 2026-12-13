import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/motion/page_routes.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/fund_badge.dart';
import '../../../wallet/domain/entities/wallet_submission.dart';
import 'review_submission_sheet.dart';

class ManagerApprovalsTab extends StatelessWidget {
  const ManagerApprovalsTab({
    super.key,
    required this.submissions,
    required this.onRefresh,
  });

  final List<WalletSubmission> submissions;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (submissions.isEmpty) {
      return AppEmptyState(
        title: 'manager.pending_reviews'.tr(),
        subtitle: 'common.empty_subtitle'.tr(),
        icon: Icons.verified_outlined,
        onAction: onRefresh,
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: EdgeInsets.all(16.r),
        itemCount: submissions.length,
        separatorBuilder: (_, _) => SizedBox(height: 10.h),
        itemBuilder: (context, i) {
          final item = submissions[i];
          return AppCard(
            onTap: () => showAppSheet<void>(
              context: context,
              builder: (_) => ReviewSubmissionSheet(submission: item),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FundBadge(fundType: item.fundType),
                      SizedBox(height: 6.h),
                      Text(item.type.name, style: context.textTheme.titleMedium),
                    ],
                  ),
                ),
                Text(
                  BdtMoneyFormatter.formatMinor(item.originalAmountPoisha, banglaDigits: context.isBangla),
                  style: context.textTheme.titleMedium,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
