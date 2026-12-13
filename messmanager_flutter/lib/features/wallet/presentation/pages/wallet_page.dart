import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/motion/motion_kit.dart';
import '../../../../core/state/view_status.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../auth/presentation/state/auth_notifier.dart';
import '../state/wallet_notifier.dart';
import '../widgets/bazar_invoice_sheet.dart';
import '../widgets/deposit_topup_sheet.dart';
import '../widgets/payment_logs_view.dart';
import '../widgets/refund_choice_sheet.dart';
import '../widgets/wallet_lists.dart';
import '../widgets/wallet_status_strip.dart';

/// Member Wallet tab with live status strip, payment logs, advances, and shared bazar.
class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(walletProvider.select((s) => s.status));
    final submissions = ref.watch(walletProvider.select((s) => s.submissions));
    final advances = ref.watch(walletProvider.select((s) => s.advances));
    final sharedBazar = ref.watch(walletProvider.select((s) => s.sharedBazar));
    final errorKey = ref.watch(walletProvider.select((s) => s.errorKey));
    final currentUid = ref.watch(authProvider.select((s) => s.membership?.uid));

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('wallet.title'.tr()),
          bottom: TabBar(
            tabs: [
              Tab(text: 'wallet.tab_payment_logs'.tr()),
              Tab(text: 'wallet.tab_advances'.tr()),
              Tab(text: 'wallet.tab_shared_bazar'.tr()),
            ],
          ),
        ),
        body: Column(
          children: [
            const WalletStatusStrip(),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
              child: Row(
                children: [
                  FilledButton.tonalIcon(
                    onPressed: () => showAppSheet<void>(context: context, builder: (_) => const DepositTopupSheet()),
                    icon: const Icon(Icons.add_card_outlined),
                    label: Text('wallet.deposit_topup'.tr()),
                  ),
                  SizedBox(width: 8.w),
                  FilledButton.tonalIcon(
                    onPressed: () => showAppSheet<void>(context: context, builder: (_) => const BazarInvoiceSheet()),
                    icon: const Icon(Icons.shopping_basket_outlined),
                    label: Text('wallet.create_invoice'.tr()),
                  ),
                  SizedBox(width: 8.w),
                  OutlinedButton(
                    onPressed: () => showAppSheet<void>(context: context, builder: (_) => const RefundChoiceSheet()),
                    child: Text('wallet.refund_choice'.tr()),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StateSwitcher(
                stateKey: status,
                child: switch (status) {
                  ViewStatus.initial || ViewStatus.loading => const AppListShimmer(),
                  ViewStatus.error => AppErrorState(
                      message: (errorKey ?? 'errors.unknown').tr(),
                      onRetry: () => ref.read(walletProvider.notifier).load(),
                    ),
                  _ => TabBarView(
                      children: [
                        PaymentLogsView(
                          items: submissions,
                          currentUid: currentUid,
                          onRefresh: () => ref.read(walletProvider.notifier).load(),
                        ),
                        AdvancesList(items: advances, onRefresh: () => ref.read(walletProvider.notifier).load()),
                        SharedBazarList(items: sharedBazar, onRefresh: () => ref.read(walletProvider.notifier).load()),
                      ],
                    ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
