// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wallet_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WalletState {

 ViewStatus get status; List<WalletSubmission> get submissions; List<BazarAdvance> get advances; List<SharedBazarItem> get sharedBazar; bool get isSubmitting; String? get errorKey;
/// Create a copy of WalletState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletStateCopyWith<WalletState> get copyWith => _$WalletStateCopyWithImpl<WalletState>(this as WalletState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WalletState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.submissions, _this.submissions)&&const DeepCollectionEquality().equals(other.advances, _this.advances)&&const DeepCollectionEquality().equals(other.sharedBazar, _this.sharedBazar)&&(identical(other.isSubmitting, _this.isSubmitting) || other.isSubmitting == _this.isSubmitting)&&(identical(other.errorKey, _this.errorKey) || other.errorKey == _this.errorKey));
}


@override
int get hashCode {
  final _this = this as WalletState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.submissions),const DeepCollectionEquality().hash(_this.advances),const DeepCollectionEquality().hash(_this.sharedBazar),_this.isSubmitting,_this.errorKey);
}

@override
String toString() {
  final _this = this as WalletState;
  return 'WalletState(status: ${_this.status}, submissions: ${_this.submissions}, advances: ${_this.advances}, sharedBazar: ${_this.sharedBazar}, isSubmitting: ${_this.isSubmitting}, errorKey: ${_this.errorKey})';
}


}

/// @nodoc
abstract mixin class $WalletStateCopyWith<$Res>  {
  factory $WalletStateCopyWith(WalletState value, $Res Function(WalletState) _then) = _$WalletStateCopyWithImpl;
@useResult
$Res call({
 ViewStatus status, List<WalletSubmission> submissions, List<BazarAdvance> advances, List<SharedBazarItem> sharedBazar, bool isSubmitting, String? errorKey
});




}
/// @nodoc
class _$WalletStateCopyWithImpl<$Res>
    implements $WalletStateCopyWith<$Res> {
  _$WalletStateCopyWithImpl(this._self, this._then);

  final WalletState _self;
  final $Res Function(WalletState) _then;

/// Create a copy of WalletState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? submissions = null,Object? advances = null,Object? sharedBazar = null,Object? isSubmitting = null,Object? errorKey = freezed,}) {
  return _then(WalletState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ViewStatus,submissions: null == submissions ? _self.submissions : submissions // ignore: cast_nullable_to_non_nullable
as List<WalletSubmission>,advances: null == advances ? _self.advances : advances // ignore: cast_nullable_to_non_nullable
as List<BazarAdvance>,sharedBazar: null == sharedBazar ? _self.sharedBazar : sharedBazar // ignore: cast_nullable_to_non_nullable
as List<SharedBazarItem>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WalletState].
extension WalletStatePatterns on WalletState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WalletState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WalletState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WalletState value)  $default,){
final _that = this;
switch (_that) {
case _WalletState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WalletState value)?  $default,){
final _that = this;
switch (_that) {
case _WalletState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ViewStatus status,  List<WalletSubmission> submissions,  List<BazarAdvance> advances,  List<SharedBazarItem> sharedBazar,  bool isSubmitting,  String? errorKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WalletState() when $default != null:
return $default(_that.status,_that.submissions,_that.advances,_that.sharedBazar,_that.isSubmitting,_that.errorKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ViewStatus status,  List<WalletSubmission> submissions,  List<BazarAdvance> advances,  List<SharedBazarItem> sharedBazar,  bool isSubmitting,  String? errorKey)  $default,) {final _that = this;
switch (_that) {
case _WalletState():
return $default(_that.status,_that.submissions,_that.advances,_that.sharedBazar,_that.isSubmitting,_that.errorKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ViewStatus status,  List<WalletSubmission> submissions,  List<BazarAdvance> advances,  List<SharedBazarItem> sharedBazar,  bool isSubmitting,  String? errorKey)?  $default,) {final _that = this;
switch (_that) {
case _WalletState() when $default != null:
return $default(_that.status,_that.submissions,_that.advances,_that.sharedBazar,_that.isSubmitting,_that.errorKey);case _:
  return null;

}
}

}

/// @nodoc


class _WalletState implements WalletState {
  const _WalletState({this.status = ViewStatus.loading,  List<WalletSubmission> submissions = const <WalletSubmission>[],  List<BazarAdvance> advances = const <BazarAdvance>[],  List<SharedBazarItem> sharedBazar = const <SharedBazarItem>[], this.isSubmitting = false, this.errorKey}): _submissions = submissions,_advances = advances,_sharedBazar = sharedBazar;
  

@override@JsonKey() final  ViewStatus status;
 final  List<WalletSubmission> _submissions;
@override@JsonKey() List<WalletSubmission> get submissions {
  if (_submissions is EqualUnmodifiableListView) return _submissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_submissions);
}

 final  List<BazarAdvance> _advances;
@override@JsonKey() List<BazarAdvance> get advances {
  if (_advances is EqualUnmodifiableListView) return _advances;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_advances);
}

 final  List<SharedBazarItem> _sharedBazar;
@override@JsonKey() List<SharedBazarItem> get sharedBazar {
  if (_sharedBazar is EqualUnmodifiableListView) return _sharedBazar;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sharedBazar);
}

@override@JsonKey() final  bool isSubmitting;
@override final  String? errorKey;

/// Create a copy of WalletState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WalletStateCopyWith<_WalletState> get copyWith => __$WalletStateCopyWithImpl<_WalletState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WalletState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.submissions, _submissions)&&const DeepCollectionEquality().equals(other.advances, _advances)&&const DeepCollectionEquality().equals(other.sharedBazar, _sharedBazar)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.errorKey, errorKey) || other.errorKey == errorKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_submissions),const DeepCollectionEquality().hash(_advances),const DeepCollectionEquality().hash(_sharedBazar),isSubmitting,errorKey);
}

@override
String toString() {
    return 'WalletState(status: $status, submissions: $submissions, advances: $advances, sharedBazar: $sharedBazar, isSubmitting: $isSubmitting, errorKey: $errorKey)';
}


}

/// @nodoc
abstract mixin class _$WalletStateCopyWith<$Res> implements $WalletStateCopyWith<$Res> {
  factory _$WalletStateCopyWith(_WalletState value, $Res Function(_WalletState) _then) = __$WalletStateCopyWithImpl;
@override @useResult
$Res call({
 ViewStatus status, List<WalletSubmission> submissions, List<BazarAdvance> advances, List<SharedBazarItem> sharedBazar, bool isSubmitting, String? errorKey
});




}
/// @nodoc
class __$WalletStateCopyWithImpl<$Res>
    implements _$WalletStateCopyWith<$Res> {
  __$WalletStateCopyWithImpl(this._self, this._then);

  final _WalletState _self;
  final $Res Function(_WalletState) _then;

/// Create a copy of WalletState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? submissions = null,Object? advances = null,Object? sharedBazar = null,Object? isSubmitting = null,Object? errorKey = freezed,}) {
  return _then(_WalletState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ViewStatus,submissions: null == submissions ? _self._submissions : submissions // ignore: cast_nullable_to_non_nullable
as List<WalletSubmission>,advances: null == advances ? _self._advances : advances // ignore: cast_nullable_to_non_nullable
as List<BazarAdvance>,sharedBazar: null == sharedBazar ? _self._sharedBazar : sharedBazar // ignore: cast_nullable_to_non_nullable
as List<SharedBazarItem>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
