// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meals_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MealsState {

 ViewStatus get status; String get selectedDateIso; List<MealOrder> get orders; bool get isSubmitting; String? get errorKey;
/// Create a copy of MealsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealsStateCopyWith<MealsState> get copyWith => _$MealsStateCopyWithImpl<MealsState>(this as MealsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MealsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealsState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.selectedDateIso, _this.selectedDateIso) || other.selectedDateIso == _this.selectedDateIso)&&const DeepCollectionEquality().equals(other.orders, _this.orders)&&(identical(other.isSubmitting, _this.isSubmitting) || other.isSubmitting == _this.isSubmitting)&&(identical(other.errorKey, _this.errorKey) || other.errorKey == _this.errorKey));
}


@override
int get hashCode {
  final _this = this as MealsState;
  return Object.hash(runtimeType,_this.status,_this.selectedDateIso,const DeepCollectionEquality().hash(_this.orders),_this.isSubmitting,_this.errorKey);
}

@override
String toString() {
  final _this = this as MealsState;
  return 'MealsState(status: ${_this.status}, selectedDateIso: ${_this.selectedDateIso}, orders: ${_this.orders}, isSubmitting: ${_this.isSubmitting}, errorKey: ${_this.errorKey})';
}


}

/// @nodoc
abstract mixin class $MealsStateCopyWith<$Res>  {
  factory $MealsStateCopyWith(MealsState value, $Res Function(MealsState) _then) = _$MealsStateCopyWithImpl;
@useResult
$Res call({
 ViewStatus status, String selectedDateIso, List<MealOrder> orders, bool isSubmitting, String? errorKey
});




}
/// @nodoc
class _$MealsStateCopyWithImpl<$Res>
    implements $MealsStateCopyWith<$Res> {
  _$MealsStateCopyWithImpl(this._self, this._then);

  final MealsState _self;
  final $Res Function(MealsState) _then;

/// Create a copy of MealsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? selectedDateIso = null,Object? orders = null,Object? isSubmitting = null,Object? errorKey = freezed,}) {
  return _then(MealsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ViewStatus,selectedDateIso: null == selectedDateIso ? _self.selectedDateIso : selectedDateIso // ignore: cast_nullable_to_non_nullable
as String,orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as List<MealOrder>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MealsState].
extension MealsStatePatterns on MealsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealsState value)  $default,){
final _that = this;
switch (_that) {
case _MealsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealsState value)?  $default,){
final _that = this;
switch (_that) {
case _MealsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ViewStatus status,  String selectedDateIso,  List<MealOrder> orders,  bool isSubmitting,  String? errorKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealsState() when $default != null:
return $default(_that.status,_that.selectedDateIso,_that.orders,_that.isSubmitting,_that.errorKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ViewStatus status,  String selectedDateIso,  List<MealOrder> orders,  bool isSubmitting,  String? errorKey)  $default,) {final _that = this;
switch (_that) {
case _MealsState():
return $default(_that.status,_that.selectedDateIso,_that.orders,_that.isSubmitting,_that.errorKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ViewStatus status,  String selectedDateIso,  List<MealOrder> orders,  bool isSubmitting,  String? errorKey)?  $default,) {final _that = this;
switch (_that) {
case _MealsState() when $default != null:
return $default(_that.status,_that.selectedDateIso,_that.orders,_that.isSubmitting,_that.errorKey);case _:
  return null;

}
}

}

/// @nodoc


class _MealsState implements MealsState {
  const _MealsState({this.status = ViewStatus.loading, this.selectedDateIso = '',  List<MealOrder> orders = const <MealOrder>[], this.isSubmitting = false, this.errorKey}): _orders = orders;
  

@override@JsonKey() final  ViewStatus status;
@override@JsonKey() final  String selectedDateIso;
 final  List<MealOrder> _orders;
@override@JsonKey() List<MealOrder> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}

@override@JsonKey() final  bool isSubmitting;
@override final  String? errorKey;

/// Create a copy of MealsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealsStateCopyWith<_MealsState> get copyWith => __$MealsStateCopyWithImpl<_MealsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealsState&&(identical(other.status, status) || other.status == status)&&(identical(other.selectedDateIso, selectedDateIso) || other.selectedDateIso == selectedDateIso)&&const DeepCollectionEquality().equals(other.orders, _orders)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.errorKey, errorKey) || other.errorKey == errorKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,selectedDateIso,const DeepCollectionEquality().hash(_orders),isSubmitting,errorKey);
}

@override
String toString() {
    return 'MealsState(status: $status, selectedDateIso: $selectedDateIso, orders: $orders, isSubmitting: $isSubmitting, errorKey: $errorKey)';
}


}

/// @nodoc
abstract mixin class _$MealsStateCopyWith<$Res> implements $MealsStateCopyWith<$Res> {
  factory _$MealsStateCopyWith(_MealsState value, $Res Function(_MealsState) _then) = __$MealsStateCopyWithImpl;
@override @useResult
$Res call({
 ViewStatus status, String selectedDateIso, List<MealOrder> orders, bool isSubmitting, String? errorKey
});




}
/// @nodoc
class __$MealsStateCopyWithImpl<$Res>
    implements _$MealsStateCopyWith<$Res> {
  __$MealsStateCopyWithImpl(this._self, this._then);

  final _MealsState _self;
  final $Res Function(_MealsState) _then;

/// Create a copy of MealsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? selectedDateIso = null,Object? orders = null,Object? isSubmitting = null,Object? errorKey = freezed,}) {
  return _then(_MealsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ViewStatus,selectedDateIso: null == selectedDateIso ? _self.selectedDateIso : selectedDateIso // ignore: cast_nullable_to_non_nullable
as String,orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<MealOrder>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
