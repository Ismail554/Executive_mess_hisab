// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bazar_advance.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BazarAdvance {

 String get id; String get messId; String get memberUid; String get custodianUid; int get issuedAmountPoisha; int get reconciledAmountPoisha; int get returnedAmountPoisha; AdvanceStatus get status;
/// Create a copy of BazarAdvance
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BazarAdvanceCopyWith<BazarAdvance> get copyWith => _$BazarAdvanceCopyWithImpl<BazarAdvance>(this as BazarAdvance, _$identity);

  /// Serializes this BazarAdvance to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BazarAdvance;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BazarAdvance&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.messId, _this.messId) || other.messId == _this.messId)&&(identical(other.memberUid, _this.memberUid) || other.memberUid == _this.memberUid)&&(identical(other.custodianUid, _this.custodianUid) || other.custodianUid == _this.custodianUid)&&(identical(other.issuedAmountPoisha, _this.issuedAmountPoisha) || other.issuedAmountPoisha == _this.issuedAmountPoisha)&&(identical(other.reconciledAmountPoisha, _this.reconciledAmountPoisha) || other.reconciledAmountPoisha == _this.reconciledAmountPoisha)&&(identical(other.returnedAmountPoisha, _this.returnedAmountPoisha) || other.returnedAmountPoisha == _this.returnedAmountPoisha)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BazarAdvance;
  return Object.hash(runtimeType,_this.id,_this.messId,_this.memberUid,_this.custodianUid,_this.issuedAmountPoisha,_this.reconciledAmountPoisha,_this.returnedAmountPoisha,_this.status);
}

@override
String toString() {
  final _this = this as BazarAdvance;
  return 'BazarAdvance(id: ${_this.id}, messId: ${_this.messId}, memberUid: ${_this.memberUid}, custodianUid: ${_this.custodianUid}, issuedAmountPoisha: ${_this.issuedAmountPoisha}, reconciledAmountPoisha: ${_this.reconciledAmountPoisha}, returnedAmountPoisha: ${_this.returnedAmountPoisha}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $BazarAdvanceCopyWith<$Res>  {
  factory $BazarAdvanceCopyWith(BazarAdvance value, $Res Function(BazarAdvance) _then) = _$BazarAdvanceCopyWithImpl;
@useResult
$Res call({
 String id, String messId, String memberUid, String custodianUid, int issuedAmountPoisha, int reconciledAmountPoisha, int returnedAmountPoisha, AdvanceStatus status
});




}
/// @nodoc
class _$BazarAdvanceCopyWithImpl<$Res>
    implements $BazarAdvanceCopyWith<$Res> {
  _$BazarAdvanceCopyWithImpl(this._self, this._then);

  final BazarAdvance _self;
  final $Res Function(BazarAdvance) _then;

/// Create a copy of BazarAdvance
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? messId = null,Object? memberUid = null,Object? custodianUid = null,Object? issuedAmountPoisha = null,Object? reconciledAmountPoisha = null,Object? returnedAmountPoisha = null,Object? status = null,}) {
  return _then(BazarAdvance(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,memberUid: null == memberUid ? _self.memberUid : memberUid // ignore: cast_nullable_to_non_nullable
as String,custodianUid: null == custodianUid ? _self.custodianUid : custodianUid // ignore: cast_nullable_to_non_nullable
as String,issuedAmountPoisha: null == issuedAmountPoisha ? _self.issuedAmountPoisha : issuedAmountPoisha // ignore: cast_nullable_to_non_nullable
as int,reconciledAmountPoisha: null == reconciledAmountPoisha ? _self.reconciledAmountPoisha : reconciledAmountPoisha // ignore: cast_nullable_to_non_nullable
as int,returnedAmountPoisha: null == returnedAmountPoisha ? _self.returnedAmountPoisha : returnedAmountPoisha // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdvanceStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [BazarAdvance].
extension BazarAdvancePatterns on BazarAdvance {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BazarAdvance value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BazarAdvance() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BazarAdvance value)  $default,){
final _that = this;
switch (_that) {
case _BazarAdvance():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BazarAdvance value)?  $default,){
final _that = this;
switch (_that) {
case _BazarAdvance() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String messId,  String memberUid,  String custodianUid,  int issuedAmountPoisha,  int reconciledAmountPoisha,  int returnedAmountPoisha,  AdvanceStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BazarAdvance() when $default != null:
return $default(_that.id,_that.messId,_that.memberUid,_that.custodianUid,_that.issuedAmountPoisha,_that.reconciledAmountPoisha,_that.returnedAmountPoisha,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String messId,  String memberUid,  String custodianUid,  int issuedAmountPoisha,  int reconciledAmountPoisha,  int returnedAmountPoisha,  AdvanceStatus status)  $default,) {final _that = this;
switch (_that) {
case _BazarAdvance():
return $default(_that.id,_that.messId,_that.memberUid,_that.custodianUid,_that.issuedAmountPoisha,_that.reconciledAmountPoisha,_that.returnedAmountPoisha,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String messId,  String memberUid,  String custodianUid,  int issuedAmountPoisha,  int reconciledAmountPoisha,  int returnedAmountPoisha,  AdvanceStatus status)?  $default,) {final _that = this;
switch (_that) {
case _BazarAdvance() when $default != null:
return $default(_that.id,_that.messId,_that.memberUid,_that.custodianUid,_that.issuedAmountPoisha,_that.reconciledAmountPoisha,_that.returnedAmountPoisha,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BazarAdvance extends BazarAdvance {
  const _BazarAdvance({required this.id, required this.messId, required this.memberUid, required this.custodianUid, required this.issuedAmountPoisha, this.reconciledAmountPoisha = 0, this.returnedAmountPoisha = 0, this.status = AdvanceStatus.open}): super._();
  factory _BazarAdvance.fromJson(Map<String, dynamic> json) => _$BazarAdvanceFromJson(json);

@override final  String id;
@override final  String messId;
@override final  String memberUid;
@override final  String custodianUid;
@override final  int issuedAmountPoisha;
@override@JsonKey() final  int reconciledAmountPoisha;
@override@JsonKey() final  int returnedAmountPoisha;
@override@JsonKey() final  AdvanceStatus status;

/// Create a copy of BazarAdvance
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BazarAdvanceCopyWith<_BazarAdvance> get copyWith => __$BazarAdvanceCopyWithImpl<_BazarAdvance>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BazarAdvanceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BazarAdvance&&(identical(other.id, id) || other.id == id)&&(identical(other.messId, messId) || other.messId == messId)&&(identical(other.memberUid, memberUid) || other.memberUid == memberUid)&&(identical(other.custodianUid, custodianUid) || other.custodianUid == custodianUid)&&(identical(other.issuedAmountPoisha, issuedAmountPoisha) || other.issuedAmountPoisha == issuedAmountPoisha)&&(identical(other.reconciledAmountPoisha, reconciledAmountPoisha) || other.reconciledAmountPoisha == reconciledAmountPoisha)&&(identical(other.returnedAmountPoisha, returnedAmountPoisha) || other.returnedAmountPoisha == returnedAmountPoisha)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,messId,memberUid,custodianUid,issuedAmountPoisha,reconciledAmountPoisha,returnedAmountPoisha,status);
}

@override
String toString() {
    return 'BazarAdvance(id: $id, messId: $messId, memberUid: $memberUid, custodianUid: $custodianUid, issuedAmountPoisha: $issuedAmountPoisha, reconciledAmountPoisha: $reconciledAmountPoisha, returnedAmountPoisha: $returnedAmountPoisha, status: $status)';
}


}

/// @nodoc
abstract mixin class _$BazarAdvanceCopyWith<$Res> implements $BazarAdvanceCopyWith<$Res> {
  factory _$BazarAdvanceCopyWith(_BazarAdvance value, $Res Function(_BazarAdvance) _then) = __$BazarAdvanceCopyWithImpl;
@override @useResult
$Res call({
 String id, String messId, String memberUid, String custodianUid, int issuedAmountPoisha, int reconciledAmountPoisha, int returnedAmountPoisha, AdvanceStatus status
});




}
/// @nodoc
class __$BazarAdvanceCopyWithImpl<$Res>
    implements _$BazarAdvanceCopyWith<$Res> {
  __$BazarAdvanceCopyWithImpl(this._self, this._then);

  final _BazarAdvance _self;
  final $Res Function(_BazarAdvance) _then;

/// Create a copy of BazarAdvance
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? messId = null,Object? memberUid = null,Object? custodianUid = null,Object? issuedAmountPoisha = null,Object? reconciledAmountPoisha = null,Object? returnedAmountPoisha = null,Object? status = null,}) {
  return _then(_BazarAdvance(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,memberUid: null == memberUid ? _self.memberUid : memberUid // ignore: cast_nullable_to_non_nullable
as String,custodianUid: null == custodianUid ? _self.custodianUid : custodianUid // ignore: cast_nullable_to_non_nullable
as String,issuedAmountPoisha: null == issuedAmountPoisha ? _self.issuedAmountPoisha : issuedAmountPoisha // ignore: cast_nullable_to_non_nullable
as int,reconciledAmountPoisha: null == reconciledAmountPoisha ? _self.reconciledAmountPoisha : reconciledAmountPoisha // ignore: cast_nullable_to_non_nullable
as int,returnedAmountPoisha: null == returnedAmountPoisha ? _self.returnedAmountPoisha : returnedAmountPoisha // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdvanceStatus,
  ));
}


}

// dart format on
