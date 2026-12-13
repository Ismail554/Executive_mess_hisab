import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../domain/mess_enums.dart';

/// Visual badge distinguishing strictly isolated Meal vs. Housing funds.
class FundBadge extends StatelessWidget {
  const FundBadge({super.key, required this.fundType});

  final FundType fundType;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isMeal = fundType == FundType.meal;
    final bg = isMeal ? scheme.primaryContainer : scheme.secondaryContainer;
    final fg = isMeal ? scheme.onPrimaryContainer : scheme.onSecondaryContainer;
    final label = isMeal ? 'funds.meal'.tr() : 'funds.housing'.tr();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
