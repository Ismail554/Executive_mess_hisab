import 'package:freezed_annotation/freezed_annotation.dart';

part 'mess_membership.freezed.dart';
part 'mess_membership.g.dart';

/// Scoped member identity separating operational privileges from residence/bill flags.
@freezed
abstract class MessMembership with _$MessMembership {
  const MessMembership._();

  const factory MessMembership({
    required String uid,
    required String messId,
    required String displayName,
    @Default('') String email,
    @Default('') String phone,
    @Default('') String memberCode,
    @Default(0) int securityDepositPoisha,
    @Default(0) int defaultSeatRentPoisha,
    @Default(0) int foodMinimumPoisha,
    @Default(0) int mealAdvancePoisha,
    @Default('active') String exitStatus,
    @Default(true) bool isActive,
    @Default(true) bool isResident,
    @Default(true) bool isMealEligible,
    @Default(true) bool isBillEligible,
    @Default(false) bool isManager,
    @Default(false) bool isTreasurer,
    @Default(false) bool isAuditor,
    @Default(false) bool isCookView,
  }) = _MessMembership;

  factory MessMembership.fromJson(Map<String, dynamic> json) => _$MessMembershipFromJson(json);

  bool get hasOperationalWorkspace => isManager || isTreasurer || isAuditor;
}
