import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/domain/mess_enums.dart';

part 'wallet_submission.freezed.dart';
part 'wallet_submission.g.dart';

/// Financial submission record retaining original payload separately from approved revision.
@freezed
abstract class WalletSubmission with _$WalletSubmission {
  const WalletSubmission._();

  const factory WalletSubmission({
    required String id,
    required String messId,
    required String cycleId,
    @Default('') String uid,
    @Default('') String memberName,
    required SubmissionType type,
    required FundType fundType,
    @Default(SubmissionStatus.pending) SubmissionStatus status,
    String? title,
    required int originalAmountPoisha,
    int? approvedAmountPoisha,
    FundingSourceType? fundingSource,
    @Default(0) int advanceAllocatedPoisha,
    @Default(0) int personalCreditPoisha,
    String? paymentMethod,
    String? transferReference,
    String? billId,
    String? reason,
    DateTime? submittedAtUtc,
  }) = _WalletSubmission;

  factory WalletSubmission.fromJson(Map<String, dynamic> json) => _$WalletSubmissionFromJson(json);
}
