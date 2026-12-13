import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/fund_badge.dart';

/// Displays an isolated Meal or Housing balance metric in integer `poisha`.
class HomeBalanceCard extends StatelessWidget {
  const HomeBalanceCard({
    super.key,
    required this.title,
    required this.amountPoisha,
    required this.fundType,
    this.subtitle,
  });

  final String title;
  final int amountPoisha;
  final FundType fundType;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatted = BdtMoneyFormatter.formatMinor(amountPoisha, banglaDigits: context.isBangla);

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
          Text(formatted, style: theme.textTheme.headlineSmall),
          if (subtitle != null) ...[
            SizedBox(height: 4.h),
            Text(subtitle!, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
