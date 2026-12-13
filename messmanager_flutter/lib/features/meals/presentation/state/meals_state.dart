import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/state/view_status.dart';
import '../../domain/entities/meal_order.dart';

part 'meals_state.freezed.dart';

@freezed
abstract class MealsState with _$MealsState {
  const factory MealsState({
    @Default(ViewStatus.loading) ViewStatus status,
    @Default('') String selectedDateIso,
    @Default(<MealOrder>[]) List<MealOrder> orders,
    @Default(false) bool isSubmitting,
    String? errorKey,
  }) = _MealsState;
}
