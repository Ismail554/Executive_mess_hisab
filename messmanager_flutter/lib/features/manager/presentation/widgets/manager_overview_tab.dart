import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/motion/entrance.dart';
import '../../../../core/motion/rolling_number.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../domain/entities/cycle_financial_summary.dart';
import '../../domain/entities/financial_alert.dart';

/// Manager Overview tab separating operational collection gap (D - C) from cash discrepancy.
class ManagerOverviewTab extends StatelessWidget {
  const ManagerOverviewTab({
    super.key,
    required this.summary,
    required this.alerts,
    required this.onRefresh,
  });

  final CycleFinancialSummary? summary;
  final List<FinancialAlert> alerts;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    if (s == null) {
      return AppEmptyState(
        title: 'manager.empty_title'.tr(),
        subtitle: 'manager.empty_subtitle'.tr(),
        svgAsset: AppAssets.emptyManagerSvg,
        onAction: onRefresh,
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: EdgeInsets.all(16.r),
        children: [
          Entrance(index: 0, child: _MetricCard(label: 'manager.cash_collection'.tr(), amountPoisha: s.netCashCollectionPoisha)),
          SizedBox(height: 10.h),
          Entrance(index: 1, child: _MetricCard(label: 'manager.approved_expense'.tr(), amountPoisha: s.approvedBazarExpensePoisha)),
          SizedBox(height: 10.h),
          Entrance(index: 2, child: _MetricCard(label: 'manager.personal_credits'.tr(), amountPoisha: s.personalBazarCreditsPoisha)),
          SizedBox(height: 10.h),
          Entrance(
            index: 3,
            child: _MetricCard(
              label: 'manager.collection_gap'.tr(),
              amountPoisha: s.collectionGapPoisha,
              subtitle: 'manager.collection_gap_note'.tr(),
            ),
          ),
          SizedBox(height: 10.h),
          Entrance(index: 4, child: _MetricCard(label: 'manager.cash_discrepancy'.tr(), amountPoisha: s.reconciliationDiscrepancyPoisha)),
          SizedBox(height: 10.h),
          Entrance(index: 5, child: _MetricCard(label: 'manager.outstanding_advances'.tr(), amountPoisha: s.outstandingAdvancesPoisha)),
          if (alerts.isNotEmpty) ...[
            SizedBox(height: 16.h),
            Text('manager.alerts'.tr(), style: context.textTheme.titleMedium),
            SizedBox(height: 8.h),
            for (final alert in alerts)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: AppCard(
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: context.colorScheme.tertiary),
                      SizedBox(width: 10.w),
                      Expanded(child: Text(alert.kind.name, style: context.textTheme.bodyLarge)),
                      Text(
                        BdtMoneyFormatter.formatMinor(alert.deltaPoisha, banglaDigits: context.isBangla),
                        style: context.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.amountPoisha, this.subtitle});

  final String label;
  final int amountPoisha;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final isBangla = context.isBangla;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.textTheme.bodyMedium),
          SizedBox(height: 6.h),
          CountUpText(
            value: amountPoisha.toDouble(),
            from: 0,
            format: (v) => BdtMoneyFormatter.formatMinor(v.round(), banglaDigits: isBangla),
            style: context.textTheme.titleLarge,
          ),
          if (subtitle != null) ...[
            SizedBox(height: 4.h),
            Text(subtitle!, style: context.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
