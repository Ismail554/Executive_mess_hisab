// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'member_home_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MemberHomeSnapshot {

 String get messId; String get cycleId; CycleStatus get cycleStatus; int get postedMealBalancePoisha; int get estimatedMealLiabilityPoisha; int get estimatedAvailableMealPoisha; int get suggestedTopUpPoisha; int get housingDuePoisha; int get provisionalMealRatePoisha; DateTime? get nextMealCutoffUtc;
/// Create a copy of MemberHomeSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberHomeSnapshotCopyWith<MemberHomeSnapshot> get copyWith => _$MemberHomeSnapshotCopyWithImpl<MemberHomeSnapshot>(this as MemberHomeSnapshot, _$identity);

  /// Serializes this MemberHomeSnapshot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MemberHomeSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberHomeSnapshot&&(identical(other.messId, _this.messId) || other.messId == _this.messId)&&(identical(other.cycleId, _this.cycleId) || other.cycleId == _this.cycleId)&&(identical(other.cycleStatus, _this.cycleStatus) || other.cycleStatus == _this.cycleStatus)&&(identical(other.postedMealBalancePoisha, _this.postedMealBalancePoisha) || other.postedMealBalancePoisha == _this.postedMealBalancePoisha)&&(identical(other.estimatedMealLiabilityPoisha, _this.estimatedMealLiabilityPoisha) || other.estimatedMealLiabilityPoisha == _this.estimatedMealLiabilityPoisha)&&(identical(other.estimatedAvailableMealPoisha, _this.estimatedAvailableMealPoisha) || other.estimatedAvailableMealPoisha == _this.estimatedAvailableMealPoisha)&&(identical(other.suggestedTopUpPoisha, _this.suggestedTopUpPoisha) || other.suggestedTopUpPoisha == _this.suggestedTopUpPoisha)&&(identical(other.housingDuePoisha, _this.housingDuePoisha) || other.housingDuePoisha == _this.housingDuePoisha)&&(identical(other.provisionalMealRatePoisha, _this.provisionalMealRatePoisha) || other.provisionalMealRatePoisha == _this.provisionalMealRatePoisha)&&(identical(other.nextMealCutoffUtc, _this.nextMealCutoffUtc) || other.nextMealCutoffUtc == _this.nextMealCutoffUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MemberHomeSnapshot;
  return Object.hash(runtimeType,_this.messId,_this.cycleId,_this.cycleStatus,_this.postedMealBalancePoisha,_this.estimatedMealLiabilityPoisha,_this.estimatedAvailableMealPoisha,_this.suggestedTopUpPoisha,_this.housingDuePoisha,_this.provisionalMealRatePoisha,_this.nextMealCutoffUtc);
}

@override
String toString() {
  final _this = this as MemberHomeSnapshot;
  return 'MemberHomeSnapshot(messId: ${_this.messId}, cycleId: ${_this.cycleId}, cycleStatus: ${_this.cycleStatus}, postedMealBalancePoisha: ${_this.postedMealBalancePoisha}, estimatedMealLiabilityPoisha: ${_this.estimatedMealLiabilityPoisha}, estimatedAvailableMealPoisha: ${_this.estimatedAvailableMealPoisha}, suggestedTopUpPoisha: ${_this.suggestedTopUpPoisha}, housingDuePoisha: ${_this.housingDuePoisha}, provisionalMealRatePoisha: ${_this.provisionalMealRatePoisha}, nextMealCutoffUtc: ${_this.nextMealCutoffUtc})';
}


}

/// @nodoc
abstract mixin class $MemberHomeSnapshotCopyWith<$Res>  {
  factory $MemberHomeSnapshotCopyWith(MemberHomeSnapshot value, $Res Function(MemberHomeSnapshot) _then) = _$MemberHomeSnapshotCopyWithImpl;
@useResult
$Res call({
 String messId, String cycleId, CycleStatus cycleStatus, int postedMealBalancePoisha, int estimatedMealLiabilityPoisha, int estimatedAvailableMealPoisha, int suggestedTopUpPoisha, int housingDuePoisha, int provisionalMealRatePoisha, DateTime? nextMealCutoffUtc
});




}
/// @nodoc
class _$MemberHomeSnapshotCopyWithImpl<$Res>
    implements $MemberHomeSnapshotCopyWith<$Res> {
  _$MemberHomeSnapshotCopyWithImpl(this._self, this._then);

  final MemberHomeSnapshot _self;
  final $Res Function(MemberHomeSnapshot) _then;

/// Create a copy of MemberHomeSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? messId = null,Object? cycleId = null,Object? cycleStatus = null,Object? postedMealBalancePoisha = null,Object? estimatedMealLiabilityPoisha = null,Object? estimatedAvailableMealPoisha = null,Object? suggestedTopUpPoisha = null,Object? housingDuePoisha = null,Object? provisionalMealRatePoisha = null,Object? nextMealCutoffUtc = freezed,}) {
  return _then(MemberHomeSnapshot(
messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,cycleId: null == cycleId ? _self.cycleId : cycleId // ignore: cast_nullable_to_non_nullable
as String,cycleStatus: null == cycleStatus ? _self.cycleStatus : cycleStatus // ignore: cast_nullable_to_non_nullable
as CycleStatus,postedMealBalancePoisha: null == postedMealBalancePoisha ? _self.postedMealBalancePoisha : postedMealBalancePoisha // ignore: cast_nullable_to_non_nullable
as int,estimatedMealLiabilityPoisha: null == estimatedMealLiabilityPoisha ? _self.estimatedMealLiabilityPoisha : estimatedMealLiabilityPoisha // ignore: cast_nullable_to_non_nullable
as int,estimatedAvailableMealPoisha: null == estimatedAvailableMealPoisha ? _self.estimatedAvailableMealPoisha : estimatedAvailableMealPoisha // ignore: cast_nullable_to_non_nullable
as int,suggestedTopUpPoisha: null == suggestedTopUpPoisha ? _self.suggestedTopUpPoisha : suggestedTopUpPoisha // ignore: cast_nullable_to_non_nullable
as int,housingDuePoisha: null == housingDuePoisha ? _self.housingDuePoisha : housingDuePoisha // ignore: cast_nullable_to_non_nullable
as int,provisionalMealRatePoisha: null == provisionalMealRatePoisha ? _self.provisionalMealRatePoisha : provisionalMealRatePoisha // ignore: cast_nullable_to_non_nullable
as int,nextMealCutoffUtc: freezed == nextMealCutoffUtc ? _self.nextMealCutoffUtc : nextMealCutoffUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [MemberHomeSnapshot].
extension MemberHomeSnapshotPatterns on MemberHomeSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemberHomeSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemberHomeSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemberHomeSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _MemberHomeSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemberHomeSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _MemberHomeSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String messId,  String cycleId,  CycleStatus cycleStatus,  int postedMealBalancePoisha,  int estimatedMealLiabilityPoisha,  int estimatedAvailableMealPoisha,  int suggestedTopUpPoisha,  int housingDuePoisha,  int provisionalMealRatePoisha,  DateTime? nextMealCutoffUtc)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemberHomeSnapshot() when $default != null:
return $default(_that.messId,_that.cycleId,_that.cycleStatus,_that.postedMealBalancePoisha,_that.estimatedMealLiabilityPoisha,_that.estimatedAvailableMealPoisha,_that.suggestedTopUpPoisha,_that.housingDuePoisha,_that.provisionalMealRatePoisha,_that.nextMealCutoffUtc);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String messId,  String cycleId,  CycleStatus cycleStatus,  int postedMealBalancePoisha,  int estimatedMealLiabilityPoisha,  int estimatedAvailableMealPoisha,  int suggestedTopUpPoisha,  int housingDuePoisha,  int provisionalMealRatePoisha,  DateTime? nextMealCutoffUtc)  $default,) {final _that = this;
switch (_that) {
case _MemberHomeSnapshot():
return $default(_that.messId,_that.cycleId,_that.cycleStatus,_that.postedMealBalancePoisha,_that.estimatedMealLiabilityPoisha,_that.estimatedAvailableMealPoisha,_that.suggestedTopUpPoisha,_that.housingDuePoisha,_that.provisionalMealRatePoisha,_that.nextMealCutoffUtc);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String messId,  String cycleId,  CycleStatus cycleStatus,  int postedMealBalancePoisha,  int estimatedMealLiabilityPoisha,  int estimatedAvailableMealPoisha,  int suggestedTopUpPoisha,  int housingDuePoisha,  int provisionalMealRatePoisha,  DateTime? nextMealCutoffUtc)?  $default,) {final _that = this;
switch (_that) {
case _MemberHomeSnapshot() when $default != null:
return $default(_that.messId,_that.cycleId,_that.cycleStatus,_that.postedMealBalancePoisha,_that.estimatedMealLiabilityPoisha,_that.estimatedAvailableMealPoisha,_that.suggestedTopUpPoisha,_that.housingDuePoisha,_that.provisionalMealRatePoisha,_that.nextMealCutoffUtc);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MemberHomeSnapshot extends MemberHomeSnapshot {
  const _MemberHomeSnapshot({required this.messId, required this.cycleId, this.cycleStatus = CycleStatus.open, this.postedMealBalancePoisha = 0, this.estimatedMealLiabilityPoisha = 0, this.estimatedAvailableMealPoisha = 0, this.suggestedTopUpPoisha = 0, this.housingDuePoisha = 0, this.provisionalMealRatePoisha = 0, this.nextMealCutoffUtc}): super._();
  factory _MemberHomeSnapshot.fromJson(Map<String, dynamic> json) => _$MemberHomeSnapshotFromJson(json);

@override final  String messId;
@override final  String cycleId;
@override@JsonKey() final  CycleStatus cycleStatus;
@override@JsonKey() final  int postedMealBalancePoisha;
@override@JsonKey() final  int estimatedMealLiabilityPoisha;
@override@JsonKey() final  int estimatedAvailableMealPoisha;
@override@JsonKey() final  int suggestedTopUpPoisha;
@override@JsonKey() final  int housingDuePoisha;
@override@JsonKey() final  int provisionalMealRatePoisha;
@override final  DateTime? nextMealCutoffUtc;

/// Create a copy of MemberHomeSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemberHomeSnapshotCopyWith<_MemberHomeSnapshot> get copyWith => __$MemberHomeSnapshotCopyWithImpl<_MemberHomeSnapshot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MemberHomeSnapshotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemberHomeSnapshot&&(identical(other.messId, messId) || other.messId == messId)&&(identical(other.cycleId, cycleId) || other.cycleId == cycleId)&&(identical(other.cycleStatus, cycleStatus) || other.cycleStatus == cycleStatus)&&(identical(other.postedMealBalancePoisha, postedMealBalancePoisha) || other.postedMealBalancePoisha == postedMealBalancePoisha)&&(identical(other.estimatedMealLiabilityPoisha, estimatedMealLiabilityPoisha) || other.estimatedMealLiabilityPoisha == estimatedMealLiabilityPoisha)&&(identical(other.estimatedAvailableMealPoisha, estimatedAvailableMealPoisha) || other.estimatedAvailableMealPoisha == estimatedAvailableMealPoisha)&&(identical(other.suggestedTopUpPoisha, suggestedTopUpPoisha) || other.suggestedTopUpPoisha == suggestedTopUpPoisha)&&(identical(other.housingDuePoisha, housingDuePoisha) || other.housingDuePoisha == housingDuePoisha)&&(identical(other.provisionalMealRatePoisha, provisionalMealRatePoisha) || other.provisionalMealRatePoisha == provisionalMealRatePoisha)&&(identical(other.nextMealCutoffUtc, nextMealCutoffUtc) || other.nextMealCutoffUtc == nextMealCutoffUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,messId,cycleId,cycleStatus,postedMealBalancePoisha,estimatedMealLiabilityPoisha,estimatedAvailableMealPoisha,suggestedTopUpPoisha,housingDuePoisha,provisionalMealRatePoisha,nextMealCutoffUtc);
}

@override
String toString() {
    return 'MemberHomeSnapshot(messId: $messId, cycleId: $cycleId, cycleStatus: $cycleStatus, postedMealBalancePoisha: $postedMealBalancePoisha, estimatedMealLiabilityPoisha: $estimatedMealLiabilityPoisha, estimatedAvailableMealPoisha: $estimatedAvailableMealPoisha, suggestedTopUpPoisha: $suggestedTopUpPoisha, housingDuePoisha: $housingDuePoisha, provisionalMealRatePoisha: $provisionalMealRatePoisha, nextMealCutoffUtc: $nextMealCutoffUtc)';
}


}

/// @nodoc
abstract mixin class _$MemberHomeSnapshotCopyWith<$Res> implements $MemberHomeSnapshotCopyWith<$Res> {
  factory _$MemberHomeSnapshotCopyWith(_MemberHomeSnapshot value, $Res Function(_MemberHomeSnapshot) _then) = __$MemberHomeSnapshotCopyWithImpl;
@override @useResult
$Res call({
 String messId, String cycleId, CycleStatus cycleStatus, int postedMealBalancePoisha, int estimatedMealLiabilityPoisha, int estimatedAvailableMealPoisha, int suggestedTopUpPoisha, int housingDuePoisha, int provisionalMealRatePoisha, DateTime? nextMealCutoffUtc
});




}
/// @nodoc
class __$MemberHomeSnapshotCopyWithImpl<$Res>
    implements _$MemberHomeSnapshotCopyWith<$Res> {
  __$MemberHomeSnapshotCopyWithImpl(this._self, this._then);

  final _MemberHomeSnapshot _self;
  final $Res Function(_MemberHomeSnapshot) _then;

/// Create a copy of MemberHomeSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? messId = null,Object? cycleId = null,Object? cycleStatus = null,Object? postedMealBalancePoisha = null,Object? estimatedMealLiabilityPoisha = null,Object? estimatedAvailableMealPoisha = null,Object? suggestedTopUpPoisha = null,Object? housingDuePoisha = null,Object? provisionalMealRatePoisha = null,Object? nextMealCutoffUtc = freezed,}) {
  return _then(_MemberHomeSnapshot(
messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,cycleId: null == cycleId ? _self.cycleId : cycleId // ignore: cast_nullable_to_non_nullable
as String,cycleStatus: null == cycleStatus ? _self.cycleStatus : cycleStatus // ignore: cast_nullable_to_non_nullable
as CycleStatus,postedMealBalancePoisha: null == postedMealBalancePoisha ? _self.postedMealBalancePoisha : postedMealBalancePoisha // ignore: cast_nullable_to_non_nullable
as int,estimatedMealLiabilityPoisha: null == estimatedMealLiabilityPoisha ? _self.estimatedMealLiabilityPoisha : estimatedMealLiabilityPoisha // ignore: cast_nullable_to_non_nullable
as int,estimatedAvailableMealPoisha: null == estimatedAvailableMealPoisha ? _self.estimatedAvailableMealPoisha : estimatedAvailableMealPoisha // ignore: cast_nullable_to_non_nullable
as int,suggestedTopUpPoisha: null == suggestedTopUpPoisha ? _self.suggestedTopUpPoisha : suggestedTopUpPoisha // ignore: cast_nullable_to_non_nullable
as int,housingDuePoisha: null == housingDuePoisha ? _self.housingDuePoisha : housingDuePoisha // ignore: cast_nullable_to_non_nullable
as int,provisionalMealRatePoisha: null == provisionalMealRatePoisha ? _self.provisionalMealRatePoisha : provisionalMealRatePoisha // ignore: cast_nullable_to_non_nullable
as int,nextMealCutoffUtc: freezed == nextMealCutoffUtc ? _self.nextMealCutoffUtc : nextMealCutoffUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
