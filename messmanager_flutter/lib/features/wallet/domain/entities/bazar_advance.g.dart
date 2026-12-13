// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bazar_advance.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BazarAdvance _$BazarAdvanceFromJson(Map<String, dynamic> json) =>
    _BazarAdvance(
      id: json['id'] as String,
      messId: json['messId'] as String,
      memberUid: json['memberUid'] as String,
      custodianUid: json['custodianUid'] as String,
      issuedAmountPoisha: (json['issuedAmountPoisha'] as num).toInt(),
      reconciledAmountPoisha:
          (json['reconciledAmountPoisha'] as num?)?.toInt() ?? 0,
      returnedAmountPoisha:
          (json['returnedAmountPoisha'] as num?)?.toInt() ?? 0,
      status:
          $enumDecodeNullable(_$AdvanceStatusEnumMap, json['status']) ??
          AdvanceStatus.open,
    );

Map<String, dynamic> _$BazarAdvanceToJson(_BazarAdvance instance) =>
    <String, dynamic>{
      'id': instance.id,
      'messId': instance.messId,
      'memberUid': instance.memberUid,
      'custodianUid': instance.custodianUid,
      'issuedAmountPoisha': instance.issuedAmountPoisha,
      'reconciledAmountPoisha': instance.reconciledAmountPoisha,
      'returnedAmountPoisha': instance.returnedAmountPoisha,
      'status': _$AdvanceStatusEnumMap[instance.status]!,
    };

const _$AdvanceStatusEnumMap = {
  AdvanceStatus.open: 'open',
  AdvanceStatus.partiallyReconciled: 'partiallyReconciled',
  AdvanceStatus.reconciled: 'reconciled',
};
