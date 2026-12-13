import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/domain/mess_enums.dart';

part 'bazar_advance.freezed.dart';
part 'bazar_advance.g.dart';

/// Bazar cash advance custody & reconciliation projection (`messes/{messId}/bazarAdvances`).
@freezed
abstract class BazarAdvance with _$BazarAdvance {
  const BazarAdvance._();

  const factory BazarAdvance({
    required String id,
    required String messId,
    required String memberUid,
    required String custodianUid,
    required int issuedAmountPoisha,
    @Default(0) int reconciledAmountPoisha,
    @Default(0) int returnedAmountPoisha,
    @Default(AdvanceStatus.open) AdvanceStatus status,
  }) = _BazarAdvance;

  factory BazarAdvance.fromJson(Map<String, dynamic> json) => _$BazarAdvanceFromJson(json);

  int get outstandingPoisha => issuedAmountPoisha - reconciledAmountPoisha - returnedAmountPoisha;
}
