// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'financial_alert.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FinancialAlert {

 String get id; String get messId; FinancialAlertKind get kind; int get deltaPoisha; bool get isAcknowledged; DateTime? get createdAtUtc;
/// Create a copy of FinancialAlert
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FinancialAlertCopyWith<FinancialAlert> get copyWith => _$FinancialAlertCopyWithImpl<FinancialAlert>(this as FinancialAlert, _$identity);

  /// Serializes this FinancialAlert to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FinancialAlert;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FinancialAlert&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.messId, _this.messId) || other.messId == _this.messId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.deltaPoisha, _this.deltaPoisha) || other.deltaPoisha == _this.deltaPoisha)&&(identical(other.isAcknowledged, _this.isAcknowledged) || other.isAcknowledged == _this.isAcknowledged)&&(identical(other.createdAtUtc, _this.createdAtUtc) || other.createdAtUtc == _this.createdAtUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FinancialAlert;
  return Object.hash(runtimeType,_this.id,_this.messId,_this.kind,_this.deltaPoisha,_this.isAcknowledged,_this.createdAtUtc);
}

@override
String toString() {
  final _this = this as FinancialAlert;
  return 'FinancialAlert(id: ${_this.id}, messId: ${_this.messId}, kind: ${_this.kind}, deltaPoisha: ${_this.deltaPoisha}, isAcknowledged: ${_this.isAcknowledged}, createdAtUtc: ${_this.createdAtUtc})';
}


}

/// @nodoc
abstract mixin class $FinancialAlertCopyWith<$Res>  {
  factory $FinancialAlertCopyWith(FinancialAlert value, $Res Function(FinancialAlert) _then) = _$FinancialAlertCopyWithImpl;
@useResult
$Res call({
 String id, String messId, FinancialAlertKind kind, int deltaPoisha, bool isAcknowledged, DateTime? createdAtUtc
});




}
/// @nodoc
class _$FinancialAlertCopyWithImpl<$Res>
    implements $FinancialAlertCopyWith<$Res> {
  _$FinancialAlertCopyWithImpl(this._self, this._then);

  final FinancialAlert _self;
  final $Res Function(FinancialAlert) _then;

/// Create a copy of FinancialAlert
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? messId = null,Object? kind = null,Object? deltaPoisha = null,Object? isAcknowledged = null,Object? createdAtUtc = freezed,}) {
  return _then(FinancialAlert(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FinancialAlertKind,deltaPoisha: null == deltaPoisha ? _self.deltaPoisha : deltaPoisha // ignore: cast_nullable_to_non_nullable
as int,isAcknowledged: null == isAcknowledged ? _self.isAcknowledged : isAcknowledged // ignore: cast_nullable_to_non_nullable
as bool,createdAtUtc: freezed == createdAtUtc ? _self.createdAtUtc : createdAtUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [FinancialAlert].
extension FinancialAlertPatterns on FinancialAlert {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FinancialAlert value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FinancialAlert() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FinancialAlert value)  $default,){
final _that = this;
switch (_that) {
case _FinancialAlert():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FinancialAlert value)?  $default,){
final _that = this;
switch (_that) {
case _FinancialAlert() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String messId,  FinancialAlertKind kind,  int deltaPoisha,  bool isAcknowledged,  DateTime? createdAtUtc)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FinancialAlert() when $default != null:
return $default(_that.id,_that.messId,_that.kind,_that.deltaPoisha,_that.isAcknowledged,_that.createdAtUtc);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String messId,  FinancialAlertKind kind,  int deltaPoisha,  bool isAcknowledged,  DateTime? createdAtUtc)  $default,) {final _that = this;
switch (_that) {
case _FinancialAlert():
return $default(_that.id,_that.messId,_that.kind,_that.deltaPoisha,_that.isAcknowledged,_that.createdAtUtc);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String messId,  FinancialAlertKind kind,  int deltaPoisha,  bool isAcknowledged,  DateTime? createdAtUtc)?  $default,) {final _that = this;
switch (_that) {
case _FinancialAlert() when $default != null:
return $default(_that.id,_that.messId,_that.kind,_that.deltaPoisha,_that.isAcknowledged,_that.createdAtUtc);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FinancialAlert extends FinancialAlert {
  const _FinancialAlert({required this.id, required this.messId, required this.kind, required this.deltaPoisha, this.isAcknowledged = false, this.createdAtUtc}): super._();
  factory _FinancialAlert.fromJson(Map<String, dynamic> json) => _$FinancialAlertFromJson(json);

@override final  String id;
@override final  String messId;
@override final  FinancialAlertKind kind;
@override final  int deltaPoisha;
@override@JsonKey() final  bool isAcknowledged;
@override final  DateTime? createdAtUtc;

/// Create a copy of FinancialAlert
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FinancialAlertCopyWith<_FinancialAlert> get copyWith => __$FinancialAlertCopyWithImpl<_FinancialAlert>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FinancialAlertToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FinancialAlert&&(identical(other.id, id) || other.id == id)&&(identical(other.messId, messId) || other.messId == messId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.deltaPoisha, deltaPoisha) || other.deltaPoisha == deltaPoisha)&&(identical(other.isAcknowledged, isAcknowledged) || other.isAcknowledged == isAcknowledged)&&(identical(other.createdAtUtc, createdAtUtc) || other.createdAtUtc == createdAtUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,messId,kind,deltaPoisha,isAcknowledged,createdAtUtc);
}

@override
String toString() {
    return 'FinancialAlert(id: $id, messId: $messId, kind: $kind, deltaPoisha: $deltaPoisha, isAcknowledged: $isAcknowledged, createdAtUtc: $createdAtUtc)';
}


}

/// @nodoc
abstract mixin class _$FinancialAlertCopyWith<$Res> implements $FinancialAlertCopyWith<$Res> {
  factory _$FinancialAlertCopyWith(_FinancialAlert value, $Res Function(_FinancialAlert) _then) = __$FinancialAlertCopyWithImpl;
@override @useResult
$Res call({
 String id, String messId, FinancialAlertKind kind, int deltaPoisha, bool isAcknowledged, DateTime? createdAtUtc
});




}
/// @nodoc
class __$FinancialAlertCopyWithImpl<$Res>
    implements _$FinancialAlertCopyWith<$Res> {
  __$FinancialAlertCopyWithImpl(this._self, this._then);

  final _FinancialAlert _self;
  final $Res Function(_FinancialAlert) _then;

/// Create a copy of FinancialAlert
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? messId = null,Object? kind = null,Object? deltaPoisha = null,Object? isAcknowledged = null,Object? createdAtUtc = freezed,}) {
  return _then(_FinancialAlert(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FinancialAlertKind,deltaPoisha: null == deltaPoisha ? _self.deltaPoisha : deltaPoisha // ignore: cast_nullable_to_non_nullable
as int,isAcknowledged: null == isAcknowledged ? _self.isAcknowledged : isAcknowledged // ignore: cast_nullable_to_non_nullable
as bool,createdAtUtc: freezed == createdAtUtc ? _self.createdAtUtc : createdAtUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
