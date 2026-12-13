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
import '../../../../core/providers/core_providers.dart';
import '../../../../core/state/view_status.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_offline_banner.dart';
import '../state/home_notifier.dart';
import '../widgets/home_balance_card.dart';
import '../widgets/home_shimmer.dart';
import '../widgets/quick_meal_card.dart';

/// Member Home tab showing meal toggles, separate Meal/Housing balances, and quick actions.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(homeProvider.select((s) => s.status));
    final snapshot = ref.watch(homeProvider.select((s) => s.snapshot));
    final errorKey = ref.watch(homeProvider.select((s) => s.errorKey));
    final isOffline = ref.watch(homeProvider.select((s) => s.isOffline));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('home.title'.tr()),
        actions: [
          TextButton(
            onPressed: () {
              final next = context.isBangla ? AppConstants.enLocale : AppConstants.bnLocale;
              context.setLocale(next);
            },
            child: Text(context.isBangla ? 'EN' : 'বাং'),
          ),
          IconButton(
            tooltip: 'common.theme'.tr(),
            onPressed: () {
              ref.read(themeModeControllerProvider.notifier).setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
            },
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(homeProvider.notifier).refresh(),
        child: switch (status) {
          ViewStatus.initial || ViewStatus.loading => const HomeShimmer(),
          ViewStatus.error => AppErrorState(
              message: (errorKey ?? 'errors.unknown').tr(),
              onRetry: () => ref.read(homeProvider.notifier).retry(),
            ),
          ViewStatus.empty => ListView(
              padding: EdgeInsets.all(16.r),
              children: [
                const QuickMealCard(),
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
              padding: EdgeInsets.all(16.r),
              children: [
                if (isOffline) ...[
                  AppOfflineBanner(onRetry: () => ref.read(homeProvider.notifier).retry()),
                  SizedBox(height: 12.h),
                ],
                const QuickMealCard(),
                SizedBox(height: 12.h),
                if (snapshot != null) ...[
                  HomeBalanceCard(
                    title: 'home.estimated_available'.tr(),
                    amountPoisha: snapshot.estimatedAvailableMealPoisha,
                    fundType: FundType.meal,
                    subtitle:
                        '${'home.posted_meal_balance'.tr()}: ${BdtMoneyFormatter.formatMinor(snapshot.postedMealBalancePoisha, banglaDigits: context.isBangla)} · ${'home.suggested_topup'.tr()}: ${BdtMoneyFormatter.formatMinor(snapshot.suggestedTopUpPoisha, banglaDigits: context.isBangla)}',
                  ),
                  SizedBox(height: 12.h),
                  HomeBalanceCard(
                    title: 'home.housing_due'.tr(),
                    amountPoisha: snapshot.housingDuePoisha,
                    fundType: FundType.housing,
                    subtitle: 'funds.separate_note'.tr(),
                  ),
                  SizedBox(height: 12.h),
                  AppCard(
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
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.go(AppRoutes.wallet),
                          icon: const Icon(Icons.add_card_outlined),
                          label: Text('wallet.deposit_topup'.tr(), overflow: TextOverflow.ellipsis),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.go(AppRoutes.bills),
                          icon: const Icon(Icons.receipt_long_outlined),
                          label: Text('nav.bills'.tr(), overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
        },
      ),
    );
  }
}
