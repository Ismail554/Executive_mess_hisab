import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/formatting/dhaka_date_formatter.dart';
import '../../../../core/widgets/fund_badge.dart';
import '../../domain/entities/wallet_submission.dart';

/// Bottom sheet displaying full receipt metadata for a single payment or bazar log.
class PaymentLogDetailSheet extends StatelessWidget {
  const PaymentLogDetailSheet({super.key, required this.item});

  final WalletSubmission item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isBangla = context.isBangla;
    final (badgeBg, badgeFg) = switch (item.status) {
      SubmissionStatus.approved || SubmissionStatus.adjustedApproved => (scheme.primary.withValues(alpha: 0.12), scheme.primary),
      SubmissionStatus.rejected || SubmissionStatus.reversed => (scheme.error.withValues(alpha: 0.12), scheme.error),
      _ => (scheme.tertiary.withValues(alpha: 0.14), scheme.tertiary),
    };
    final submittedStr = item.submittedAtUtc == null
        ? '—'
        : '${DhakaDateFormatter.formatDate(item.submittedAtUtc!, banglaDigits: isBangla)} · ${DhakaDateFormatter.formatTime(item.submittedAtUtc!, banglaDigits: isBangla)}';
    final displayTitle = (item.title?.trim().isNotEmpty ?? false) ? item.title!.trim() : 'wallet.type_${item.type.name}'.tr();

    return Padding(
      padding: EdgeInsets.fromLTRB(20.r, 20.r, 20.r, MediaQuery.viewInsetsOf(context).bottom + 24.r),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('wallet.payment_details'.tr(), style: theme.textTheme.titleLarge)),
                FundBadge(fundType: item.fundType),
              ],
            ),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 6.h,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(14.r)),
                  child: Text(
                    'wallet.status_${item.status.name}'.tr(),
                    style: theme.textTheme.labelSmall?.copyWith(color: badgeFg, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(displayTitle, style: theme.textTheme.titleMedium),
              ],
            ),
            const Divider(height: 24),
            _DetailRow(
              label: 'wallet.detail_member'.tr(),
              value: item.memberName.trim().isNotEmpty ? item.memberName : (item.uid.isNotEmpty ? item.uid : '—'),
            ),
            _DetailRow(
              label: 'wallet.detail_original_amount'.tr(),
              value: BdtMoneyFormatter.formatMinor(item.originalAmountPoisha, banglaDigits: isBangla),
            ),
            if (item.approvedAmountPoisha != null)
              _DetailRow(
                label: 'wallet.detail_approved_amount'.tr(),
                value: BdtMoneyFormatter.formatMinor(item.approvedAmountPoisha!, banglaDigits: isBangla),
              ),
            if (item.paymentMethod?.trim().isNotEmpty ?? false)
              _DetailRow(label: 'wallet.detail_method'.tr(), value: item.paymentMethod!.trim()),
            if (item.transferReference?.trim().isNotEmpty ?? false)
              _DetailRow(label: 'wallet.detail_reference'.tr(), value: item.transferReference!.trim()),
            if (item.fundingSource != null)
              _DetailRow(label: 'wallet.funding_source'.tr(), value: item.fundingSource!.name),
            _DetailRow(label: 'wallet.detail_time'.tr(), value: submittedStr),
            if (item.reason?.trim().isNotEmpty ?? false)
              _DetailRow(label: 'wallet.detail_note'.tr(), value: item.reason!.trim()),
            _DetailRow(label: 'wallet.detail_id'.tr(), value: item.id),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132.w,
            child: Text(label, style: theme.textTheme.bodySmall),
          ),
          Expanded(
            child: Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
