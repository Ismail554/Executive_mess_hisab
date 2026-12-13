import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/state/view_status.dart';
import '../../../wallet/domain/entities/bazar_advance.dart';
import '../../../wallet/domain/entities/wallet_submission.dart';
import '../../domain/entities/cycle_financial_summary.dart';
import '../../domain/entities/financial_alert.dart';

part 'manager_state.freezed.dart';

@freezed
abstract class ManagerState with _$ManagerState {
  const factory ManagerState({
    @Default(ViewStatus.loading) ViewStatus status,
    CycleFinancialSummary? summary,
    @Default(<FinancialAlert>[]) List<FinancialAlert> alerts,
    @Default(<WalletSubmission>[]) List<WalletSubmission> pendingSubmissions,
    @Default(<BazarAdvance>[]) List<BazarAdvance> advances,
    @Default(<MealSlot, int>{}) Map<MealSlot, int> cookCounts,
    @Default(false) bool isSubmitting,
    String? errorKey,
  }) = _ManagerState;
}
