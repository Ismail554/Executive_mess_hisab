// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wallet_submission.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WalletSubmission {

 String get id; String get messId; String get cycleId; SubmissionType get type; FundType get fundType; SubmissionStatus get status; int get originalAmountPoisha; int? get approvedAmountPoisha; FundingSourceType? get fundingSource; int get advanceAllocatedPoisha; int get personalCreditPoisha; String? get reason; DateTime? get submittedAtUtc;
/// Create a copy of WalletSubmission
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletSubmissionCopyWith<WalletSubmission> get copyWith => _$WalletSubmissionCopyWithImpl<WalletSubmission>(this as WalletSubmission, _$identity);

  /// Serializes this WalletSubmission to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WalletSubmission;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletSubmission&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.messId, _this.messId) || other.messId == _this.messId)&&(identical(other.cycleId, _this.cycleId) || other.cycleId == _this.cycleId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.fundType, _this.fundType) || other.fundType == _this.fundType)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.originalAmountPoisha, _this.originalAmountPoisha) || other.originalAmountPoisha == _this.originalAmountPoisha)&&(identical(other.approvedAmountPoisha, _this.approvedAmountPoisha) || other.approvedAmountPoisha == _this.approvedAmountPoisha)&&(identical(other.fundingSource, _this.fundingSource) || other.fundingSource == _this.fundingSource)&&(identical(other.advanceAllocatedPoisha, _this.advanceAllocatedPoisha) || other.advanceAllocatedPoisha == _this.advanceAllocatedPoisha)&&(identical(other.personalCreditPoisha, _this.personalCreditPoisha) || other.personalCreditPoisha == _this.personalCreditPoisha)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.submittedAtUtc, _this.submittedAtUtc) || other.submittedAtUtc == _this.submittedAtUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WalletSubmission;
  return Object.hash(runtimeType,_this.id,_this.messId,_this.cycleId,_this.type,_this.fundType,_this.status,_this.originalAmountPoisha,_this.approvedAmountPoisha,_this.fundingSource,_this.advanceAllocatedPoisha,_this.personalCreditPoisha,_this.reason,_this.submittedAtUtc);
}

@override
String toString() {
  final _this = this as WalletSubmission;
  return 'WalletSubmission(id: ${_this.id}, messId: ${_this.messId}, cycleId: ${_this.cycleId}, type: ${_this.type}, fundType: ${_this.fundType}, status: ${_this.status}, originalAmountPoisha: ${_this.originalAmountPoisha}, approvedAmountPoisha: ${_this.approvedAmountPoisha}, fundingSource: ${_this.fundingSource}, advanceAllocatedPoisha: ${_this.advanceAllocatedPoisha}, personalCreditPoisha: ${_this.personalCreditPoisha}, reason: ${_this.reason}, submittedAtUtc: ${_this.submittedAtUtc})';
}


}

/// @nodoc
abstract mixin class $WalletSubmissionCopyWith<$Res>  {
  factory $WalletSubmissionCopyWith(WalletSubmission value, $Res Function(WalletSubmission) _then) = _$WalletSubmissionCopyWithImpl;
@useResult
$Res call({
 String id, String messId, String cycleId, SubmissionType type, FundType fundType, SubmissionStatus status, int originalAmountPoisha, int? approvedAmountPoisha, FundingSourceType? fundingSource, int advanceAllocatedPoisha, int personalCreditPoisha, String? reason, DateTime? submittedAtUtc
});




}
/// @nodoc
class _$WalletSubmissionCopyWithImpl<$Res>
    implements $WalletSubmissionCopyWith<$Res> {
  _$WalletSubmissionCopyWithImpl(this._self, this._then);

  final WalletSubmission _self;
  final $Res Function(WalletSubmission) _then;

/// Create a copy of WalletSubmission
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? messId = null,Object? cycleId = null,Object? type = null,Object? fundType = null,Object? status = null,Object? originalAmountPoisha = null,Object? approvedAmountPoisha = freezed,Object? fundingSource = freezed,Object? advanceAllocatedPoisha = null,Object? personalCreditPoisha = null,Object? reason = freezed,Object? submittedAtUtc = freezed,}) {
  return _then(WalletSubmission(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,cycleId: null == cycleId ? _self.cycleId : cycleId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SubmissionType,fundType: null == fundType ? _self.fundType : fundType // ignore: cast_nullable_to_non_nullable
as FundType,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SubmissionStatus,originalAmountPoisha: null == originalAmountPoisha ? _self.originalAmountPoisha : originalAmountPoisha // ignore: cast_nullable_to_non_nullable
as int,approvedAmountPoisha: freezed == approvedAmountPoisha ? _self.approvedAmountPoisha : approvedAmountPoisha // ignore: cast_nullable_to_non_nullable
as int?,fundingSource: freezed == fundingSource ? _self.fundingSource : fundingSource // ignore: cast_nullable_to_non_nullable
as FundingSourceType?,advanceAllocatedPoisha: null == advanceAllocatedPoisha ? _self.advanceAllocatedPoisha : advanceAllocatedPoisha // ignore: cast_nullable_to_non_nullable
as int,personalCreditPoisha: null == personalCreditPoisha ? _self.personalCreditPoisha : personalCreditPoisha // ignore: cast_nullable_to_non_nullable
as int,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,submittedAtUtc: freezed == submittedAtUtc ? _self.submittedAtUtc : submittedAtUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [WalletSubmission].
extension WalletSubmissionPatterns on WalletSubmission {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WalletSubmission value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WalletSubmission() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WalletSubmission value)  $default,){
final _that = this;
switch (_that) {
case _WalletSubmission():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WalletSubmission value)?  $default,){
final _that = this;
switch (_that) {
case _WalletSubmission() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String messId,  String cycleId,  SubmissionType type,  FundType fundType,  SubmissionStatus status,  int originalAmountPoisha,  int? approvedAmountPoisha,  FundingSourceType? fundingSource,  int advanceAllocatedPoisha,  int personalCreditPoisha,  String? reason,  DateTime? submittedAtUtc)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WalletSubmission() when $default != null:
return $default(_that.id,_that.messId,_that.cycleId,_that.type,_that.fundType,_that.status,_that.originalAmountPoisha,_that.approvedAmountPoisha,_that.fundingSource,_that.advanceAllocatedPoisha,_that.personalCreditPoisha,_that.reason,_that.submittedAtUtc);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String messId,  String cycleId,  SubmissionType type,  FundType fundType,  SubmissionStatus status,  int originalAmountPoisha,  int? approvedAmountPoisha,  FundingSourceType? fundingSource,  int advanceAllocatedPoisha,  int personalCreditPoisha,  String? reason,  DateTime? submittedAtUtc)  $default,) {final _that = this;
switch (_that) {
case _WalletSubmission():
return $default(_that.id,_that.messId,_that.cycleId,_that.type,_that.fundType,_that.status,_that.originalAmountPoisha,_that.approvedAmountPoisha,_that.fundingSource,_that.advanceAllocatedPoisha,_that.personalCreditPoisha,_that.reason,_that.submittedAtUtc);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String messId,  String cycleId,  SubmissionType type,  FundType fundType,  SubmissionStatus status,  int originalAmountPoisha,  int? approvedAmountPoisha,  FundingSourceType? fundingSource,  int advanceAllocatedPoisha,  int personalCreditPoisha,  String? reason,  DateTime? submittedAtUtc)?  $default,) {final _that = this;
switch (_that) {
case _WalletSubmission() when $default != null:
return $default(_that.id,_that.messId,_that.cycleId,_that.type,_that.fundType,_that.status,_that.originalAmountPoisha,_that.approvedAmountPoisha,_that.fundingSource,_that.advanceAllocatedPoisha,_that.personalCreditPoisha,_that.reason,_that.submittedAtUtc);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WalletSubmission extends WalletSubmission {
  const _WalletSubmission({required this.id, required this.messId, required this.cycleId, required this.type, required this.fundType, this.status = SubmissionStatus.pending, required this.originalAmountPoisha, this.approvedAmountPoisha, this.fundingSource, this.advanceAllocatedPoisha = 0, this.personalCreditPoisha = 0, this.reason, this.submittedAtUtc}): super._();
  factory _WalletSubmission.fromJson(Map<String, dynamic> json) => _$WalletSubmissionFromJson(json);

@override final  String id;
@override final  String messId;
@override final  String cycleId;
@override final  SubmissionType type;
@override final  FundType fundType;
@override@JsonKey() final  SubmissionStatus status;
@override final  int originalAmountPoisha;
@override final  int? approvedAmountPoisha;
@override final  FundingSourceType? fundingSource;
@override@JsonKey() final  int advanceAllocatedPoisha;
@override@JsonKey() final  int personalCreditPoisha;
@override final  String? reason;
@override final  DateTime? submittedAtUtc;

/// Create a copy of WalletSubmission
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WalletSubmissionCopyWith<_WalletSubmission> get copyWith => __$WalletSubmissionCopyWithImpl<_WalletSubmission>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WalletSubmissionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WalletSubmission&&(identical(other.id, id) || other.id == id)&&(identical(other.messId, messId) || other.messId == messId)&&(identical(other.cycleId, cycleId) || other.cycleId == cycleId)&&(identical(other.type, type) || other.type == type)&&(identical(other.fundType, fundType) || other.fundType == fundType)&&(identical(other.status, status) || other.status == status)&&(identical(other.originalAmountPoisha, originalAmountPoisha) || other.originalAmountPoisha == originalAmountPoisha)&&(identical(other.approvedAmountPoisha, approvedAmountPoisha) || other.approvedAmountPoisha == approvedAmountPoisha)&&(identical(other.fundingSource, fundingSource) || other.fundingSource == fundingSource)&&(identical(other.advanceAllocatedPoisha, advanceAllocatedPoisha) || other.advanceAllocatedPoisha == advanceAllocatedPoisha)&&(identical(other.personalCreditPoisha, personalCreditPoisha) || other.personalCreditPoisha == personalCreditPoisha)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.submittedAtUtc, submittedAtUtc) || other.submittedAtUtc == submittedAtUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,messId,cycleId,type,fundType,status,originalAmountPoisha,approvedAmountPoisha,fundingSource,advanceAllocatedPoisha,personalCreditPoisha,reason,submittedAtUtc);
}

@override
String toString() {
    return 'WalletSubmission(id: $id, messId: $messId, cycleId: $cycleId, type: $type, fundType: $fundType, status: $status, originalAmountPoisha: $originalAmountPoisha, approvedAmountPoisha: $approvedAmountPoisha, fundingSource: $fundingSource, advanceAllocatedPoisha: $advanceAllocatedPoisha, personalCreditPoisha: $personalCreditPoisha, reason: $reason, submittedAtUtc: $submittedAtUtc)';
}


}

/// @nodoc
abstract mixin class _$WalletSubmissionCopyWith<$Res> implements $WalletSubmissionCopyWith<$Res> {
  factory _$WalletSubmissionCopyWith(_WalletSubmission value, $Res Function(_WalletSubmission) _then) = __$WalletSubmissionCopyWithImpl;
@override @useResult
$Res call({
 String id, String messId, String cycleId, SubmissionType type, FundType fundType, SubmissionStatus status, int originalAmountPoisha, int? approvedAmountPoisha, FundingSourceType? fundingSource, int advanceAllocatedPoisha, int personalCreditPoisha, String? reason, DateTime? submittedAtUtc
});




}
/// @nodoc
class __$WalletSubmissionCopyWithImpl<$Res>
    implements _$WalletSubmissionCopyWith<$Res> {
  __$WalletSubmissionCopyWithImpl(this._self, this._then);

  final _WalletSubmission _self;
  final $Res Function(_WalletSubmission) _then;

/// Create a copy of WalletSubmission
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? messId = null,Object? cycleId = null,Object? type = null,Object? fundType = null,Object? status = null,Object? originalAmountPoisha = null,Object? approvedAmountPoisha = freezed,Object? fundingSource = freezed,Object? advanceAllocatedPoisha = null,Object? personalCreditPoisha = null,Object? reason = freezed,Object? submittedAtUtc = freezed,}) {
  return _then(_WalletSubmission(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,cycleId: null == cycleId ? _self.cycleId : cycleId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SubmissionType,fundType: null == fundType ? _self.fundType : fundType // ignore: cast_nullable_to_non_nullable
as FundType,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SubmissionStatus,originalAmountPoisha: null == originalAmountPoisha ? _self.originalAmountPoisha : originalAmountPoisha // ignore: cast_nullable_to_non_nullable
as int,approvedAmountPoisha: freezed == approvedAmountPoisha ? _self.approvedAmountPoisha : approvedAmountPoisha // ignore: cast_nullable_to_non_nullable
as int?,fundingSource: freezed == fundingSource ? _self.fundingSource : fundingSource // ignore: cast_nullable_to_non_nullable
as FundingSourceType?,advanceAllocatedPoisha: null == advanceAllocatedPoisha ? _self.advanceAllocatedPoisha : advanceAllocatedPoisha // ignore: cast_nullable_to_non_nullable
as int,personalCreditPoisha: null == personalCreditPoisha ? _self.personalCreditPoisha : personalCreditPoisha // ignore: cast_nullable_to_non_nullable
as int,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,submittedAtUtc: freezed == submittedAtUtc ? _self.submittedAtUtc : submittedAtUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
