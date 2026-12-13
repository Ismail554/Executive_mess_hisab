import 'package:freezed_annotation/freezed_annotation.dart';

part 'member_bill.freezed.dart';
part 'member_bill.g.dart';

/// Housing & utility allocation record with distinct service period and integer `poisha`.
@freezed
abstract class MemberBill with _$MemberBill {
  const MemberBill._();

  const factory MemberBill({
    required String id,
    required String messId,
    required String cycleId,
    required String title,
    required String servicePeriodLabel,
    required int shareAmountPoisha,
    @Default('') String memberCode,
    @Default('') String memberName,
    @Default(0) int seatRentPoisha,
    @Default(0) int gasPoisha,
    @Default(0) int internetPoisha,
    @Default(0) int electricityPoisha,
    @Default(0) int utilityTotalPoisha,
    @Default(0) int khalaBillPoisha,
    @Default(0) int previousDuePoisha,
    @Default(0) int paidAmountPoisha,
    @Default('') String dueDateIso,
    @Default(false) bool isSettled,
  }) = _MemberBill;

  factory MemberBill.fromJson(Map<String, dynamic> json) => _$MemberBillFromJson(json);

  int get remainingPoisha => shareAmountPoisha - paidAmountPoisha;
  bool get hasBreakdown =>
      seatRentPoisha > 0 || gasPoisha > 0 || internetPoisha > 0 || electricityPoisha > 0 || khalaBillPoisha > 0;
}
