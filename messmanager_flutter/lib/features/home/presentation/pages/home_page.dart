import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/formatting/dhaka_date_formatter.dart';
import '../../../../core/motion/motion_kit.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/state/view_status.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_offline_banner.dart';
import '../../../auth/presentation/state/auth_notifier.dart';
import '../../../bills/presentation/widgets/housing_payment_sheet.dart';
import '../state/home_notifier.dart';
import '../widgets/home_balance_card.dart';
import '../widgets/home_quick_actions.dart';
import '../widgets/home_shimmer.dart';
import '../widgets/money_status_card.dart';
import '../widgets/quick_meal_card.dart';

/// Member Home tab with money status, hero balance, quick actions, and meal toggles.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(homeProvider.select((s) => s.status));
    final snapshot = ref.watch(homeProvider.select((s) => s.snapshot));
    final errorKey = ref.watch(homeProvider.select((s) => s.errorKey));
    final isOffline = ref.watch(homeProvider.select((s) => s.isOffline));
    final membership = ref.watch(authProvider.select((s) => s.membership));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomPad = GlassNavBar.reservedHeight(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('home.title'.tr()),
        actions: [
          IconButton(
            tooltip: 'settlement.title'.tr(),
            onPressed: () {
              Haptics.tap();
              context.push(AppRoutes.settlementMatrix);
            },
            icon: const Icon(Icons.table_chart_outlined),
          ),
          TextButton(
            onPressed: () {
              Haptics.selection();
              context.setLocale(context.isBangla ? AppConstants.enLocale : AppConstants.bnLocale);
            },
            child: Text(context.isBangla ? 'EN' : 'বাং'),
          ),
          IconButton(
            tooltip: 'common.theme'.tr(),
            onPressed: () {
              Haptics.selection();
              ref.read(themeModeControllerProvider.notifier).setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
            },
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(homeProvider.notifier).refresh(),
        child: StateSwitcher(
          stateKey: status,
          child: switch (status) {
            ViewStatus.initial || ViewStatus.loading => const HomeShimmer(),
            ViewStatus.error => AppErrorState(
                message: (errorKey ?? 'errors.unknown').tr(),
                onRetry: () => ref.read(homeProvider.notifier).retry(),
              ),
            ViewStatus.empty => ListView(
                padding: EdgeInsets.fromLTRB(16.r, 16.r, 16.r, bottomPad),
                children: [
                  const Entrance(index: 0, child: QuickMealCard()),
                  SizedBox(height: 16.h),
                  AppEmptyState(
                    title: 'home.empty_title'.tr(),
                    subtitle: 'home.empty_subtitle'.tr(),
                    icon: Icons.home_work_outlined,
                    onAction: () => ref.read(homeProvider.notifier).refresh(),
                  ),
                ],
              ),
            _ => ListView(
                padding: EdgeInsets.fromLTRB(16.r, 16.r, 16.r, bottomPad),
                children: [
                  if (isOffline) ...[
                    Entrance(
                      index: 0,
                      child: AppOfflineBanner(onRetry: () => ref.read(homeProvider.notifier).retry()),
                    ),
                    SizedBox(height: 12.h),
                  ],
                  if (snapshot != null) ...[
                    Entrance(index: 0, child: MoneyStatusCard(snapshot: snapshot, membership: membership)),
                    SizedBox(height: 12.h),
                    Entrance(
                      index: 1,
                      child: HomeBalanceCard(
                        title: 'home.estimated_available'.tr(),
                        amountPoisha: snapshot.estimatedAvailableMealPoisha,
                        fundType: FundType.meal,
                        isFeaturedHero: true,
                        subtitle:
                            '${'home.posted_meal_balance'.tr()}: ${BdtMoneyFormatter.formatMinor(snapshot.postedMealBalancePoisha, banglaDigits: context.isBangla)} · ${'home.suggested_topup'.tr()}: ${BdtMoneyFormatter.formatMinor(snapshot.suggestedTopUpPoisha, banglaDigits: context.isBangla)}',
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Entrance(
                      index: 2,
                      child: HomeQuickActions(
                        housingDuePoisha: snapshot.housingDuePoisha,
                        isManager: membership?.hasOperationalWorkspace ?? false,
                      ),
                    ),
                    SizedBox(height: 12.h),
                  ],
                  const Entrance(index: 3, child: QuickMealCard()),
                  if (snapshot != null) ...[
                    SizedBox(height: 12.h),
                    Entrance(
                      index: 4,
                      child: HomeBalanceCard(
                        title: 'home.housing_due'.tr(),
                        amountPoisha: snapshot.housingDuePoisha,
                        fundType: FundType.housing,
                        subtitle: 'funds.separate_note'.tr(),
                        actionLabel: snapshot.housingDuePoisha > 0 ? 'home.action_pay_due'.tr() : null,
                        onAction: snapshot.housingDuePoisha > 0
                            ? () {
                                Haptics.tap();
                                showAppSheet<void>(
                                  context: context,
                                  builder: (_) => HousingPaymentSheet(suggestedPoisha: snapshot.housingDuePoisha),
                                );
                              }
                            : null,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Entrance(
                      index: 5,
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('home.provisional_rate'.tr(), style: context.textTheme.bodyMedium),
                            SizedBox(height: 6.h),
                            Text(
                              '${BdtMoneyFormatter.formatMinor(snapshot.provisionalMealRatePoisha, banglaDigits: context.isBangla)} (${'common.provisional'.tr()})',
                              style: context.textTheme.titleMedium,
                            ),
                            if (snapshot.nextMealCutoffUtc != null) ...[
                              SizedBox(height: 8.h),
                              Text(
                                '${'home.next_cutoff'.tr()}: ${DhakaDateFormatter.formatTime(snapshot.nextMealCutoffUtc!, banglaDigits: context.isBangla)}',
                                style: context.textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Entrance(
                      index: 6,
                      child: AppCard(
                        onTap: () {
                          Haptics.tap();
                          context.go(AppRoutes.wallet);
                        },
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.history_rounded),
                          title: Text('home.view_payment_logs'.tr()),
                          trailing: const Icon(Icons.chevron_right),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
          },
        ),
      ),
    );
  }
}
