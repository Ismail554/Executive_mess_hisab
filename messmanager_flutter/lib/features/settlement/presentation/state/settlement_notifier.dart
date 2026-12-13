import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/state/view_status.dart';
import '../../../auth/presentation/state/auth_notifier.dart';
import '../../data/repositories/settlement_repository_impl.dart';
import '../../domain/entities/settlement_models.dart';

part 'settlement_notifier.g.dart';

class SettlementState {
  const SettlementState({
    this.status = ViewStatus.initial,
    this.matrix,
    this.isSubmitting = false,
    this.errorKey,
  });

  final ViewStatus status;
  final CycleSettlementMatrix? matrix;
  final bool isSubmitting;
  final String? errorKey;

  SettlementState copyWith({
    ViewStatus? status,
    CycleSettlementMatrix? matrix,
    bool? isSubmitting,
    String? errorKey,
  }) =>
      SettlementState(
        status: status ?? this.status,
        matrix: matrix ?? this.matrix,
        isSubmitting: isSubmitting ?? this.isSubmitting,
        errorKey: errorKey,
      );
}

@riverpod
class SettlementNotifier extends _$SettlementNotifier {
  @override
  SettlementState build() {
    ref.watch(authProvider.select((s) => s.membership?.uid));
    Future<void>.microtask(() => load());
    return const SettlementState(status: ViewStatus.loading);
  }

  String get _messId => ref.read(activeMessIdControllerProvider);
  String get _cycleId => ref.read(localStorageServiceProvider).getString(StorageKeys.activeCycleId) ?? '2026-12';

  Future<void> load({bool recompute = false}) async {
    state = state.copyWith(status: ViewStatus.loading, errorKey: null);
    final res = await ref.read(settlementRepositoryProvider).fetchSettlementMatrix(
          messId: _messId,
          cycleId: _cycleId,
          recompute: recompute,
        );
    if (!ref.mounted) return;
    res.when(
      success: (matrix) => state = state.copyWith(status: ViewStatus.success, matrix: matrix),
      empty: (_) => state = state.copyWith(status: ViewStatus.empty),
      error: (f) => state = state.copyWith(status: ViewStatus.error, errorKey: ErrorMapper.localizationKey(f)),
    );
  }

  Future<String?> createEvent({required String title, required String dateIso, String notes = ''}) async {
    if (state.isSubmitting) return null;
    state = state.copyWith(isSubmitting: true);
    final res = await ref.read(settlementRepositoryProvider).createSpecialEvent(
          messId: _messId,
          cycleId: _cycleId,
          title: title,
          eventDateIso: dateIso,
          notes: notes,
        );
    if (!ref.mounted) return null;
    state = state.copyWith(isSubmitting: false);
    return res.when(
      success: (_) {
        load(recompute: true);
        return null;
      },
      empty: (_) => null,
      error: (f) => ErrorMapper.localizationKey(f),
    );
  }

  Future<String?> addEventEntry({
    required String eventId,
    required String entryType,
    String memberName = '',
    String itemName = '',
    required int amountPoisha,
  }) async {
    if (state.isSubmitting) return null;
    state = state.copyWith(isSubmitting: true);
    final res = await ref.read(settlementRepositoryProvider).recordSpecialEventEntry(
          messId: _messId,
          eventId: eventId,
          entryType: entryType,
          memberName: memberName,
          itemName: itemName,
          amountPoisha: amountPoisha,
        );
    if (!ref.mounted) return null;
    state = state.copyWith(isSubmitting: false);
    return res.when(
      success: (_) {
        load(recompute: true);
        return null;
      },
      empty: (_) => null,
      error: (f) => ErrorMapper.localizationKey(f),
    );
  }
}
