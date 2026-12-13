import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bangla_numerals.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/motion/motion_kit.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/settlement_models.dart';

/// Displays cycle range, 4 food KPIs, and the all-member Pay / Meals / Cost / Owed-Due matrix.
class FoodMatrixTab extends StatelessWidget {
  const FoodMatrixTab({super.key, required this.matrix, required this.onRefresh});

  final CycleSettlementMatrix matrix;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final bn = context.isBangla;
    final scheme = context.colorScheme;
    final period = matrix.startDateIso.isNotEmpty && matrix.endDateIso.isNotEmpty
        ? '${matrix.cycleLabel} (${matrix.startDateIso} – ${matrix.endDateIso})'
        : matrix.cycleLabel;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16.r, 12.r, 16.r, 32.r),
        children: [
          Chip(avatar: const Icon(Icons.date_range_outlined, size: 16), label: Text(period)),
          SizedBox(height: 10.h),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8.h,
            crossAxisSpacing: 8.w,
            childAspectRatio: 2.15,
            children: [
              _kpi(context, 'settlement.total_taka'.tr(), BdtMoneyFormatter.formatMinor(matrix.totalTakaPoisha, banglaDigits: bn), scheme.primary),
              _kpi(context, 'settlement.total_bazar'.tr(), BdtMoneyFormatter.formatMinor(matrix.totalBazarPoisha, banglaDigits: bn), scheme.secondary),
              _kpi(context, 'settlement.cash_in_hand'.tr(), BdtMoneyFormatter.formatMinor(matrix.cashInHandPoisha, banglaDigits: bn), scheme.tertiary),
              _kpi(
                context,
                '${'settlement.meal_rate'.tr()} (${BanglaNumerals.format(matrix.totalMeals.round(), bangla: bn)})',
                BdtMoneyFormatter.formatMinor(matrix.mealRatePoisha, banglaDigits: bn),
                scheme.primary,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          for (var i = 0; i < matrix.foodRows.length; i++) ...[
            Entrance(index: i, child: _memberCard(context, matrix.foodRows[i], bn, scheme)),
            SizedBox(height: 8.h),
          ],
        ],
      ),
    );
  }

  Widget _kpi(BuildContext context, String label, String value, Color accent) {
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: context.textTheme.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          SizedBox(height: 2.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: context.textTheme.titleMedium?.copyWith(color: accent, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _memberCard(BuildContext context, FoodMatrixRow row, bool bn, ColorScheme scheme) {
    final owedColor = row.owedOrDuePoisha < 0 ? scheme.error : scheme.primary;
    final mealStr = row.totalMeals % 1 == 0
        ? BanglaNumerals.format(row.totalMeals.toInt(), bangla: bn)
        : BanglaNumerals.format(row.totalMeals.toStringAsFixed(1), bangla: bn);

    return AppCard(
      padding: EdgeInsets.all(12.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (row.memberCode.isNotEmpty) ...[
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(row.memberCode, style: context.textTheme.labelSmall?.copyWith(color: scheme.primary)),
                ),
                SizedBox(width: 8.w),
              ],
              Expanded(child: Text(row.displayName, style: context.textTheme.titleSmall)),
              Text(
                BdtMoneyFormatter.formatMinor(row.owedOrDuePoisha, banglaDigits: bn),
                style: context.textTheme.titleSmall?.copyWith(color: owedColor, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 4.h,
            children: [
              Text('${'settlement.pay'.tr()}: ${BdtMoneyFormatter.formatMinor(row.totalPayPoisha, banglaDigits: bn)}', style: context.textTheme.bodySmall),
              Text('${'settlement.meals_col'.tr()}: $mealStr', style: context.textTheme.bodySmall),
              Text('${'settlement.cost'.tr()}: ${BdtMoneyFormatter.formatMinor(row.totalCostPoisha, banglaDigits: bn)}', style: context.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
