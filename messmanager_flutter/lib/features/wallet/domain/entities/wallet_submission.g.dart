// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_submission.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WalletSubmission _$WalletSubmissionFromJson(Map<String, dynamic> json) =>
    _WalletSubmission(
      id: json['id'] as String,
      messId: json['messId'] as String,
      cycleId: json['cycleId'] as String,
      type: $enumDecode(_$SubmissionTypeEnumMap, json['type']),
      fundType: $enumDecode(_$FundTypeEnumMap, json['fundType']),
      status:
          $enumDecodeNullable(_$SubmissionStatusEnumMap, json['status']) ??
          SubmissionStatus.pending,
      originalAmountPoisha: (json['originalAmountPoisha'] as num).toInt(),
      approvedAmountPoisha: (json['approvedAmountPoisha'] as num?)?.toInt(),
      fundingSource: $enumDecodeNullable(
        _$FundingSourceTypeEnumMap,
        json['fundingSource'],
      ),
      advanceAllocatedPoisha:
          (json['advanceAllocatedPoisha'] as num?)?.toInt() ?? 0,
      personalCreditPoisha:
          (json['personalCreditPoisha'] as num?)?.toInt() ?? 0,
      reason: json['reason'] as String?,
      submittedAtUtc: json['submittedAtUtc'] == null
          ? null
          : DateTime.parse(json['submittedAtUtc'] as String),
    );

Map<String, dynamic> _$WalletSubmissionToJson(_WalletSubmission instance) =>
    <String, dynamic>{
      'id': instance.id,
      'messId': instance.messId,
      'cycleId': instance.cycleId,
      'type': _$SubmissionTypeEnumMap[instance.type]!,
      'fundType': _$FundTypeEnumMap[instance.fundType]!,
      'status': _$SubmissionStatusEnumMap[instance.status]!,
      'originalAmountPoisha': instance.originalAmountPoisha,
      'approvedAmountPoisha': instance.approvedAmountPoisha,
      'fundingSource': _$FundingSourceTypeEnumMap[instance.fundingSource],
      'advanceAllocatedPoisha': instance.advanceAllocatedPoisha,
      'personalCreditPoisha': instance.personalCreditPoisha,
      'reason': instance.reason,
      'submittedAtUtc': instance.submittedAtUtc?.toIso8601String(),
    };

const _$SubmissionTypeEnumMap = {
  SubmissionType.depositTopup: 'depositTopup',
  SubmissionType.bazarExpense: 'bazarExpense',
  SubmissionType.housingPayment: 'housingPayment',
  SubmissionType.refundRequest: 'refundRequest',
};

const _$FundTypeEnumMap = {FundType.meal: 'meal', FundType.housing: 'housing'};

const _$SubmissionStatusEnumMap = {
  SubmissionStatus.pending: 'pending',
  SubmissionStatus.needsClarification: 'needsClarification',
  SubmissionStatus.approved: 'approved',
  SubmissionStatus.adjustedApproved: 'adjustedApproved',
  SubmissionStatus.rejected: 'rejected',
  SubmissionStatus.withdrawn: 'withdrawn',
  SubmissionStatus.reversed: 'reversed',
};

const _$FundingSourceTypeEnumMap = {
  FundingSourceType.personal: 'personal',
  FundingSourceType.advance: 'advance',
  FundingSourceType.mixed: 'mixed',
};
