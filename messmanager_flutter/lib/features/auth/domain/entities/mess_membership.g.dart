// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mess_membership.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MessMembership _$MessMembershipFromJson(
  Map<String, dynamic> json,
) => _MessMembership(
  uid: json['uid'] as String,
  messId: json['messId'] as String,
  displayName: json['displayName'] as String,
  email: json['email'] as String? ?? '',
  phone: json['phone'] as String? ?? '',
  memberCode: json['memberCode'] as String? ?? '',
  securityDepositPoisha: (json['securityDepositPoisha'] as num?)?.toInt() ?? 0,
  defaultSeatRentPoisha: (json['defaultSeatRentPoisha'] as num?)?.toInt() ?? 0,
  foodMinimumPoisha: (json['foodMinimumPoisha'] as num?)?.toInt() ?? 0,
  mealAdvancePoisha: (json['mealAdvancePoisha'] as num?)?.toInt() ?? 0,
  exitStatus: json['exitStatus'] as String? ?? 'active',
  isActive: json['isActive'] as bool? ?? true,
  isResident: json['isResident'] as bool? ?? true,
  isMealEligible: json['isMealEligible'] as bool? ?? true,
  isBillEligible: json['isBillEligible'] as bool? ?? true,
  isManager: json['isManager'] as bool? ?? false,
  isTreasurer: json['isTreasurer'] as bool? ?? false,
  isAuditor: json['isAuditor'] as bool? ?? false,
  isCookView: json['isCookView'] as bool? ?? false,
);

Map<String, dynamic> _$MessMembershipToJson(_MessMembership instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'messId': instance.messId,
      'displayName': instance.displayName,
      'email': instance.email,
      'phone': instance.phone,
      'memberCode': instance.memberCode,
      'securityDepositPoisha': instance.securityDepositPoisha,
      'defaultSeatRentPoisha': instance.defaultSeatRentPoisha,
      'foodMinimumPoisha': instance.foodMinimumPoisha,
      'mealAdvancePoisha': instance.mealAdvancePoisha,
      'exitStatus': instance.exitStatus,
      'isActive': instance.isActive,
      'isResident': instance.isResident,
      'isMealEligible': instance.isMealEligible,
      'isBillEligible': instance.isBillEligible,
      'isManager': instance.isManager,
      'isTreasurer': instance.isTreasurer,
      'isAuditor': instance.isAuditor,
      'isCookView': instance.isCookView,
    };
