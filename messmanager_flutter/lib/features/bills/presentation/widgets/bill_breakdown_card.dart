import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/fund_badge.dart';
import '../../domain/entities/member_bill.dart';

/// Card displaying either a flat housing allocation or itemized Seat Rent/Gas/Internet/Electricity/Khala breakdown.
class BillBreakdownCard extends StatelessWidget {
  const BillBreakdownCard({super.key, required this.bill, this.onPayTap});

  final MemberBill bill;
  final VoidCallback? onPayTap;

  @override
  Widget build(BuildContext context) {
    final bn = context.isBangla;
    return AppCard(
      onTap: bill.isSettled ? null : onPayTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bill.memberCode.isEmpty ? bill.title : '${bill.memberCode} · ${bill.title}',
                      style: context.textTheme.titleMedium,
                    ),
                    SizedBox(height: 3.h),
                    Text(bill.servicePeriodLabel, style: context.textTheme.bodySmall),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const FundBadge(fundType: FundType.housing),
                  SizedBox(height: 4.h),
                  Text(
                    BdtMoneyFormatter.formatMinor(bill.remainingPoisha, banglaDigits: bn),
                    style: context.textTheme.titleMedium?.copyWith(
                      color: bill.isSettled ? context.colorScheme.primary : context.colorScheme.error,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (bill.hasBreakdown) ...[
            const Divider(height: 18),
            Wrap(
              spacing: 12.w,
              runSpacing: 6.h,
              children: [
                _chip(context, 'bills.seat_rent'.tr(), bill.seatRentPoisha, bn),
                _chip(context, 'bills.gas'.tr(), bill.gasPoisha, bn),
                _chip(context, 'bills.internet'.tr(), bill.internetPoisha, bn),
                _chip(context, 'bills.electricity'.tr(), bill.electricityPoisha, bn),
                _chip(context, 'bills.khala'.tr(), bill.khalaBillPoisha, bn),
              ],
            ),
            if (bill.paidAmountPoisha > 0) ...[
              SizedBox(height: 6.h),
              Text(
                '${'bills.settled'.tr()}: ${BdtMoneyFormatter.formatMinor(bill.paidAmountPoisha, banglaDigits: bn)}',
                style: context.textTheme.bodySmall,
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, int poisha, bool bn) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        '$label: ${BdtMoneyFormatter.formatMinor(poisha, banglaDigits: bn)}',
        style: context.textTheme.labelSmall,
      ),
    );
  }
}
