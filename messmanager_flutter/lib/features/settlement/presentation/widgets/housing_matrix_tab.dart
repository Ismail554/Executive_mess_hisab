import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/motion/motion_kit.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/settlement_models.dart';

/// Displays `All Calculation`: itemized Seat Rent, Gas, Internet, Electricity, Khala, (U) Paid & Mill ADV.
class HousingMatrixTab extends StatelessWidget {
  const HousingMatrixTab({super.key, required this.matrix, required this.onRefresh});

  final CycleSettlementMatrix matrix;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final bn = context.isBangla;
    final tot = matrix.housingTotals;
    final foodByUid = <String, FoodMatrixRow>{for (final f in matrix.foodRows) f.uid: f};

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16.r, 12.r, 16.r, 32.r),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('settlement.mess_housing_totals'.tr(), style: context.textTheme.titleMedium),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 12.w,
                  runSpacing: 6.h,
                  children: [
                    _tag(context, 'bills.seat_rent'.tr(), BdtMoneyFormatter.formatMinor(tot.seatRentPoisha, banglaDigits: bn)),
                    _tag(context, 'bills.utility_total'.tr(), BdtMoneyFormatter.formatMinor(tot.utilityTotalPoisha, banglaDigits: bn)),
                    _tag(context, 'bills.khala'.tr(), BdtMoneyFormatter.formatMinor(tot.khalaBillPoisha, banglaDigits: bn)),
                    _tag(context, 'settlement.grand_total'.tr(), BdtMoneyFormatter.formatMinor(tot.housingTotalPoisha, banglaDigits: bn)),
                    _tag(context, 'bills.security_deposit'.tr(), BdtMoneyFormatter.formatMinor(tot.securityDepositPoisha, banglaDigits: bn)),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          for (var i = 0; i < matrix.housingRows.length; i++) ...[
            Entrance(index: i, child: _rowCard(context, matrix.housingRows[i], foodByUid[matrix.housingRows[i].uid], bn)),
            SizedBox(height: 8.h),
          ],
        ],
      ),
    );
  }

  Widget _tag(BuildContext context, String label, String value) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text('$label: $value', style: context.textTheme.labelSmall),
    );
  }

  Widget _rowCard(BuildContext context, HousingMatrixRow h, FoodMatrixRow? f, bool bn) {
    final scheme = context.colorScheme;
    return AppCard(
      padding: EdgeInsets.all(12.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  h.memberCode.isEmpty ? h.displayName : '${h.memberCode} · ${h.displayName}',
                  style: context.textTheme.titleSmall,
                ),
              ),
              Text(
                BdtMoneyFormatter.formatMinor(h.housingTotalPoisha, banglaDigits: bn),
                style: context.textTheme.titleSmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Wrap(
            spacing: 10.w,
            runSpacing: 4.h,
            children: [
              Text('${'bills.seat_rent'.tr()}: ${BdtMoneyFormatter.formatMinor(h.seatRentPoisha, banglaDigits: bn)}', style: context.textTheme.bodySmall),
              Text('${'bills.gas'.tr()}: ${BdtMoneyFormatter.formatMinor(h.gasPoisha, banglaDigits: bn)}', style: context.textTheme.bodySmall),
              Text('${'bills.internet'.tr()}: ${BdtMoneyFormatter.formatMinor(h.internetPoisha, banglaDigits: bn)}', style: context.textTheme.bodySmall),
              Text('${'bills.electricity'.tr()}: ${BdtMoneyFormatter.formatMinor(h.electricityPoisha, banglaDigits: bn)}', style: context.textTheme.bodySmall),
              Text('${'bills.khala'.tr()}: ${BdtMoneyFormatter.formatMinor(h.khalaBillPoisha, banglaDigits: bn)}', style: context.textTheme.bodySmall),
              if (f != null && f.securityDepositPoisha > 0)
                Text('${'bills.security_deposit'.tr()}: ${BdtMoneyFormatter.formatMinor(f.securityDepositPoisha, banglaDigits: bn)}', style: context.textTheme.bodySmall),
              if (f != null && f.mealAdvancePoisha != 0)
                Text('${'settlement.mill_adv'.tr()}: ${BdtMoneyFormatter.formatMinor(f.mealAdvancePoisha, banglaDigits: bn)}', style: context.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
