import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/formatting/dhaka_date_formatter.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/state/view_status.dart';
import '../../../auth/presentation/state/auth_notifier.dart';
import '../../data/repositories/meals_repository_impl.dart';
import '../../domain/entities/meal_order.dart';
import 'meals_state.dart';

part 'meals_notifier.g.dart';

@riverpod
class MealsNotifier extends _$MealsNotifier {
  @override
  MealsState build() {
    ref.watch(authProvider.select((s) => s.membership?.uid));
    final today = _dhakaDateIso(DateTime.now());
    Future<void>.microtask(load);
    return MealsState(status: ViewStatus.loading, selectedDateIso: today);
  }

  Future<void> load() async {
    state = state.copyWith(status: ViewStatus.loading, errorKey: null);
    final messId = ref.read(activeMessIdControllerProvider);
    final cycleId = ref.read(localStorageServiceProvider).getString(StorageKeys.activeCycleId) ?? '2026-12';
    final result = await ref.read(mealsRepositoryProvider).fetchMyMeals(messId: messId, cycleId: cycleId);
    if (!ref.mounted) return;

    result.when(
      success: (orders) => state = state.copyWith(status: ViewStatus.success, orders: orders, errorKey: null),
      empty: (_) => state = state.copyWith(status: ViewStatus.empty, orders: const [], errorKey: null),
      error: (failure) => state = state.copyWith(
        status: ViewStatus.error,
        errorKey: ErrorMapper.localizationKey(failure),
      ),
    );
  }

  void selectDate(String dateIso) {
    if (state.selectedDateIso != dateIso) {
      state = state.copyWith(selectedDateIso: dateIso);
    }
  }

  Future<String?> toggleSlot(MealSlot slot, bool enabled, {int? guestCount}) async {
    if (state.isSubmitting) return null;
    state = state.copyWith(isSubmitting: true);

    final messId = ref.read(activeMessIdControllerProvider);
    final cycleId = ref.read(localStorageServiceProvider).getString(StorageKeys.activeCycleId) ?? '2026-12';
    final existing = orderForSelectedDate(slot);
    final result = await ref.read(mealsRepositoryProvider).scheduleMeal(
          messId: messId,
          cycleId: cycleId,
          dateIso: state.selectedDateIso,
          slot: slot,
          enabled: enabled,
          guestCount: guestCount ?? existing?.guestCount ?? 0,
        );
    if (!ref.mounted) return null;

    state = state.copyWith(isSubmitting: false);
    return result.when(
      success: (_) {
        load();
        return null;
      },
      empty: (_) => null,
      error: (failure) => ErrorMapper.localizationKey(failure),
    );
  }

  MealOrder? orderForSelectedDate(MealSlot slot) {
    for (final order in state.orders) {
      if (order.dateIso == state.selectedDateIso && order.slot == slot) {
        return order;
      }
    }
    return null;
  }

  static String _dhakaDateIso(DateTime instant) {
    final dhaka = DhakaDateFormatter.toDhaka(instant);
    final m = dhaka.month.toString().padLeft(2, '0');
    final d = dhaka.day.toString().padLeft(2, '0');
    return '${dhaka.year}-$m-$d';
  }
}
