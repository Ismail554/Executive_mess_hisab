import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/dhaka_date_formatter.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/utils/snackbar_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../meals/presentation/state/meals_notifier.dart';

/// One-tap Today/Tomorrow meal toggles displayed on Home with toast feedback.
class QuickMealCard extends ConsumerWidget {
  const QuickMealCard({super.key});

  String _isoOffset(int days) {
    final dhaka = DhakaDateFormatter.toDhaka(DateTime.now()).add(Duration(days: days));
    return '${dhaka.year}-${dhaka.month.toString().padLeft(2, '0')}-${dhaka.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(mealsProvider.select((s) => s.orders));
    final selectedDate = ref.watch(mealsProvider.select((s) => s.selectedDateIso));
    final isSubmitting = ref.watch(mealsProvider.select((s) => s.isSubmitting));
    final todayIso = _isoOffset(0);
    final tomorrowIso = _isoOffset(1);
    final activeDate = selectedDate == tomorrowIso ? tomorrowIso : todayIso;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('home.quick_meals'.tr(), style: context.textTheme.titleMedium)),
              ChoiceChip(
                label: Text('meals.today'.tr()),
                selected: activeDate == todayIso,
                onSelected: (_) {
                  Haptics.selection();
                  ref.read(mealsProvider.notifier).selectDate(todayIso);
                },
              ),
              SizedBox(width: 6.w),
              ChoiceChip(
                label: Text('meals.tomorrow'.tr()),
                selected: activeDate == tomorrowIso,
                onSelected: (_) {
                  Haptics.selection();
                  ref.read(mealsProvider.notifier).selectDate(tomorrowIso);
                },
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final slot in MealSlot.values)
                FilterChip(
                  label: Text('meals.${slot.name}'.tr()),
                  selected: orders.any(
                    (o) =>
                        o.dateIso == selectedDate &&
                        o.slot == slot &&
                        o.status != MealOrderStatus.cancelled &&
                        o.weightUnits > 0,
                  ),
                  onSelected: isSubmitting
                      ? null
                      : (selected) async {
                          Haptics.selection();
                          final err = await ref.read(mealsProvider.notifier).toggleSlot(slot, selected);
                          if (!context.mounted) return;
                          if (err != null) {
                            SnackbarService.showError(context, err.tr());
                          } else {
                            SnackbarService.showSuccess(context, 'meals.meal_updated'.tr());
                          }
                        },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
