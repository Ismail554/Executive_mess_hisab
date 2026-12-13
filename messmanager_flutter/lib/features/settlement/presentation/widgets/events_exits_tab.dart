import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/motion/motion_kit.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/settlement_models.dart';
import 'special_event_sheet.dart';

/// Displays Special Event pools (e.g., Duck Party) and Exited Members (`X`) final settlements.
class EventsExitsTab extends StatelessWidget {
  const EventsExitsTab({
    super.key,
    required this.matrix,
    required this.isManager,
    required this.onRefresh,
  });

  final CycleSettlementMatrix matrix;
  final bool isManager;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final bn = context.isBangla;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16.r, 12.r, 16.r, 32.r),
        children: [
          if (isManager) ...[
            AppButton(
              label: 'settlement.add_special_event'.tr(),
              icon: Icons.celebration_outlined,
              isOutlined: true,
              onPressed: () => showAppSheet<void>(
                context: context,
                builder: (_) => const SpecialEventSheet(),
              ),
            ),
            SizedBox(height: 12.h),
          ],
          Text('settlement.special_events'.tr(), style: context.textTheme.titleMedium),
          SizedBox(height: 8.h),
          if (matrix.specialEvents.isEmpty)
            AppCard(child: Text('common.empty_title'.tr()))
          else
            for (final ev in matrix.specialEvents) ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text('${ev.title} (${ev.eventDateIso})', style: context.textTheme.titleSmall)),
                        Text(
                          '${'settlement.event_balance'.tr()}: ${BdtMoneyFormatter.formatMinor(ev.remainingBalancePoisha, banglaDigits: bn)}',
                          style: context.textTheme.labelMedium?.copyWith(color: context.colorScheme.primary),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${'settlement.collected'.tr()}: ${BdtMoneyFormatter.formatMinor(ev.totalCollectedPoisha, banglaDigits: bn)} · ${'settlement.expense'.tr()}: ${BdtMoneyFormatter.formatMinor(ev.totalExpensePoisha, banglaDigits: bn)}',
                      style: context.textTheme.bodySmall,
                    ),
                    if (ev.contributions.isNotEmpty) ...[
                      const Divider(height: 16),
                      Wrap(
                        spacing: 10.w,
                        runSpacing: 4.h,
                        children: ev.contributions
                            .map((c) => Text('${c.memberName}: ${BdtMoneyFormatter.formatMinor(c.amountPoisha, banglaDigits: bn)}', style: context.textTheme.labelSmall))
                            .toList(),
                      ),
                    ],
                    if (ev.expenses.isNotEmpty) ...[
                      SizedBox(height: 6.h),
                      Wrap(
                        spacing: 10.w,
                        runSpacing: 4.h,
                        children: ev.expenses
                            .map((e) => Text('${e.itemName}: ${BdtMoneyFormatter.formatMinor(e.amountPoisha, banglaDigits: bn)}', style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.error)))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 8.h),
            ],
          SizedBox(height: 12.h),
          Text('settlement.exited_members'.tr(), style: context.textTheme.titleMedium),
          SizedBox(height: 8.h),
          if (matrix.memberExits.isEmpty)
            AppCard(child: Text('common.empty_title'.tr()))
          else
            for (final ex in matrix.memberExits) ...[
              AppCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16.r,
                      backgroundColor: context.colorScheme.errorContainer,
                      child: Text(ex.memberCode, style: context.textTheme.labelMedium?.copyWith(color: context.colorScheme.onErrorContainer)),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ex.displayName, style: context.textTheme.titleSmall),
                          Text(
                            '${'settlement.return_deposit'.tr()}: ${BdtMoneyFormatter.formatMinor(ex.returnableDepositPoisha, banglaDigits: bn)} · ${'settlement.total_dues'.tr()}: ${BdtMoneyFormatter.formatMinor(ex.totalDuesPoisha, banglaDigits: bn)}',
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      BdtMoneyFormatter.formatMinor(ex.netDuePoisha, banglaDigits: bn),
                      style: context.textTheme.titleSmall?.copyWith(color: context.colorScheme.error, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8.h),
            ],
        ],
      ),
    );
  }
}
