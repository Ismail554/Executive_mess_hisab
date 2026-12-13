import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/bangla_numerals.dart';
import '../../../../core/motion/motion_kit.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/meal_order.dart';

/// Interactive card for toggling a single meal slot and guest count.
class MealSlotCard extends StatelessWidget {
  const MealSlotCard({
    super.key,
    required this.slot,
    required this.order,
    required this.isSubmitting,
    required this.onToggle,
  });

  final MealSlot slot;
  final MealOrder? order;
  final bool isSubmitting;
  final Future<void> Function(bool enabled, int guests) onToggle;

  @override
  Widget build(BuildContext context) {
    final enabled = order != null && order!.status != MealOrderStatus.cancelled && order!.weightUnits > 0;
    final guests = order?.guestCount ?? 0;
    final weightLabel = slot == MealSlot.breakfast ? 'meals.weight_half'.tr() : 'meals.weight_full'.tr();
    final isLocked = order?.status == MealOrderStatus.locked || order?.status == MealOrderStatus.chargeable;

    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${'meals.${slot.name}'.tr()} ($weightLabel)', style: context.textTheme.titleMedium),
                    SizedBox(height: 4.h),
                    Text(
                      '${order != null ? 'meals.status_${order!.status.name}'.tr() : 'meals.status_cancelled'.tr()} · ${'meals.cutoff_${slot.name}'.tr()}',
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Switch(
                value: enabled,
                onChanged: (isSubmitting || isLocked) ? null : (val) => onToggle(val, guests),
              ),
            ],
          ),
          AnimatedSize(
            duration: Motion.of(context, Motion.base),
            curve: Motion.standard,
            child: enabled
                ? Column(
                    children: [
                      const Divider(height: 16),
                      Row(
                        children: [
                          Text('meals.guests'.tr(), style: context.textTheme.bodyMedium),
                          const Spacer(),
                          IconButton(
                            onPressed: (isSubmitting || isLocked || guests <= 0) ? null : () => onToggle(true, guests - 1),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          RollingText(
                            BanglaNumerals.format(guests, bangla: context.isBangla),
                            style: context.textTheme.titleMedium,
                          ),
                          IconButton(
                            onPressed: (isSubmitting || isLocked) ? null : () => onToggle(true, guests + 1),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
