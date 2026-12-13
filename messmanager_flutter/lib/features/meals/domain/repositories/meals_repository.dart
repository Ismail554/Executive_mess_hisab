import '../../../../core/domain/mess_enums.dart';
import '../../../../core/utils/result.dart';
import '../entities/meal_order.dart';

/// Contract for reading scoped meal orders and mutating meals via callable functions.
abstract interface class MealsRepository {
  Future<Result<List<MealOrder>>> fetchMyMeals({required String messId, required String cycleId});

  Future<Result<void>> scheduleMeal({
    required String messId,
    required String cycleId,
    required String dateIso,
    required MealSlot slot,
    required bool enabled,
    int guestCount = 0,
  });
}
