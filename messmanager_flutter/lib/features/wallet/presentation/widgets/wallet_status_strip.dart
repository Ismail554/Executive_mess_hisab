import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../home/presentation/state/home_notifier.dart';

/// Compact balance and housing due banner shown above Wallet actions.
class WalletStatusStrip extends ConsumerWidget {
  const WalletStatusStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(homeProvider.select((s) => s.snapshot));
    if (snapshot == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isBangla = context.isBangla;

    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StripMetric(
              label: 'home.estimated_available'.tr(),
              value: BdtMoneyFormatter.formatMinor(snapshot.estimatedAvailableMealPoisha, banglaDigits: isBangla),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: _StripMetric(
              label: 'home.posted_meal_balance'.tr(),
              value: BdtMoneyFormatter.formatMinor(snapshot.postedMealBalancePoisha, banglaDigits: isBangla),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: _StripMetric(
              label: 'home.housing_due'.tr(),
              value: BdtMoneyFormatter.formatMinor(snapshot.housingDuePoisha, banglaDigits: isBangla),
              highlightError: snapshot.housingDuePoisha > 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _StripMetric extends StatelessWidget {
  const _StripMetric({required this.label, required this.value, this.highlightError = false});

  final String label;
  final String value;
  final bool highlightError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
        SizedBox(height: 2.h),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            color: highlightError ? theme.colorScheme.error : null,
          ),
        ),
      ],
    );
  }
}
