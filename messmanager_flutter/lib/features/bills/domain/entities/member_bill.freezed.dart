// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'member_bill.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MemberBill {

 String get id; String get messId; String get cycleId; String get title; String get servicePeriodLabel; int get shareAmountPoisha; int get paidAmountPoisha; String get dueDateIso; bool get isSettled;
/// Create a copy of MemberBill
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberBillCopyWith<MemberBill> get copyWith => _$MemberBillCopyWithImpl<MemberBill>(this as MemberBill, _$identity);

  /// Serializes this MemberBill to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MemberBill;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberBill&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.messId, _this.messId) || other.messId == _this.messId)&&(identical(other.cycleId, _this.cycleId) || other.cycleId == _this.cycleId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.servicePeriodLabel, _this.servicePeriodLabel) || other.servicePeriodLabel == _this.servicePeriodLabel)&&(identical(other.shareAmountPoisha, _this.shareAmountPoisha) || other.shareAmountPoisha == _this.shareAmountPoisha)&&(identical(other.paidAmountPoisha, _this.paidAmountPoisha) || other.paidAmountPoisha == _this.paidAmountPoisha)&&(identical(other.dueDateIso, _this.dueDateIso) || other.dueDateIso == _this.dueDateIso)&&(identical(other.isSettled, _this.isSettled) || other.isSettled == _this.isSettled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MemberBill;
  return Object.hash(runtimeType,_this.id,_this.messId,_this.cycleId,_this.title,_this.servicePeriodLabel,_this.shareAmountPoisha,_this.paidAmountPoisha,_this.dueDateIso,_this.isSettled);
}

@override
String toString() {
  final _this = this as MemberBill;
  return 'MemberBill(id: ${_this.id}, messId: ${_this.messId}, cycleId: ${_this.cycleId}, title: ${_this.title}, servicePeriodLabel: ${_this.servicePeriodLabel}, shareAmountPoisha: ${_this.shareAmountPoisha}, paidAmountPoisha: ${_this.paidAmountPoisha}, dueDateIso: ${_this.dueDateIso}, isSettled: ${_this.isSettled})';
}


}

/// @nodoc
abstract mixin class $MemberBillCopyWith<$Res>  {
  factory $MemberBillCopyWith(MemberBill value, $Res Function(MemberBill) _then) = _$MemberBillCopyWithImpl;
@useResult
$Res call({
 String id, String messId, String cycleId, String title, String servicePeriodLabel, int shareAmountPoisha, int paidAmountPoisha, String dueDateIso, bool isSettled
});




}
/// @nodoc
class _$MemberBillCopyWithImpl<$Res>
    implements $MemberBillCopyWith<$Res> {
  _$MemberBillCopyWithImpl(this._self, this._then);

  final MemberBill _self;
  final $Res Function(MemberBill) _then;

/// Create a copy of MemberBill
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? messId = null,Object? cycleId = null,Object? title = null,Object? servicePeriodLabel = null,Object? shareAmountPoisha = null,Object? paidAmountPoisha = null,Object? dueDateIso = null,Object? isSettled = null,}) {
  return _then(MemberBill(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,cycleId: null == cycleId ? _self.cycleId : cycleId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,servicePeriodLabel: null == servicePeriodLabel ? _self.servicePeriodLabel : servicePeriodLabel // ignore: cast_nullable_to_non_nullable
as String,shareAmountPoisha: null == shareAmountPoisha ? _self.shareAmountPoisha : shareAmountPoisha // ignore: cast_nullable_to_non_nullable
as int,paidAmountPoisha: null == paidAmountPoisha ? _self.paidAmountPoisha : paidAmountPoisha // ignore: cast_nullable_to_non_nullable
as int,dueDateIso: null == dueDateIso ? _self.dueDateIso : dueDateIso // ignore: cast_nullable_to_non_nullable
as String,isSettled: null == isSettled ? _self.isSettled : isSettled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MemberBill].
extension MemberBillPatterns on MemberBill {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemberBill value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemberBill() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemberBill value)  $default,){
final _that = this;
switch (_that) {
case _MemberBill():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemberBill value)?  $default,){
final _that = this;
switch (_that) {
case _MemberBill() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String messId,  String cycleId,  String title,  String servicePeriodLabel,  int shareAmountPoisha,  int paidAmountPoisha,  String dueDateIso,  bool isSettled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemberBill() when $default != null:
return $default(_that.id,_that.messId,_that.cycleId,_that.title,_that.servicePeriodLabel,_that.shareAmountPoisha,_that.paidAmountPoisha,_that.dueDateIso,_that.isSettled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String messId,  String cycleId,  String title,  String servicePeriodLabel,  int shareAmountPoisha,  int paidAmountPoisha,  String dueDateIso,  bool isSettled)  $default,) {final _that = this;
switch (_that) {
case _MemberBill():
return $default(_that.id,_that.messId,_that.cycleId,_that.title,_that.servicePeriodLabel,_that.shareAmountPoisha,_that.paidAmountPoisha,_that.dueDateIso,_that.isSettled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String messId,  String cycleId,  String title,  String servicePeriodLabel,  int shareAmountPoisha,  int paidAmountPoisha,  String dueDateIso,  bool isSettled)?  $default,) {final _that = this;
switch (_that) {
case _MemberBill() when $default != null:
return $default(_that.id,_that.messId,_that.cycleId,_that.title,_that.servicePeriodLabel,_that.shareAmountPoisha,_that.paidAmountPoisha,_that.dueDateIso,_that.isSettled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MemberBill extends MemberBill {
  const _MemberBill({required this.id, required this.messId, required this.cycleId, required this.title, required this.servicePeriodLabel, required this.shareAmountPoisha, this.paidAmountPoisha = 0, this.dueDateIso = '', this.isSettled = false}): super._();
  factory _MemberBill.fromJson(Map<String, dynamic> json) => _$MemberBillFromJson(json);

@override final  String id;
@override final  String messId;
@override final  String cycleId;
@override final  String title;
@override final  String servicePeriodLabel;
@override final  int shareAmountPoisha;
@override@JsonKey() final  int paidAmountPoisha;
@override@JsonKey() final  String dueDateIso;
@override@JsonKey() final  bool isSettled;

/// Create a copy of MemberBill
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemberBillCopyWith<_MemberBill> get copyWith => __$MemberBillCopyWithImpl<_MemberBill>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MemberBillToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemberBill&&(identical(other.id, id) || other.id == id)&&(identical(other.messId, messId) || other.messId == messId)&&(identical(other.cycleId, cycleId) || other.cycleId == cycleId)&&(identical(other.title, title) || other.title == title)&&(identical(other.servicePeriodLabel, servicePeriodLabel) || other.servicePeriodLabel == servicePeriodLabel)&&(identical(other.shareAmountPoisha, shareAmountPoisha) || other.shareAmountPoisha == shareAmountPoisha)&&(identical(other.paidAmountPoisha, paidAmountPoisha) || other.paidAmountPoisha == paidAmountPoisha)&&(identical(other.dueDateIso, dueDateIso) || other.dueDateIso == dueDateIso)&&(identical(other.isSettled, isSettled) || other.isSettled == isSettled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,messId,cycleId,title,servicePeriodLabel,shareAmountPoisha,paidAmountPoisha,dueDateIso,isSettled);
}

@override
String toString() {
    return 'MemberBill(id: $id, messId: $messId, cycleId: $cycleId, title: $title, servicePeriodLabel: $servicePeriodLabel, shareAmountPoisha: $shareAmountPoisha, paidAmountPoisha: $paidAmountPoisha, dueDateIso: $dueDateIso, isSettled: $isSettled)';
}


}

/// @nodoc
abstract mixin class _$MemberBillCopyWith<$Res> implements $MemberBillCopyWith<$Res> {
  factory _$MemberBillCopyWith(_MemberBill value, $Res Function(_MemberBill) _then) = __$MemberBillCopyWithImpl;
@override @useResult
$Res call({
 String id, String messId, String cycleId, String title, String servicePeriodLabel, int shareAmountPoisha, int paidAmountPoisha, String dueDateIso, bool isSettled
});




}
/// @nodoc
class __$MemberBillCopyWithImpl<$Res>
    implements _$MemberBillCopyWith<$Res> {
  __$MemberBillCopyWithImpl(this._self, this._then);

  final _MemberBill _self;
  final $Res Function(_MemberBill) _then;

/// Create a copy of MemberBill
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? messId = null,Object? cycleId = null,Object? title = null,Object? servicePeriodLabel = null,Object? shareAmountPoisha = null,Object? paidAmountPoisha = null,Object? dueDateIso = null,Object? isSettled = null,}) {
  return _then(_MemberBill(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,cycleId: null == cycleId ? _self.cycleId : cycleId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,servicePeriodLabel: null == servicePeriodLabel ? _self.servicePeriodLabel : servicePeriodLabel // ignore: cast_nullable_to_non_nullable
as String,shareAmountPoisha: null == shareAmountPoisha ? _self.shareAmountPoisha : shareAmountPoisha // ignore: cast_nullable_to_non_nullable
as int,paidAmountPoisha: null == paidAmountPoisha ? _self.paidAmountPoisha : paidAmountPoisha // ignore: cast_nullable_to_non_nullable
as int,dueDateIso: null == dueDateIso ? _self.dueDateIso : dueDateIso // ignore: cast_nullable_to_non_nullable
as String,isSettled: null == isSettled ? _self.isSettled : isSettled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
