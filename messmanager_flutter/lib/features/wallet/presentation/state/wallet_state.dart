import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/state/view_status.dart';
import '../../domain/entities/bazar_advance.dart';
import '../../domain/entities/shared_bazar_item.dart';
import '../../domain/entities/wallet_submission.dart';

part 'wallet_state.freezed.dart';

@freezed
abstract class WalletState with _$WalletState {
  const factory WalletState({
    @Default(ViewStatus.loading) ViewStatus status,
    @Default(<WalletSubmission>[]) List<WalletSubmission> submissions,
    @Default(<BazarAdvance>[]) List<BazarAdvance> advances,
    @Default(<SharedBazarItem>[]) List<SharedBazarItem> sharedBazar,
    @Default(false) bool isSubmitting,
    String? errorKey,
  }) = _WalletState;
}
