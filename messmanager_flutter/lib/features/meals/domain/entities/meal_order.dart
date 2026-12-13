import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/domain/mess_enums.dart';

part 'meal_order.freezed.dart';
part 'meal_order.g.dart';

/// Meal order record with integer-scaled [weightUnits] (e.g. 50 = 0.5, 100 = 1.0).
@freezed
abstract class MealOrder with _$MealOrder {
  const MealOrder._();

  const factory MealOrder({
    required String id,
    required String messId,
    required String cycleId,
    required String uid,
    required String dateIso,
    required MealSlot slot,
    @Default(100) int weightUnits,
    @Default(0) int guestCount,
    @Default(MealOrderStatus.scheduled) MealOrderStatus status,
    DateTime? cutoffUtc,
  }) = _MealOrder;

  factory MealOrder.fromJson(Map<String, dynamic> json) => _$MealOrderFromJson(json);
}
