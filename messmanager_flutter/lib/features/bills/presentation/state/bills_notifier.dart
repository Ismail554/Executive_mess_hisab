import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/state/view_status.dart';
import '../../../auth/presentation/state/auth_notifier.dart';
import '../../data/repositories/bills_repository_impl.dart';
import 'bills_state.dart';

part 'bills_notifier.g.dart';

@riverpod
class BillsNotifier extends _$BillsNotifier {
  @override
  BillsState build() {
    ref.watch(authProvider.select((s) => s.membership?.uid));
    Future<void>.microtask(load);
    return const BillsState(status: ViewStatus.loading);
  }

  String get _messId => ref.read(activeMessIdControllerProvider);
  String get _cycleId => ref.read(localStorageServiceProvider).getString(StorageKeys.activeCycleId) ?? '2026-12';

  Future<void> load() async {
    state = state.copyWith(status: ViewStatus.loading, errorKey: null);
    final result = await ref.read(billsRepositoryProvider).fetchMyBills(messId: _messId, cycleId: _cycleId);
    if (!ref.mounted) return;

    result.when(
      success: (bills) => state = state.copyWith(status: ViewStatus.success, bills: bills, errorKey: null),
      empty: (_) => state = state.copyWith(status: ViewStatus.empty, bills: const [], errorKey: null),
      error: (failure) => state = state.copyWith(
        status: ViewStatus.error,
        errorKey: ErrorMapper.localizationKey(failure),
      ),
    );
  }

  Future<String?> submitPayment({
    required String billId,
    required int amountPoisha,
    required String paymentMethod,
    required String transferReference,
  }) async {
    if (state.isSubmitting) return null;
    state = state.copyWith(isSubmitting: true);
    final res = await ref.read(billsRepositoryProvider).submitHousingPayment(
          messId: _messId,
          cycleId: _cycleId,
          billId: billId,
          amountPoisha: amountPoisha,
          paymentMethod: paymentMethod,
          transferReference: transferReference,
        );
    if (!ref.mounted) return null;
    state = state.copyWith(isSubmitting: false);
    return res.when(
      success: (_) {
        load();
        return null;
      },
      empty: (_) => null,
      error: (f) => ErrorMapper.localizationKey(f),
    );
  }
}
