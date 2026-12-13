import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:messmanager/core/domain/mess_enums.dart';
import 'package:messmanager/core/errors/failures.dart';
import 'package:messmanager/core/providers/core_providers.dart';
import 'package:messmanager/core/state/view_status.dart';
import 'package:messmanager/core/utils/result.dart';
import 'package:messmanager/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:messmanager/features/wallet/domain/entities/bazar_advance.dart';
import 'package:messmanager/features/wallet/domain/entities/shared_bazar_item.dart';
import 'package:messmanager/features/wallet/domain/entities/wallet_submission.dart';
import 'package:messmanager/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:messmanager/features/wallet/presentation/state/wallet_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubWalletRepo implements WalletRepository {
  _StubWalletRepo({this.failShared = false});
  final bool failShared;

  @override
  Future<Result<List<BazarAdvance>>> fetchMyAdvances({required String messId}) async => const Result.empty();

  @override
  Future<Result<List<WalletSubmission>>> fetchMySubmissions({required String messId, required String cycleId}) async =>
      const Result.empty();

  @override
  Future<Result<List<SharedBazarItem>>> fetchSharedBazar({required String messId}) async {
    if (failShared) return const Result.error(PermissionDeniedFailure());
    return const Result.success([
      SharedBazarItem(
        id: 'b1',
        messId: 'executive_mess_1',
        summaryTitle: 'Fish & Rice',
        approvedTotalPoisha: 150000,
        purchaseDateIso: '2026-12-13',
      ),
    ]);
  }

  @override
  Future<Result<void>> requestRefundOrCarryForward({
    required String messId,
    required String cycleId,
    required RefundChoice choice,
    int requestedAmountPoisha = 0,
  }) async =>
      const Result.success(null);

  @override
  Future<Result<void>> submitBazarInvoice({
    required String messId,
    required String cycleId,
    required String title,
    required int originalAmountPoisha,
    required FundingSourceType fundingSource,
    String? advanceId,
    int advanceAllocatedPoisha = 0,
    int personalCreditPoisha = 0,
    required String purchaseDateIso,
    List<String> coBuyers = const <String>[],
  }) async =>
      const Result.success(null);

  @override
  Future<Result<void>> submitDepositTopup({
    required String messId,
    required String cycleId,
    required int amountPoisha,
    required String paymentMethod,
    required String transferReference,
  }) async =>
      const Result.success(null);
}

void main() {
  test('WalletNotifier transitions from loading to success and error states', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        walletRepositoryProvider.overrideWithValue(_StubWalletRepo()),
      ],
    );
    addTearDown(container.dispose);

    await container.read(walletProvider.notifier).load();
    final successState = container.read(walletProvider);
    expect(successState.status, ViewStatus.success);
    expect(successState.sharedBazar.length, 1);

    final errContainer = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        walletRepositoryProvider.overrideWithValue(_StubWalletRepo(failShared: true)),
      ],
    );
    addTearDown(errContainer.dispose);

    await errContainer.read(walletProvider.notifier).load();
    final errState = errContainer.read(walletProvider);
    expect(errState.status, ViewStatus.error);
    expect(errState.errorKey, 'errors.permission_denied');
  });
}
