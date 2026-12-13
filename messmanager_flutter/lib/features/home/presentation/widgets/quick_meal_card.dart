import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/utils/snackbar_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../meals/presentation/state/meals_notifier.dart';

/// One-tap meal toggles displayed on the Home screen with tactile selection haptics.
class QuickMealCard extends ConsumerWidget {
  const QuickMealCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(mealsProvider.select((s) => s.orders));
    final selectedDate = ref.watch(mealsProvider.select((s) => s.selectedDateIso));
    final isSubmitting = ref.watch(mealsProvider.select((s) => s.isSubmitting));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('home.quick_meals'.tr(), style: context.textTheme.titleMedium),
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
                          if (err != null) SnackbarService.showError(context, err.tr());
                        },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
