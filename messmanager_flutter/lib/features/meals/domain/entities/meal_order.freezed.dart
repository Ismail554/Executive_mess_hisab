// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_order.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealOrder {

 String get id; String get messId; String get cycleId; String get uid; String get dateIso; MealSlot get slot; int get weightUnits; int get guestCount; MealOrderStatus get status; DateTime? get cutoffUtc;
/// Create a copy of MealOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealOrderCopyWith<MealOrder> get copyWith => _$MealOrderCopyWithImpl<MealOrder>(this as MealOrder, _$identity);

  /// Serializes this MealOrder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealOrder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealOrder&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.messId, _this.messId) || other.messId == _this.messId)&&(identical(other.cycleId, _this.cycleId) || other.cycleId == _this.cycleId)&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.dateIso, _this.dateIso) || other.dateIso == _this.dateIso)&&(identical(other.slot, _this.slot) || other.slot == _this.slot)&&(identical(other.weightUnits, _this.weightUnits) || other.weightUnits == _this.weightUnits)&&(identical(other.guestCount, _this.guestCount) || other.guestCount == _this.guestCount)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.cutoffUtc, _this.cutoffUtc) || other.cutoffUtc == _this.cutoffUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealOrder;
  return Object.hash(runtimeType,_this.id,_this.messId,_this.cycleId,_this.uid,_this.dateIso,_this.slot,_this.weightUnits,_this.guestCount,_this.status,_this.cutoffUtc);
}

@override
String toString() {
  final _this = this as MealOrder;
  return 'MealOrder(id: ${_this.id}, messId: ${_this.messId}, cycleId: ${_this.cycleId}, uid: ${_this.uid}, dateIso: ${_this.dateIso}, slot: ${_this.slot}, weightUnits: ${_this.weightUnits}, guestCount: ${_this.guestCount}, status: ${_this.status}, cutoffUtc: ${_this.cutoffUtc})';
}


}

/// @nodoc
abstract mixin class $MealOrderCopyWith<$Res>  {
  factory $MealOrderCopyWith(MealOrder value, $Res Function(MealOrder) _then) = _$MealOrderCopyWithImpl;
@useResult
$Res call({
 String id, String messId, String cycleId, String uid, String dateIso, MealSlot slot, int weightUnits, int guestCount, MealOrderStatus status, DateTime? cutoffUtc
});




}
/// @nodoc
class _$MealOrderCopyWithImpl<$Res>
    implements $MealOrderCopyWith<$Res> {
  _$MealOrderCopyWithImpl(this._self, this._then);

  final MealOrder _self;
  final $Res Function(MealOrder) _then;

/// Create a copy of MealOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? messId = null,Object? cycleId = null,Object? uid = null,Object? dateIso = null,Object? slot = null,Object? weightUnits = null,Object? guestCount = null,Object? status = null,Object? cutoffUtc = freezed,}) {
  return _then(MealOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,cycleId: null == cycleId ? _self.cycleId : cycleId // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,dateIso: null == dateIso ? _self.dateIso : dateIso // ignore: cast_nullable_to_non_nullable
as String,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as MealSlot,weightUnits: null == weightUnits ? _self.weightUnits : weightUnits // ignore: cast_nullable_to_non_nullable
as int,guestCount: null == guestCount ? _self.guestCount : guestCount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MealOrderStatus,cutoffUtc: freezed == cutoffUtc ? _self.cutoffUtc : cutoffUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [MealOrder].
extension MealOrderPatterns on MealOrder {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealOrder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealOrder() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealOrder value)  $default,){
final _that = this;
switch (_that) {
case _MealOrder():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealOrder value)?  $default,){
final _that = this;
switch (_that) {
case _MealOrder() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String messId,  String cycleId,  String uid,  String dateIso,  MealSlot slot,  int weightUnits,  int guestCount,  MealOrderStatus status,  DateTime? cutoffUtc)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealOrder() when $default != null:
return $default(_that.id,_that.messId,_that.cycleId,_that.uid,_that.dateIso,_that.slot,_that.weightUnits,_that.guestCount,_that.status,_that.cutoffUtc);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String messId,  String cycleId,  String uid,  String dateIso,  MealSlot slot,  int weightUnits,  int guestCount,  MealOrderStatus status,  DateTime? cutoffUtc)  $default,) {final _that = this;
switch (_that) {
case _MealOrder():
return $default(_that.id,_that.messId,_that.cycleId,_that.uid,_that.dateIso,_that.slot,_that.weightUnits,_that.guestCount,_that.status,_that.cutoffUtc);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String messId,  String cycleId,  String uid,  String dateIso,  MealSlot slot,  int weightUnits,  int guestCount,  MealOrderStatus status,  DateTime? cutoffUtc)?  $default,) {final _that = this;
switch (_that) {
case _MealOrder() when $default != null:
return $default(_that.id,_that.messId,_that.cycleId,_that.uid,_that.dateIso,_that.slot,_that.weightUnits,_that.guestCount,_that.status,_that.cutoffUtc);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealOrder extends MealOrder {
  const _MealOrder({required this.id, required this.messId, required this.cycleId, required this.uid, required this.dateIso, required this.slot, this.weightUnits = 100, this.guestCount = 0, this.status = MealOrderStatus.scheduled, this.cutoffUtc}): super._();
  factory _MealOrder.fromJson(Map<String, dynamic> json) => _$MealOrderFromJson(json);

@override final  String id;
@override final  String messId;
@override final  String cycleId;
@override final  String uid;
@override final  String dateIso;
@override final  MealSlot slot;
@override@JsonKey() final  int weightUnits;
@override@JsonKey() final  int guestCount;
@override@JsonKey() final  MealOrderStatus status;
@override final  DateTime? cutoffUtc;

/// Create a copy of MealOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealOrderCopyWith<_MealOrder> get copyWith => __$MealOrderCopyWithImpl<_MealOrder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealOrderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealOrder&&(identical(other.id, id) || other.id == id)&&(identical(other.messId, messId) || other.messId == messId)&&(identical(other.cycleId, cycleId) || other.cycleId == cycleId)&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.dateIso, dateIso) || other.dateIso == dateIso)&&(identical(other.slot, slot) || other.slot == slot)&&(identical(other.weightUnits, weightUnits) || other.weightUnits == weightUnits)&&(identical(other.guestCount, guestCount) || other.guestCount == guestCount)&&(identical(other.status, status) || other.status == status)&&(identical(other.cutoffUtc, cutoffUtc) || other.cutoffUtc == cutoffUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,messId,cycleId,uid,dateIso,slot,weightUnits,guestCount,status,cutoffUtc);
}

@override
String toString() {
    return 'MealOrder(id: $id, messId: $messId, cycleId: $cycleId, uid: $uid, dateIso: $dateIso, slot: $slot, weightUnits: $weightUnits, guestCount: $guestCount, status: $status, cutoffUtc: $cutoffUtc)';
}


}

/// @nodoc
abstract mixin class _$MealOrderCopyWith<$Res> implements $MealOrderCopyWith<$Res> {
  factory _$MealOrderCopyWith(_MealOrder value, $Res Function(_MealOrder) _then) = __$MealOrderCopyWithImpl;
@override @useResult
$Res call({
 String id, String messId, String cycleId, String uid, String dateIso, MealSlot slot, int weightUnits, int guestCount, MealOrderStatus status, DateTime? cutoffUtc
});




}
/// @nodoc
class __$MealOrderCopyWithImpl<$Res>
    implements _$MealOrderCopyWith<$Res> {
  __$MealOrderCopyWithImpl(this._self, this._then);

  final _MealOrder _self;
  final $Res Function(_MealOrder) _then;

/// Create a copy of MealOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? messId = null,Object? cycleId = null,Object? uid = null,Object? dateIso = null,Object? slot = null,Object? weightUnits = null,Object? guestCount = null,Object? status = null,Object? cutoffUtc = freezed,}) {
  return _then(_MealOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,cycleId: null == cycleId ? _self.cycleId : cycleId // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,dateIso: null == dateIso ? _self.dateIso : dateIso // ignore: cast_nullable_to_non_nullable
as String,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as MealSlot,weightUnits: null == weightUnits ? _self.weightUnits : weightUnits // ignore: cast_nullable_to_non_nullable
as int,guestCount: null == guestCount ? _self.guestCount : guestCount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MealOrderStatus,cutoffUtc: freezed == cutoffUtc ? _self.cutoffUtc : cutoffUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
