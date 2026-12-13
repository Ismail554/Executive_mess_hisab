import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/firebase/callable_functions.dart';
import '../../../../core/firebase/callable_gateway.dart';
import '../../../../core/firebase/firestore_paths.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/meal_order.dart';
import '../../domain/repositories/meals_repository.dart';

part 'meals_repository_impl.g.dart';

class MealsRepositoryImpl implements MealsRepository {
  MealsRepositoryImpl({required this.firebaseReady, required this.gateway});

  final bool firebaseReady;
  final CallableGateway gateway;

  @override
  Future<Result<List<MealOrder>>> fetchMyMeals({
    required String messId,
    required String cycleId,
  }) async {
    if (!firebaseReady || cycleId.isEmpty) return const Result.empty();
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return const Result.empty();

      final snapshot = await FirebaseFirestore.instance
          .collection(FirestorePaths.mealOrdersCol(messId, cycleId))
          .where('uid', isEqualTo: user.uid)
          .orderBy('dateIso', descending: true)
          .limit(30)
          .get();

      if (snapshot.docs.isEmpty) return const Result.empty();
      final items = snapshot.docs
          .map((doc) => MealOrder.fromJson(<String, dynamic>{'id': doc.id, 'messId': messId, 'cycleId': cycleId, ...doc.data()}))
          .toList();
      return Result.success(items);
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> scheduleMeal({
    required String messId,
    required String cycleId,
    required String dateIso,
    required MealSlot slot,
    required bool enabled,
    int guestCount = 0,
  }) async {
    try {
      await gateway.call(
        CallableFunctions.scheduleMeal,
        messId: messId,
        payload: <String, dynamic>{
          'cycleId': cycleId,
          'dateIso': dateIso,
          'slot': slot.name,
          'enabled': enabled,
          'guestCount': guestCount,
        },
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }
}

@Riverpod(keepAlive: true)
MealsRepository mealsRepository(Ref ref) {
  return MealsRepositoryImpl(
    firebaseReady: ref.watch(firebaseReadyProvider),
    gateway: ref.watch(callableGatewayProvider),
  );
}
