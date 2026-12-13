import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/formatting/dhaka_date_formatter.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/state/view_status.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/presentation/state/auth_notifier.dart';
import '../../data/repositories/wallet_repository_impl.dart';
import '../../domain/entities/bazar_advance.dart';
import '../../domain/entities/shared_bazar_item.dart';
import '../../domain/entities/wallet_submission.dart';
import 'wallet_state.dart';

part 'wallet_notifier.g.dart';

@riverpod
class WalletNotifier extends _$WalletNotifier {
  @override
  WalletState build() {
    ref.watch(authProvider.select((s) => s.membership?.uid));
    Future<void>.microtask(load);
    return const WalletState(status: ViewStatus.loading);
  }

  String get _messId => ref.read(activeMessIdControllerProvider);
  String get _cycleId => ref.read(localStorageServiceProvider).getString(StorageKeys.activeCycleId) ?? '2026-12';

  Future<void> load() async {
    state = state.copyWith(status: ViewStatus.loading, errorKey: null);
    final repo = ref.read(walletRepositoryProvider);
    final results = await Future.wait<dynamic>([
      repo.fetchMySubmissions(messId: _messId, cycleId: _cycleId),
      repo.fetchMyAdvances(messId: _messId),
      repo.fetchSharedBazar(messId: _messId),
    ]);
    if (!ref.mounted) return;

    final subRes = results[0] as Result<List<WalletSubmission>>;
    final advRes = results[1] as Result<List<BazarAdvance>>;
    final bazRes = results[2] as Result<List<SharedBazarItem>>;

    final firstError = subRes.failureOrNull ?? advRes.failureOrNull ?? bazRes.failureOrNull;
    final submissions = subRes.dataOrNull ?? const <WalletSubmission>[];
    final advances = advRes.dataOrNull ?? const <BazarAdvance>[];
    final sharedBazar = bazRes.dataOrNull ?? const <SharedBazarItem>[];

    if (firstError != null && submissions.isEmpty && advances.isEmpty && sharedBazar.isEmpty) {
      state = state.copyWith(status: ViewStatus.error, errorKey: ErrorMapper.localizationKey(firstError));
      return;
    }

    final isEmpty = submissions.isEmpty && advances.isEmpty && sharedBazar.isEmpty;
    state = state.copyWith(
      status: isEmpty ? ViewStatus.empty : ViewStatus.success,
      submissions: submissions,
      advances: advances,
      sharedBazar: sharedBazar,
      errorKey: null,
    );
  }

  Future<String?> submitDeposit({
    required int amountPoisha,
    required String paymentMethod,
    required String transferReference,
  }) =>
      _runAction(
        () => ref.read(walletRepositoryProvider).submitDepositTopup(
              messId: _messId,
              cycleId: _cycleId,
              amountPoisha: amountPoisha,
              paymentMethod: paymentMethod,
              transferReference: transferReference,
            ),
      );

  Future<String?> submitBazar({
    required String title,
    required int originalAmountPoisha,
    required FundingSourceType fundingSource,
    String? advanceId,
    int advanceAllocatedPoisha = 0,
    int personalCreditPoisha = 0,
    List<String> coBuyers = const <String>[],
  }) {
    final dhaka = DhakaDateFormatter.toDhaka(DateTime.now());
    final dateIso = '${dhaka.year}-${dhaka.month.toString().padLeft(2, '0')}-${dhaka.day.toString().padLeft(2, '0')}';
    return _runAction(
      () => ref.read(walletRepositoryProvider).submitBazarInvoice(
            messId: _messId,
            cycleId: _cycleId,
            title: title,
            originalAmountPoisha: originalAmountPoisha,
            fundingSource: fundingSource,
            advanceId: advanceId,
            advanceAllocatedPoisha: advanceAllocatedPoisha,
            personalCreditPoisha: personalCreditPoisha,
            purchaseDateIso: dateIso,
            coBuyers: coBuyers,
          ),
    );
  }

  Future<String?> submitRefundChoice({
    required RefundChoice choice,
    int requestedAmountPoisha = 0,
  }) =>
      _runAction(
        () => ref.read(walletRepositoryProvider).requestRefundOrCarryForward(
              messId: _messId,
              cycleId: _cycleId,
              choice: choice,
              requestedAmountPoisha: requestedAmountPoisha,
            ),
      );

  Future<String?> _runAction(Future<Result<void>> Function() action) async {
    if (state.isSubmitting) return null;
    state = state.copyWith(isSubmitting: true);
    final res = await action();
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
