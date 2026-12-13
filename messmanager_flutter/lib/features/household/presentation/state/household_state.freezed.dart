// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'household_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HouseholdState {

 ViewStatus get status; List<HouseholdNotice> get notices; List<DutyItem> get duties; List<DisputeItem> get disputes; bool get isSubmitting; String? get errorKey;
/// Create a copy of HouseholdState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HouseholdStateCopyWith<HouseholdState> get copyWith => _$HouseholdStateCopyWithImpl<HouseholdState>(this as HouseholdState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HouseholdState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HouseholdState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.notices, _this.notices)&&const DeepCollectionEquality().equals(other.duties, _this.duties)&&const DeepCollectionEquality().equals(other.disputes, _this.disputes)&&(identical(other.isSubmitting, _this.isSubmitting) || other.isSubmitting == _this.isSubmitting)&&(identical(other.errorKey, _this.errorKey) || other.errorKey == _this.errorKey));
}


@override
int get hashCode {
  final _this = this as HouseholdState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.notices),const DeepCollectionEquality().hash(_this.duties),const DeepCollectionEquality().hash(_this.disputes),_this.isSubmitting,_this.errorKey);
}

@override
String toString() {
  final _this = this as HouseholdState;
  return 'HouseholdState(status: ${_this.status}, notices: ${_this.notices}, duties: ${_this.duties}, disputes: ${_this.disputes}, isSubmitting: ${_this.isSubmitting}, errorKey: ${_this.errorKey})';
}


}

/// @nodoc
abstract mixin class $HouseholdStateCopyWith<$Res>  {
  factory $HouseholdStateCopyWith(HouseholdState value, $Res Function(HouseholdState) _then) = _$HouseholdStateCopyWithImpl;
@useResult
$Res call({
 ViewStatus status, List<HouseholdNotice> notices, List<DutyItem> duties, List<DisputeItem> disputes, bool isSubmitting, String? errorKey
});




}
/// @nodoc
class _$HouseholdStateCopyWithImpl<$Res>
    implements $HouseholdStateCopyWith<$Res> {
  _$HouseholdStateCopyWithImpl(this._self, this._then);

  final HouseholdState _self;
  final $Res Function(HouseholdState) _then;

/// Create a copy of HouseholdState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? notices = null,Object? duties = null,Object? disputes = null,Object? isSubmitting = null,Object? errorKey = freezed,}) {
  return _then(HouseholdState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ViewStatus,notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<HouseholdNotice>,duties: null == duties ? _self.duties : duties // ignore: cast_nullable_to_non_nullable
as List<DutyItem>,disputes: null == disputes ? _self.disputes : disputes // ignore: cast_nullable_to_non_nullable
as List<DisputeItem>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HouseholdState].
extension HouseholdStatePatterns on HouseholdState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HouseholdState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HouseholdState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HouseholdState value)  $default,){
final _that = this;
switch (_that) {
case _HouseholdState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HouseholdState value)?  $default,){
final _that = this;
switch (_that) {
case _HouseholdState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ViewStatus status,  List<HouseholdNotice> notices,  List<DutyItem> duties,  List<DisputeItem> disputes,  bool isSubmitting,  String? errorKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HouseholdState() when $default != null:
return $default(_that.status,_that.notices,_that.duties,_that.disputes,_that.isSubmitting,_that.errorKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ViewStatus status,  List<HouseholdNotice> notices,  List<DutyItem> duties,  List<DisputeItem> disputes,  bool isSubmitting,  String? errorKey)  $default,) {final _that = this;
switch (_that) {
case _HouseholdState():
return $default(_that.status,_that.notices,_that.duties,_that.disputes,_that.isSubmitting,_that.errorKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ViewStatus status,  List<HouseholdNotice> notices,  List<DutyItem> duties,  List<DisputeItem> disputes,  bool isSubmitting,  String? errorKey)?  $default,) {final _that = this;
switch (_that) {
case _HouseholdState() when $default != null:
return $default(_that.status,_that.notices,_that.duties,_that.disputes,_that.isSubmitting,_that.errorKey);case _:
  return null;

}
}

}

/// @nodoc


class _HouseholdState implements HouseholdState {
  const _HouseholdState({this.status = ViewStatus.loading,  List<HouseholdNotice> notices = const <HouseholdNotice>[],  List<DutyItem> duties = const <DutyItem>[],  List<DisputeItem> disputes = const <DisputeItem>[], this.isSubmitting = false, this.errorKey}): _notices = notices,_duties = duties,_disputes = disputes;
  

@override@JsonKey() final  ViewStatus status;
 final  List<HouseholdNotice> _notices;
@override@JsonKey() List<HouseholdNotice> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}

 final  List<DutyItem> _duties;
@override@JsonKey() List<DutyItem> get duties {
  if (_duties is EqualUnmodifiableListView) return _duties;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_duties);
}

 final  List<DisputeItem> _disputes;
@override@JsonKey() List<DisputeItem> get disputes {
  if (_disputes is EqualUnmodifiableListView) return _disputes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_disputes);
}

@override@JsonKey() final  bool isSubmitting;
@override final  String? errorKey;

/// Create a copy of HouseholdState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HouseholdStateCopyWith<_HouseholdState> get copyWith => __$HouseholdStateCopyWithImpl<_HouseholdState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HouseholdState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.notices, _notices)&&const DeepCollectionEquality().equals(other.duties, _duties)&&const DeepCollectionEquality().equals(other.disputes, _disputes)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.errorKey, errorKey) || other.errorKey == errorKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_notices),const DeepCollectionEquality().hash(_duties),const DeepCollectionEquality().hash(_disputes),isSubmitting,errorKey);
}

@override
String toString() {
    return 'HouseholdState(status: $status, notices: $notices, duties: $duties, disputes: $disputes, isSubmitting: $isSubmitting, errorKey: $errorKey)';
}


}

/// @nodoc
abstract mixin class _$HouseholdStateCopyWith<$Res> implements $HouseholdStateCopyWith<$Res> {
  factory _$HouseholdStateCopyWith(_HouseholdState value, $Res Function(_HouseholdState) _then) = __$HouseholdStateCopyWithImpl;
@override @useResult
$Res call({
 ViewStatus status, List<HouseholdNotice> notices, List<DutyItem> duties, List<DisputeItem> disputes, bool isSubmitting, String? errorKey
});




}
/// @nodoc
class __$HouseholdStateCopyWithImpl<$Res>
    implements _$HouseholdStateCopyWith<$Res> {
  __$HouseholdStateCopyWithImpl(this._self, this._then);

  final _HouseholdState _self;
  final $Res Function(_HouseholdState) _then;

/// Create a copy of HouseholdState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? notices = null,Object? duties = null,Object? disputes = null,Object? isSubmitting = null,Object? errorKey = freezed,}) {
  return _then(_HouseholdState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ViewStatus,notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<HouseholdNotice>,duties: null == duties ? _self._duties : duties // ignore: cast_nullable_to_non_nullable
as List<DutyItem>,disputes: null == disputes ? _self._disputes : disputes // ignore: cast_nullable_to_non_nullable
as List<DisputeItem>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
