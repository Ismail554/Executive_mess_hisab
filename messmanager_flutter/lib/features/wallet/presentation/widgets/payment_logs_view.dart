import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bangla_numerals.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/formatting/dhaka_date_formatter.dart';
import '../../../../core/motion/motion_kit.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/fund_badge.dart';
import '../../domain/entities/wallet_submission.dart';
import 'payment_log_detail_sheet.dart';

enum _LogCategory { all, deposits, housing, invoices, pending }

/// Interactive list of all mess payment logs with scope/category filters and detail sheets.
class PaymentLogsView extends StatefulWidget {
  const PaymentLogsView({super.key, required this.items, required this.currentUid, required this.onRefresh});

  final List<WalletSubmission> items;
  final String? currentUid;
  final Future<void> Function() onRefresh;

  @override
  State<PaymentLogsView> createState() => _PaymentLogsViewState();
}

class _PaymentLogsViewState extends State<PaymentLogsView> {
  bool _onlyMine = false;
  _LogCategory _category = _LogCategory.all;

  List<WalletSubmission> get _filtered => widget.items.where((item) {
        if (_onlyMine && widget.currentUid != null && item.uid != widget.currentUid) return false;
        return switch (_category) {
          _LogCategory.all => true,
          _LogCategory.deposits => item.type == SubmissionType.depositTopup,
          _LogCategory.housing => item.type == SubmissionType.housingPayment,
          _LogCategory.invoices => item.type == SubmissionType.bazarExpense,
          _LogCategory.pending => item.status == SubmissionStatus.pending || item.status == SubmissionStatus.needsClarification,
        };
      }).toList();

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final totalPoisha = filtered.fold<int>(0, (sum, e) => sum + (e.approvedAmountPoisha ?? e.originalAmountPoisha));
    final isBangla = context.isBangla;

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
          child: Row(
            children: [
              ChoiceChip(label: Text('wallet.filter_all_mess'.tr()), selected: !_onlyMine, onSelected: (_) => setState(() => _onlyMine = false)),
              SizedBox(width: 6.w),
              ChoiceChip(label: Text('wallet.filter_mine'.tr()), selected: _onlyMine, onSelected: (_) => setState(() => _onlyMine = true)),
              SizedBox(width: 10.w),
              for (final cat in _LogCategory.values) ...[
                ChoiceChip(
                  label: Text(_categoryKey(cat).tr()),
                  selected: _category == cat,
                  onSelected: (_) {
                    Haptics.selection();
                    setState(() => _category = cat);
                  },
                ),
                SizedBox(width: 6.w),
              ],
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          child: Row(
            children: [
              Text(
                '${'wallet.logs_summary'.tr()}: ${BanglaNumerals.format(filtered.length, bangla: isBangla)}',
                style: context.textTheme.labelMedium,
              ),
              const Spacer(),
              Text(
                BdtMoneyFormatter.formatMinor(totalPoisha, banglaDigits: isBangla),
                style: context.textTheme.titleSmall,
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? AppEmptyState(title: 'wallet.empty_title'.tr(), subtitle: 'wallet.empty_subtitle'.tr(), svgAsset: AppAssets.emptyWalletSvg, onAction: widget.onRefresh)
              : RefreshIndicator(
                  onRefresh: widget.onRefresh,
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(16.r, 8.r, 16.r, GlassNavBar.reservedHeight(context)),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => SizedBox(height: 10.h),
                    itemBuilder: (ctx, i) => Entrance(index: i, child: _PaymentLogCard(item: filtered[i])),
                  ),
                ),
        ),
      ],
    );
  }

  String _categoryKey(_LogCategory cat) => switch (cat) {
        _LogCategory.all => 'wallet.filter_all',
        _LogCategory.deposits => 'wallet.filter_deposits',
        _LogCategory.housing => 'wallet.filter_housing',
        _LogCategory.invoices => 'wallet.filter_invoices',
        _LogCategory.pending => 'wallet.filter_pending',
      };
}

class _PaymentLogCard extends StatelessWidget {
  const _PaymentLogCard({required this.item});

  final WalletSubmission item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isBangla = context.isBangla;
    final (icon, iconTint) = switch (item.type) {
      SubmissionType.depositTopup => (Icons.add_card_outlined, scheme.primary),
      SubmissionType.housingPayment => (Icons.home_work_outlined, scheme.secondary),
      SubmissionType.bazarExpense => (Icons.shopping_basket_outlined, scheme.tertiary),
      SubmissionType.refundRequest => (Icons.currency_exchange_rounded, scheme.error),
    };
    final (badgeBg, badgeFg) = switch (item.status) {
      SubmissionStatus.approved || SubmissionStatus.adjustedApproved => (scheme.primary.withValues(alpha: 0.12), scheme.primary),
      SubmissionStatus.rejected || SubmissionStatus.reversed => (scheme.error.withValues(alpha: 0.12), scheme.error),
      _ => (scheme.tertiary.withValues(alpha: 0.14), scheme.tertiary),
    };
    final title = (item.title?.trim().isNotEmpty ?? false) ? item.title!.trim() : 'wallet.type_${item.type.name}'.tr();
    final actor = item.memberName.trim().isNotEmpty ? item.memberName.trim() : item.uid;
    final method = item.paymentMethod?.trim() ?? '';
    final dateStr = item.submittedAtUtc == null ? '' : DhakaDateFormatter.formatDate(item.submittedAtUtc!, banglaDigits: isBangla);
    final meta = [actor, method, dateStr].where((s) => s.isNotEmpty).join(' · ');

    return AppCard(
      onTap: () {
        Haptics.tap();
        showAppSheet<void>(context: context, builder: (_) => PaymentLogDetailSheet(item: item));
      },
      child: Row(
        children: [
          CircleAvatar(
            radius: 18.r,
            backgroundColor: iconTint.withValues(alpha: 0.12),
            child: Icon(icon, size: 18.r, color: iconTint),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (meta.isNotEmpty) Text(meta, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                SizedBox(height: 4.h),
                Wrap(
                  spacing: 6.w,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                      decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(10.r)),
                      child: Text(
                        'wallet.status_${item.status.name}'.tr(),
                        style: theme.textTheme.labelSmall?.copyWith(color: badgeFg, fontWeight: FontWeight.w700),
                      ),
                    ),
                    FundBadge(fundType: item.fundType),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            BdtMoneyFormatter.formatMinor(item.approvedAmountPoisha ?? item.originalAmountPoisha, banglaDigits: isBangla),
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
