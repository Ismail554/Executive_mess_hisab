// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealOrder _$MealOrderFromJson(Map<String, dynamic> json) => _MealOrder(
  id: json['id'] as String,
  messId: json['messId'] as String,
  cycleId: json['cycleId'] as String,
  uid: json['uid'] as String,
  dateIso: json['dateIso'] as String,
  slot: $enumDecode(_$MealSlotEnumMap, json['slot']),
  weightUnits: (json['weightUnits'] as num?)?.toInt() ?? 100,
  guestCount: (json['guestCount'] as num?)?.toInt() ?? 0,
  status:
      $enumDecodeNullable(_$MealOrderStatusEnumMap, json['status']) ??
      MealOrderStatus.scheduled,
  cutoffUtc: json['cutoffUtc'] == null
      ? null
      : DateTime.parse(json['cutoffUtc'] as String),
);

Map<String, dynamic> _$MealOrderToJson(_MealOrder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'messId': instance.messId,
      'cycleId': instance.cycleId,
      'uid': instance.uid,
      'dateIso': instance.dateIso,
      'slot': _$MealSlotEnumMap[instance.slot]!,
      'weightUnits': instance.weightUnits,
      'guestCount': instance.guestCount,
      'status': _$MealOrderStatusEnumMap[instance.status]!,
      'cutoffUtc': instance.cutoffUtc?.toIso8601String(),
    };

const _$MealSlotEnumMap = {
  MealSlot.breakfast: 'breakfast',
  MealSlot.lunch: 'lunch',
  MealSlot.dinner: 'dinner',
};

const _$MealOrderStatusEnumMap = {
  MealOrderStatus.scheduled: 'scheduled',
  MealOrderStatus.locked: 'locked',
  MealOrderStatus.cancelled: 'cancelled',
  MealOrderStatus.chargeable: 'chargeable',
};
