// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'manager_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ManagerState {

 ViewStatus get status; CycleFinancialSummary? get summary; List<FinancialAlert> get alerts; List<WalletSubmission> get pendingSubmissions; List<BazarAdvance> get advances; Map<MealSlot, int> get cookCounts; bool get isSubmitting; String? get errorKey;
/// Create a copy of ManagerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManagerStateCopyWith<ManagerState> get copyWith => _$ManagerStateCopyWithImpl<ManagerState>(this as ManagerState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ManagerState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManagerState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&const DeepCollectionEquality().equals(other.alerts, _this.alerts)&&const DeepCollectionEquality().equals(other.pendingSubmissions, _this.pendingSubmissions)&&const DeepCollectionEquality().equals(other.advances, _this.advances)&&const DeepCollectionEquality().equals(other.cookCounts, _this.cookCounts)&&(identical(other.isSubmitting, _this.isSubmitting) || other.isSubmitting == _this.isSubmitting)&&(identical(other.errorKey, _this.errorKey) || other.errorKey == _this.errorKey));
}


@override
int get hashCode {
  final _this = this as ManagerState;
  return Object.hash(runtimeType,_this.status,_this.summary,const DeepCollectionEquality().hash(_this.alerts),const DeepCollectionEquality().hash(_this.pendingSubmissions),const DeepCollectionEquality().hash(_this.advances),const DeepCollectionEquality().hash(_this.cookCounts),_this.isSubmitting,_this.errorKey);
}

@override
String toString() {
  final _this = this as ManagerState;
  return 'ManagerState(status: ${_this.status}, summary: ${_this.summary}, alerts: ${_this.alerts}, pendingSubmissions: ${_this.pendingSubmissions}, advances: ${_this.advances}, cookCounts: ${_this.cookCounts}, isSubmitting: ${_this.isSubmitting}, errorKey: ${_this.errorKey})';
}


}

/// @nodoc
abstract mixin class $ManagerStateCopyWith<$Res>  {
  factory $ManagerStateCopyWith(ManagerState value, $Res Function(ManagerState) _then) = _$ManagerStateCopyWithImpl;
@useResult
$Res call({
 ViewStatus status, CycleFinancialSummary? summary, List<FinancialAlert> alerts, List<WalletSubmission> pendingSubmissions, List<BazarAdvance> advances, Map<MealSlot, int> cookCounts, bool isSubmitting, String? errorKey
});


$CycleFinancialSummaryCopyWith<$Res>? get summary;

}
/// @nodoc
class _$ManagerStateCopyWithImpl<$Res>
    implements $ManagerStateCopyWith<$Res> {
  _$ManagerStateCopyWithImpl(this._self, this._then);

  final ManagerState _self;
  final $Res Function(ManagerState) _then;

/// Create a copy of ManagerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? summary = freezed,Object? alerts = null,Object? pendingSubmissions = null,Object? advances = null,Object? cookCounts = null,Object? isSubmitting = null,Object? errorKey = freezed,}) {
  return _then(ManagerState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ViewStatus,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as CycleFinancialSummary?,alerts: null == alerts ? _self.alerts : alerts // ignore: cast_nullable_to_non_nullable
as List<FinancialAlert>,pendingSubmissions: null == pendingSubmissions ? _self.pendingSubmissions : pendingSubmissions // ignore: cast_nullable_to_non_nullable
as List<WalletSubmission>,advances: null == advances ? _self.advances : advances // ignore: cast_nullable_to_non_nullable
as List<BazarAdvance>,cookCounts: null == cookCounts ? _self.cookCounts : cookCounts // ignore: cast_nullable_to_non_nullable
as Map<MealSlot, int>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ManagerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CycleFinancialSummaryCopyWith<$Res>? get summary {
    if (_self.summary == null) {
    return null;
  }

  return $CycleFinancialSummaryCopyWith<$Res>(_self.summary!, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [ManagerState].
extension ManagerStatePatterns on ManagerState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ManagerState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ManagerState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ManagerState value)  $default,){
final _that = this;
switch (_that) {
case _ManagerState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ManagerState value)?  $default,){
final _that = this;
switch (_that) {
case _ManagerState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ViewStatus status,  CycleFinancialSummary? summary,  List<FinancialAlert> alerts,  List<WalletSubmission> pendingSubmissions,  List<BazarAdvance> advances,  Map<MealSlot, int> cookCounts,  bool isSubmitting,  String? errorKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ManagerState() when $default != null:
return $default(_that.status,_that.summary,_that.alerts,_that.pendingSubmissions,_that.advances,_that.cookCounts,_that.isSubmitting,_that.errorKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ViewStatus status,  CycleFinancialSummary? summary,  List<FinancialAlert> alerts,  List<WalletSubmission> pendingSubmissions,  List<BazarAdvance> advances,  Map<MealSlot, int> cookCounts,  bool isSubmitting,  String? errorKey)  $default,) {final _that = this;
switch (_that) {
case _ManagerState():
return $default(_that.status,_that.summary,_that.alerts,_that.pendingSubmissions,_that.advances,_that.cookCounts,_that.isSubmitting,_that.errorKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ViewStatus status,  CycleFinancialSummary? summary,  List<FinancialAlert> alerts,  List<WalletSubmission> pendingSubmissions,  List<BazarAdvance> advances,  Map<MealSlot, int> cookCounts,  bool isSubmitting,  String? errorKey)?  $default,) {final _that = this;
switch (_that) {
case _ManagerState() when $default != null:
return $default(_that.status,_that.summary,_that.alerts,_that.pendingSubmissions,_that.advances,_that.cookCounts,_that.isSubmitting,_that.errorKey);case _:
  return null;

}
}

}

/// @nodoc


class _ManagerState implements ManagerState {
  const _ManagerState({this.status = ViewStatus.loading, this.summary,  List<FinancialAlert> alerts = const <FinancialAlert>[],  List<WalletSubmission> pendingSubmissions = const <WalletSubmission>[],  List<BazarAdvance> advances = const <BazarAdvance>[],  Map<MealSlot, int> cookCounts = const <MealSlot, int>{}, this.isSubmitting = false, this.errorKey}): _alerts = alerts,_pendingSubmissions = pendingSubmissions,_advances = advances,_cookCounts = cookCounts;
  

@override@JsonKey() final  ViewStatus status;
@override final  CycleFinancialSummary? summary;
 final  List<FinancialAlert> _alerts;
@override@JsonKey() List<FinancialAlert> get alerts {
  if (_alerts is EqualUnmodifiableListView) return _alerts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alerts);
}

 final  List<WalletSubmission> _pendingSubmissions;
@override@JsonKey() List<WalletSubmission> get pendingSubmissions {
  if (_pendingSubmissions is EqualUnmodifiableListView) return _pendingSubmissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pendingSubmissions);
}

 final  List<BazarAdvance> _advances;
@override@JsonKey() List<BazarAdvance> get advances {
  if (_advances is EqualUnmodifiableListView) return _advances;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_advances);
}

 final  Map<MealSlot, int> _cookCounts;
@override@JsonKey() Map<MealSlot, int> get cookCounts {
  if (_cookCounts is EqualUnmodifiableMapView) return _cookCounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_cookCounts);
}

@override@JsonKey() final  bool isSubmitting;
@override final  String? errorKey;

/// Create a copy of ManagerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManagerStateCopyWith<_ManagerState> get copyWith => __$ManagerStateCopyWithImpl<_ManagerState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ManagerState&&(identical(other.status, status) || other.status == status)&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.alerts, _alerts)&&const DeepCollectionEquality().equals(other.pendingSubmissions, _pendingSubmissions)&&const DeepCollectionEquality().equals(other.advances, _advances)&&const DeepCollectionEquality().equals(other.cookCounts, _cookCounts)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.errorKey, errorKey) || other.errorKey == errorKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,summary,const DeepCollectionEquality().hash(_alerts),const DeepCollectionEquality().hash(_pendingSubmissions),const DeepCollectionEquality().hash(_advances),const DeepCollectionEquality().hash(_cookCounts),isSubmitting,errorKey);
}

@override
String toString() {
    return 'ManagerState(status: $status, summary: $summary, alerts: $alerts, pendingSubmissions: $pendingSubmissions, advances: $advances, cookCounts: $cookCounts, isSubmitting: $isSubmitting, errorKey: $errorKey)';
}


}

/// @nodoc
abstract mixin class _$ManagerStateCopyWith<$Res> implements $ManagerStateCopyWith<$Res> {
  factory _$ManagerStateCopyWith(_ManagerState value, $Res Function(_ManagerState) _then) = __$ManagerStateCopyWithImpl;
@override @useResult
$Res call({
 ViewStatus status, CycleFinancialSummary? summary, List<FinancialAlert> alerts, List<WalletSubmission> pendingSubmissions, List<BazarAdvance> advances, Map<MealSlot, int> cookCounts, bool isSubmitting, String? errorKey
});


@override $CycleFinancialSummaryCopyWith<$Res>? get summary;

}
/// @nodoc
class __$ManagerStateCopyWithImpl<$Res>
    implements _$ManagerStateCopyWith<$Res> {
  __$ManagerStateCopyWithImpl(this._self, this._then);

  final _ManagerState _self;
  final $Res Function(_ManagerState) _then;

/// Create a copy of ManagerState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? summary = freezed,Object? alerts = null,Object? pendingSubmissions = null,Object? advances = null,Object? cookCounts = null,Object? isSubmitting = null,Object? errorKey = freezed,}) {
  return _then(_ManagerState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ViewStatus,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as CycleFinancialSummary?,alerts: null == alerts ? _self._alerts : alerts // ignore: cast_nullable_to_non_nullable
as List<FinancialAlert>,pendingSubmissions: null == pendingSubmissions ? _self._pendingSubmissions : pendingSubmissions // ignore: cast_nullable_to_non_nullable
as List<WalletSubmission>,advances: null == advances ? _self._advances : advances // ignore: cast_nullable_to_non_nullable
as List<BazarAdvance>,cookCounts: null == cookCounts ? _self._cookCounts : cookCounts // ignore: cast_nullable_to_non_nullable
as Map<MealSlot, int>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ManagerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CycleFinancialSummaryCopyWith<$Res>? get summary {
    if (_self.summary == null) {
    return null;
  }

  return $CycleFinancialSummaryCopyWith<$Res>(_self.summary!, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

// dart format on
