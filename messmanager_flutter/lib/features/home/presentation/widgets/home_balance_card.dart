import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/motion/rolling_number.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/fund_badge.dart';

/// Displays an isolated Meal or Housing balance metric with animated [CountUpText].
class HomeBalanceCard extends StatelessWidget {
  const HomeBalanceCard({
    super.key,
    required this.title,
    required this.amountPoisha,
    required this.fundType,
    this.subtitle,
    this.isFeaturedHero = false,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final int amountPoisha;
  final FundType fundType;
  final String? subtitle;
  final bool isFeaturedHero;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBangla = context.isBangla;

    if (isFeaturedHero) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            image: DecorationImage(image: AssetImage(AppAssets.homeHeroBg), fit: BoxFit.cover),
          ),
          child: Container(
            padding: EdgeInsets.all(18.r),
            color: Colors.black.withValues(alpha: 0.14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.90)),
                      ),
                    ),
                    FundBadge(fundType: fundType),
                  ],
                ),
                SizedBox(height: 10.h),
                CountUpText(
                  value: amountPoisha.toDouble(),
                  from: 0,
                  format: (v) => BdtMoneyFormatter.formatMinor(v.round(), banglaDigits: isBangla),
                  style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 6.h),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: theme.textTheme.bodyMedium)),
              FundBadge(fundType: fundType),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: CountUpText(
                  value: amountPoisha.toDouble(),
                  from: 0,
                  format: (v) => BdtMoneyFormatter.formatMinor(v.round(), banglaDigits: isBangla),
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              if (actionLabel != null && onAction != null)
                FilledButton.tonal(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
            ],
          ),
          if (subtitle != null) ...[
            SizedBox(height: 4.h),
            Text(subtitle!, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
