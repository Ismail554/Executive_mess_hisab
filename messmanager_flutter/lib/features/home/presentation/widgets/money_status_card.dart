import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/domain/entities/mess_membership.dart';
import '../../domain/entities/member_home_snapshot.dart';

/// Displays current member role, cycle status badge, and Meal Fund cash/spend summary.
class MoneyStatusCard extends StatelessWidget {
  const MoneyStatusCard({
    super.key,
    required this.snapshot,
    this.membership,
  });

  final MemberHomeSnapshot snapshot;
  final MessMembership? membership;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isBangla = context.isBangla;

    final hasDue = snapshot.housingDuePoisha > 0 || snapshot.estimatedAvailableMealPoisha < 0;
    final needsTopUp = snapshot.suggestedTopUpPoisha > 0;
    final (statusKey, badgeBg, badgeFg) = hasDue
        ? ('home.status_due', scheme.error.withValues(alpha: 0.12), scheme.error)
        : needsTopUp
            ? ('home.status_low', scheme.tertiary.withValues(alpha: 0.14), scheme.tertiary)
            : ('home.status_healthy', scheme.primary.withValues(alpha: 0.12), scheme.primary);

    final memberName =
        (membership?.displayName.trim().isNotEmpty ?? false) ? membership!.displayName : 'home.member_guest'.tr();
    final rolePrefix = (membership?.hasOperationalWorkspace ?? false) ? '${'home.role_manager'.tr()} · ' : '';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18.r,
                backgroundColor: scheme.primaryContainer,
                child: Icon(Icons.account_balance_wallet_outlined, size: 18.r, color: scheme.onPrimaryContainer),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(memberName, style: theme.textTheme.titleMedium, overflow: TextOverflow.ellipsis),
                    Text('$rolePrefix${'home.money_status'.tr()} · ${snapshot.cycleId}', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(20.r)),
                child: Text(
                  statusKey.tr(),
                  style: theme.textTheme.labelSmall?.copyWith(color: badgeFg, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Expanded(
                child: _MetricItem(
                  label: 'home.posted_meal_balance'.tr(),
                  value: BdtMoneyFormatter.formatMinor(snapshot.postedMealBalancePoisha, banglaDigits: isBangla),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _MetricItem(
                  label: 'home.meal_spent'.tr(),
                  value: BdtMoneyFormatter.formatMinor(snapshot.estimatedMealLiabilityPoisha, banglaDigits: isBangla),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _MetricItem(
                  label: 'home.suggested_topup'.tr(),
                  value: BdtMoneyFormatter.formatMinor(snapshot.suggestedTopUpPoisha, banglaDigits: isBangla),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  const _MetricItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(label, style: theme.textTheme.labelSmall, maxLines: 1),
        ),
        SizedBox(height: 3.h),
        Text(value, style: theme.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
