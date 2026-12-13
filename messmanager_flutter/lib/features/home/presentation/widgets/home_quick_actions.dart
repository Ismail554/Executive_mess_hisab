import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/motion/motion_kit.dart';
import '../../../bills/presentation/widgets/housing_payment_sheet.dart';
import '../../../wallet/presentation/widgets/bazar_invoice_sheet.dart';
import '../../../wallet/presentation/widgets/deposit_topup_sheet.dart';

/// 2x2 shortcut grid on Home for direct Deposit, Create Invoice, Pay Due, and Manager/Meals navigation.
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({
    super.key,
    required this.housingDuePoisha,
    required this.isManager,
  });

  final int housingDuePoisha;
  final bool isManager;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _QuickTile(
                icon: Icons.add_card_outlined,
                label: 'home.action_deposit'.tr(),
                tint: scheme.primary,
                onTap: () {
                  Haptics.tap();
                  showAppSheet<void>(context: context, builder: (_) => const DepositTopupSheet());
                },
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _QuickTile(
                icon: Icons.receipt_outlined,
                label: 'home.action_invoice'.tr(),
                tint: scheme.secondary,
                onTap: () {
                  Haptics.tap();
                  showAppSheet<void>(context: context, builder: (_) => const BazarInvoiceSheet());
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            Expanded(
              child: _QuickTile(
                icon: Icons.payments_outlined,
                label: 'home.action_pay_due'.tr(),
                tint: scheme.error,
                onTap: () {
                  Haptics.tap();
                  showAppSheet<void>(
                    context: context,
                    builder: (_) => HousingPaymentSheet(suggestedPoisha: housingDuePoisha),
                  );
                },
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _QuickTile(
                icon: isManager ? Icons.admin_panel_settings_outlined : Icons.restaurant_outlined,
                label: (isManager ? 'home.action_manager' : 'home.action_meals').tr(),
                tint: scheme.tertiary,
                onTap: () {
                  Haptics.tap();
                  if (isManager) {
                    context.push(AppRoutes.managerWorkspace);
                  } else {
                    context.go(AppRoutes.meals);
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.tint,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 11.h),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14.r,
              backgroundColor: tint.withValues(alpha: 0.14),
              child: Icon(icon, size: 16.r, color: tint),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
