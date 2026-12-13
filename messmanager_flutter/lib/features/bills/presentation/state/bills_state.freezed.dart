// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bills_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BillsState {

 ViewStatus get status; List<MemberBill> get bills; bool get isSubmitting; String? get errorKey;
/// Create a copy of BillsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillsStateCopyWith<BillsState> get copyWith => _$BillsStateCopyWithImpl<BillsState>(this as BillsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BillsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillsState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.bills, _this.bills)&&(identical(other.isSubmitting, _this.isSubmitting) || other.isSubmitting == _this.isSubmitting)&&(identical(other.errorKey, _this.errorKey) || other.errorKey == _this.errorKey));
}


@override
int get hashCode {
  final _this = this as BillsState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.bills),_this.isSubmitting,_this.errorKey);
}

@override
String toString() {
  final _this = this as BillsState;
  return 'BillsState(status: ${_this.status}, bills: ${_this.bills}, isSubmitting: ${_this.isSubmitting}, errorKey: ${_this.errorKey})';
}


}

/// @nodoc
abstract mixin class $BillsStateCopyWith<$Res>  {
  factory $BillsStateCopyWith(BillsState value, $Res Function(BillsState) _then) = _$BillsStateCopyWithImpl;
@useResult
$Res call({
 ViewStatus status, List<MemberBill> bills, bool isSubmitting, String? errorKey
});




}
/// @nodoc
class _$BillsStateCopyWithImpl<$Res>
    implements $BillsStateCopyWith<$Res> {
  _$BillsStateCopyWithImpl(this._self, this._then);

  final BillsState _self;
  final $Res Function(BillsState) _then;

/// Create a copy of BillsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? bills = null,Object? isSubmitting = null,Object? errorKey = freezed,}) {
  return _then(BillsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ViewStatus,bills: null == bills ? _self.bills : bills // ignore: cast_nullable_to_non_nullable
as List<MemberBill>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BillsState].
extension BillsStatePatterns on BillsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillsState value)  $default,){
final _that = this;
switch (_that) {
case _BillsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillsState value)?  $default,){
final _that = this;
switch (_that) {
case _BillsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ViewStatus status,  List<MemberBill> bills,  bool isSubmitting,  String? errorKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillsState() when $default != null:
return $default(_that.status,_that.bills,_that.isSubmitting,_that.errorKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ViewStatus status,  List<MemberBill> bills,  bool isSubmitting,  String? errorKey)  $default,) {final _that = this;
switch (_that) {
case _BillsState():
return $default(_that.status,_that.bills,_that.isSubmitting,_that.errorKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ViewStatus status,  List<MemberBill> bills,  bool isSubmitting,  String? errorKey)?  $default,) {final _that = this;
switch (_that) {
case _BillsState() when $default != null:
return $default(_that.status,_that.bills,_that.isSubmitting,_that.errorKey);case _:
  return null;

}
}

}

/// @nodoc


class _BillsState implements BillsState {
  const _BillsState({this.status = ViewStatus.loading,  List<MemberBill> bills = const <MemberBill>[], this.isSubmitting = false, this.errorKey}): _bills = bills;
  

@override@JsonKey() final  ViewStatus status;
 final  List<MemberBill> _bills;
@override@JsonKey() List<MemberBill> get bills {
  if (_bills is EqualUnmodifiableListView) return _bills;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bills);
}

@override@JsonKey() final  bool isSubmitting;
@override final  String? errorKey;

/// Create a copy of BillsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillsStateCopyWith<_BillsState> get copyWith => __$BillsStateCopyWithImpl<_BillsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillsState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.bills, _bills)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.errorKey, errorKey) || other.errorKey == errorKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_bills),isSubmitting,errorKey);
}

@override
String toString() {
    return 'BillsState(status: $status, bills: $bills, isSubmitting: $isSubmitting, errorKey: $errorKey)';
}


}

/// @nodoc
abstract mixin class _$BillsStateCopyWith<$Res> implements $BillsStateCopyWith<$Res> {
  factory _$BillsStateCopyWith(_BillsState value, $Res Function(_BillsState) _then) = __$BillsStateCopyWithImpl;
@override @useResult
$Res call({
 ViewStatus status, List<MemberBill> bills, bool isSubmitting, String? errorKey
});




}
/// @nodoc
class __$BillsStateCopyWithImpl<$Res>
    implements _$BillsStateCopyWith<$Res> {
  __$BillsStateCopyWithImpl(this._self, this._then);

  final _BillsState _self;
  final $Res Function(_BillsState) _then;

/// Create a copy of BillsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? bills = null,Object? isSubmitting = null,Object? errorKey = freezed,}) {
  return _then(_BillsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ViewStatus,bills: null == bills ? _self._bills : bills // ignore: cast_nullable_to_non_nullable
as List<MemberBill>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
