import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bangla_numerals.dart';
import '../../../../core/formatting/dhaka_date_formatter.dart';
import '../../../../core/motion/motion_kit.dart';
import '../../../../core/state/view_status.dart';
import '../../../../core/utils/snackbar_service.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../domain/entities/meal_order.dart';
import '../state/meals_notifier.dart';
import '../widgets/meal_slot_card.dart';

/// Interactive Member Meals tab with staggered slot entrances and [RollingText] guest stepper.
class MealsPage extends ConsumerWidget {
  const MealsPage({super.key});

  String _isoOffset(int days) {
    final dhaka = DhakaDateFormatter.toDhaka(DateTime.now()).add(Duration(days: days));
    return '${dhaka.year}-${dhaka.month.toString().padLeft(2, '0')}-${dhaka.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(mealsProvider.select((s) => s.status));
    final selectedDate = ref.watch(mealsProvider.select((s) => s.selectedDateIso));
    final orders = ref.watch(mealsProvider.select((s) => s.orders));
    final isSubmitting = ref.watch(mealsProvider.select((s) => s.isSubmitting));
    final errorKey = ref.watch(mealsProvider.select((s) => s.errorKey));

    final todayIso = _isoOffset(0);
    final tomorrowIso = _isoOffset(1);
    final dayAfterIso = _isoOffset(2);
    final dayOrders = orders.where((o) => o.dateIso == selectedDate && o.status != MealOrderStatus.cancelled && o.weightUnits > 0);
    final activeMeals = dayOrders.length;
    final activeGuests = dayOrders.fold<int>(0, (sum, o) => sum + o.guestCount);
    final selectedValue = selectedDate == dayAfterIso ? dayAfterIso : (selectedDate == tomorrowIso ? tomorrowIso : todayIso);

    return Scaffold(
      appBar: AppBar(
        title: Text('meals.title'.tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.table_chart_outlined),
            onPressed: () => context.push(AppRoutes.settlementMatrix),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(mealsProvider.notifier).load(),
        child: StateSwitcher(
          stateKey: status,
          child: switch (status) {
            ViewStatus.initial || ViewStatus.loading => const AppListShimmer(itemCount: 3),
            ViewStatus.error => AppErrorState(
                message: (errorKey ?? 'errors.unknown').tr(),
                onRetry: () => ref.read(mealsProvider.notifier).load(),
              ),
            _ => ListView(
                padding: EdgeInsets.fromLTRB(16.r, 16.r, 16.r, GlassNavBar.reservedHeight(context)),
                children: [
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(value: todayIso, label: Text('meals.today'.tr())),
                      ButtonSegment(value: tomorrowIso, label: Text('meals.tomorrow'.tr())),
                      ButtonSegment(value: dayAfterIso, label: Text('meals.day_after'.tr())),
                    ],
                    selected: <String>{selectedValue},
                    onSelectionChanged: (set) {
                      Haptics.selection();
                      ref.read(mealsProvider.notifier).selectDate(set.first);
                    },
                  ),
                  SizedBox(height: 12.h),
                  Chip(
                    avatar: const Icon(Icons.restaurant_menu_rounded, size: 16),
                    label: Text(
                      '${'meals.active_summary'.tr()}: ${BanglaNumerals.format(activeMeals, bangla: context.isBangla)} · ${'meals.guests'.tr()}: ${BanglaNumerals.format(activeGuests, bangla: context.isBangla)}',
                    ),
                  ),
                  SizedBox(height: 12.h),
                  for (var i = 0; i < MealSlot.values.length; i++) ...[
                    Entrance(
                      index: i,
                      child: MealSlotCard(
                        slot: MealSlot.values[i],
                        order: _findOrder(orders, selectedDate, MealSlot.values[i]),
                        isSubmitting: isSubmitting,
                        onToggle: (enabled, guests) async {
                          Haptics.selection();
                          final err = await ref.read(mealsProvider.notifier).toggleSlot(
                                MealSlot.values[i],
                                enabled,
                                guestCount: guests,
                              );
                          if (!context.mounted) return;
                          if (err != null) SnackbarService.showError(context, err.tr());
                        },
                      ),
                    ),
                    SizedBox(height: 10.h),
                  ],
                ],
              ),
          },
        ),
      ),
    );
  }

  MealOrder? _findOrder(List<MealOrder> orders, String dateIso, MealSlot slot) {
    for (final order in orders) {
      if (order.dateIso == dateIso && order.slot == slot) return order;
    }
    return null;
  }
}
