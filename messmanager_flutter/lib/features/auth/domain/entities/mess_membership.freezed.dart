// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mess_membership.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MessMembership {

 String get uid; String get messId; String get displayName; String get email; String get phone; String get memberCode; int get securityDepositPoisha; int get defaultSeatRentPoisha; int get foodMinimumPoisha; int get mealAdvancePoisha; String get exitStatus; bool get isActive; bool get isResident; bool get isMealEligible; bool get isBillEligible; bool get isManager; bool get isTreasurer; bool get isAuditor; bool get isCookView;
/// Create a copy of MessMembership
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MessMembershipCopyWith<MessMembership> get copyWith => _$MessMembershipCopyWithImpl<MessMembership>(this as MessMembership, _$identity);

  /// Serializes this MessMembership to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MessMembership;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MessMembership&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.messId, _this.messId) || other.messId == _this.messId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.memberCode, _this.memberCode) || other.memberCode == _this.memberCode)&&(identical(other.securityDepositPoisha, _this.securityDepositPoisha) || other.securityDepositPoisha == _this.securityDepositPoisha)&&(identical(other.defaultSeatRentPoisha, _this.defaultSeatRentPoisha) || other.defaultSeatRentPoisha == _this.defaultSeatRentPoisha)&&(identical(other.foodMinimumPoisha, _this.foodMinimumPoisha) || other.foodMinimumPoisha == _this.foodMinimumPoisha)&&(identical(other.mealAdvancePoisha, _this.mealAdvancePoisha) || other.mealAdvancePoisha == _this.mealAdvancePoisha)&&(identical(other.exitStatus, _this.exitStatus) || other.exitStatus == _this.exitStatus)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.isResident, _this.isResident) || other.isResident == _this.isResident)&&(identical(other.isMealEligible, _this.isMealEligible) || other.isMealEligible == _this.isMealEligible)&&(identical(other.isBillEligible, _this.isBillEligible) || other.isBillEligible == _this.isBillEligible)&&(identical(other.isManager, _this.isManager) || other.isManager == _this.isManager)&&(identical(other.isTreasurer, _this.isTreasurer) || other.isTreasurer == _this.isTreasurer)&&(identical(other.isAuditor, _this.isAuditor) || other.isAuditor == _this.isAuditor)&&(identical(other.isCookView, _this.isCookView) || other.isCookView == _this.isCookView));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MessMembership;
  return Object.hashAll([runtimeType,_this.uid,_this.messId,_this.displayName,_this.email,_this.phone,_this.memberCode,_this.securityDepositPoisha,_this.defaultSeatRentPoisha,_this.foodMinimumPoisha,_this.mealAdvancePoisha,_this.exitStatus,_this.isActive,_this.isResident,_this.isMealEligible,_this.isBillEligible,_this.isManager,_this.isTreasurer,_this.isAuditor,_this.isCookView]);
}

@override
String toString() {
  final _this = this as MessMembership;
  return 'MessMembership(uid: ${_this.uid}, messId: ${_this.messId}, displayName: ${_this.displayName}, email: ${_this.email}, phone: ${_this.phone}, memberCode: ${_this.memberCode}, securityDepositPoisha: ${_this.securityDepositPoisha}, defaultSeatRentPoisha: ${_this.defaultSeatRentPoisha}, foodMinimumPoisha: ${_this.foodMinimumPoisha}, mealAdvancePoisha: ${_this.mealAdvancePoisha}, exitStatus: ${_this.exitStatus}, isActive: ${_this.isActive}, isResident: ${_this.isResident}, isMealEligible: ${_this.isMealEligible}, isBillEligible: ${_this.isBillEligible}, isManager: ${_this.isManager}, isTreasurer: ${_this.isTreasurer}, isAuditor: ${_this.isAuditor}, isCookView: ${_this.isCookView})';
}


}

/// @nodoc
abstract mixin class $MessMembershipCopyWith<$Res>  {
  factory $MessMembershipCopyWith(MessMembership value, $Res Function(MessMembership) _then) = _$MessMembershipCopyWithImpl;
@useResult
$Res call({
 String uid, String messId, String displayName, String email, String phone, String memberCode, int securityDepositPoisha, int defaultSeatRentPoisha, int foodMinimumPoisha, int mealAdvancePoisha, String exitStatus, bool isActive, bool isResident, bool isMealEligible, bool isBillEligible, bool isManager, bool isTreasurer, bool isAuditor, bool isCookView
});




}
/// @nodoc
class _$MessMembershipCopyWithImpl<$Res>
    implements $MessMembershipCopyWith<$Res> {
  _$MessMembershipCopyWithImpl(this._self, this._then);

  final MessMembership _self;
  final $Res Function(MessMembership) _then;

/// Create a copy of MessMembership
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? messId = null,Object? displayName = null,Object? email = null,Object? phone = null,Object? memberCode = null,Object? securityDepositPoisha = null,Object? defaultSeatRentPoisha = null,Object? foodMinimumPoisha = null,Object? mealAdvancePoisha = null,Object? exitStatus = null,Object? isActive = null,Object? isResident = null,Object? isMealEligible = null,Object? isBillEligible = null,Object? isManager = null,Object? isTreasurer = null,Object? isAuditor = null,Object? isCookView = null,}) {
  return _then(MessMembership(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,memberCode: null == memberCode ? _self.memberCode : memberCode // ignore: cast_nullable_to_non_nullable
as String,securityDepositPoisha: null == securityDepositPoisha ? _self.securityDepositPoisha : securityDepositPoisha // ignore: cast_nullable_to_non_nullable
as int,defaultSeatRentPoisha: null == defaultSeatRentPoisha ? _self.defaultSeatRentPoisha : defaultSeatRentPoisha // ignore: cast_nullable_to_non_nullable
as int,foodMinimumPoisha: null == foodMinimumPoisha ? _self.foodMinimumPoisha : foodMinimumPoisha // ignore: cast_nullable_to_non_nullable
as int,mealAdvancePoisha: null == mealAdvancePoisha ? _self.mealAdvancePoisha : mealAdvancePoisha // ignore: cast_nullable_to_non_nullable
as int,exitStatus: null == exitStatus ? _self.exitStatus : exitStatus // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isResident: null == isResident ? _self.isResident : isResident // ignore: cast_nullable_to_non_nullable
as bool,isMealEligible: null == isMealEligible ? _self.isMealEligible : isMealEligible // ignore: cast_nullable_to_non_nullable
as bool,isBillEligible: null == isBillEligible ? _self.isBillEligible : isBillEligible // ignore: cast_nullable_to_non_nullable
as bool,isManager: null == isManager ? _self.isManager : isManager // ignore: cast_nullable_to_non_nullable
as bool,isTreasurer: null == isTreasurer ? _self.isTreasurer : isTreasurer // ignore: cast_nullable_to_non_nullable
as bool,isAuditor: null == isAuditor ? _self.isAuditor : isAuditor // ignore: cast_nullable_to_non_nullable
as bool,isCookView: null == isCookView ? _self.isCookView : isCookView // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MessMembership].
extension MessMembershipPatterns on MessMembership {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MessMembership value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MessMembership() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MessMembership value)  $default,){
final _that = this;
switch (_that) {
case _MessMembership():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MessMembership value)?  $default,){
final _that = this;
switch (_that) {
case _MessMembership() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String messId,  String displayName,  String email,  String phone,  String memberCode,  int securityDepositPoisha,  int defaultSeatRentPoisha,  int foodMinimumPoisha,  int mealAdvancePoisha,  String exitStatus,  bool isActive,  bool isResident,  bool isMealEligible,  bool isBillEligible,  bool isManager,  bool isTreasurer,  bool isAuditor,  bool isCookView)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MessMembership() when $default != null:
return $default(_that.uid,_that.messId,_that.displayName,_that.email,_that.phone,_that.memberCode,_that.securityDepositPoisha,_that.defaultSeatRentPoisha,_that.foodMinimumPoisha,_that.mealAdvancePoisha,_that.exitStatus,_that.isActive,_that.isResident,_that.isMealEligible,_that.isBillEligible,_that.isManager,_that.isTreasurer,_that.isAuditor,_that.isCookView);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String messId,  String displayName,  String email,  String phone,  String memberCode,  int securityDepositPoisha,  int defaultSeatRentPoisha,  int foodMinimumPoisha,  int mealAdvancePoisha,  String exitStatus,  bool isActive,  bool isResident,  bool isMealEligible,  bool isBillEligible,  bool isManager,  bool isTreasurer,  bool isAuditor,  bool isCookView)  $default,) {final _that = this;
switch (_that) {
case _MessMembership():
return $default(_that.uid,_that.messId,_that.displayName,_that.email,_that.phone,_that.memberCode,_that.securityDepositPoisha,_that.defaultSeatRentPoisha,_that.foodMinimumPoisha,_that.mealAdvancePoisha,_that.exitStatus,_that.isActive,_that.isResident,_that.isMealEligible,_that.isBillEligible,_that.isManager,_that.isTreasurer,_that.isAuditor,_that.isCookView);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String messId,  String displayName,  String email,  String phone,  String memberCode,  int securityDepositPoisha,  int defaultSeatRentPoisha,  int foodMinimumPoisha,  int mealAdvancePoisha,  String exitStatus,  bool isActive,  bool isResident,  bool isMealEligible,  bool isBillEligible,  bool isManager,  bool isTreasurer,  bool isAuditor,  bool isCookView)?  $default,) {final _that = this;
switch (_that) {
case _MessMembership() when $default != null:
return $default(_that.uid,_that.messId,_that.displayName,_that.email,_that.phone,_that.memberCode,_that.securityDepositPoisha,_that.defaultSeatRentPoisha,_that.foodMinimumPoisha,_that.mealAdvancePoisha,_that.exitStatus,_that.isActive,_that.isResident,_that.isMealEligible,_that.isBillEligible,_that.isManager,_that.isTreasurer,_that.isAuditor,_that.isCookView);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MessMembership extends MessMembership {
  const _MessMembership({required this.uid, required this.messId, required this.displayName, this.email = '', this.phone = '', this.memberCode = '', this.securityDepositPoisha = 0, this.defaultSeatRentPoisha = 0, this.foodMinimumPoisha = 0, this.mealAdvancePoisha = 0, this.exitStatus = 'active', this.isActive = true, this.isResident = true, this.isMealEligible = true, this.isBillEligible = true, this.isManager = false, this.isTreasurer = false, this.isAuditor = false, this.isCookView = false}): super._();
  factory _MessMembership.fromJson(Map<String, dynamic> json) => _$MessMembershipFromJson(json);

@override final  String uid;
@override final  String messId;
@override final  String displayName;
@override@JsonKey() final  String email;
@override@JsonKey() final  String phone;
@override@JsonKey() final  String memberCode;
@override@JsonKey() final  int securityDepositPoisha;
@override@JsonKey() final  int defaultSeatRentPoisha;
@override@JsonKey() final  int foodMinimumPoisha;
@override@JsonKey() final  int mealAdvancePoisha;
@override@JsonKey() final  String exitStatus;
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  bool isResident;
@override@JsonKey() final  bool isMealEligible;
@override@JsonKey() final  bool isBillEligible;
@override@JsonKey() final  bool isManager;
@override@JsonKey() final  bool isTreasurer;
@override@JsonKey() final  bool isAuditor;
@override@JsonKey() final  bool isCookView;

/// Create a copy of MessMembership
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MessMembershipCopyWith<_MessMembership> get copyWith => __$MessMembershipCopyWithImpl<_MessMembership>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MessMembershipToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MessMembership&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.messId, messId) || other.messId == messId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.memberCode, memberCode) || other.memberCode == memberCode)&&(identical(other.securityDepositPoisha, securityDepositPoisha) || other.securityDepositPoisha == securityDepositPoisha)&&(identical(other.defaultSeatRentPoisha, defaultSeatRentPoisha) || other.defaultSeatRentPoisha == defaultSeatRentPoisha)&&(identical(other.foodMinimumPoisha, foodMinimumPoisha) || other.foodMinimumPoisha == foodMinimumPoisha)&&(identical(other.mealAdvancePoisha, mealAdvancePoisha) || other.mealAdvancePoisha == mealAdvancePoisha)&&(identical(other.exitStatus, exitStatus) || other.exitStatus == exitStatus)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.isResident, isResident) || other.isResident == isResident)&&(identical(other.isMealEligible, isMealEligible) || other.isMealEligible == isMealEligible)&&(identical(other.isBillEligible, isBillEligible) || other.isBillEligible == isBillEligible)&&(identical(other.isManager, isManager) || other.isManager == isManager)&&(identical(other.isTreasurer, isTreasurer) || other.isTreasurer == isTreasurer)&&(identical(other.isAuditor, isAuditor) || other.isAuditor == isAuditor)&&(identical(other.isCookView, isCookView) || other.isCookView == isCookView));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,uid,messId,displayName,email,phone,memberCode,securityDepositPoisha,defaultSeatRentPoisha,foodMinimumPoisha,mealAdvancePoisha,exitStatus,isActive,isResident,isMealEligible,isBillEligible,isManager,isTreasurer,isAuditor,isCookView]);
}

@override
String toString() {
    return 'MessMembership(uid: $uid, messId: $messId, displayName: $displayName, email: $email, phone: $phone, memberCode: $memberCode, securityDepositPoisha: $securityDepositPoisha, defaultSeatRentPoisha: $defaultSeatRentPoisha, foodMinimumPoisha: $foodMinimumPoisha, mealAdvancePoisha: $mealAdvancePoisha, exitStatus: $exitStatus, isActive: $isActive, isResident: $isResident, isMealEligible: $isMealEligible, isBillEligible: $isBillEligible, isManager: $isManager, isTreasurer: $isTreasurer, isAuditor: $isAuditor, isCookView: $isCookView)';
}


}

/// @nodoc
abstract mixin class _$MessMembershipCopyWith<$Res> implements $MessMembershipCopyWith<$Res> {
  factory _$MessMembershipCopyWith(_MessMembership value, $Res Function(_MessMembership) _then) = __$MessMembershipCopyWithImpl;
@override @useResult
$Res call({
 String uid, String messId, String displayName, String email, String phone, String memberCode, int securityDepositPoisha, int defaultSeatRentPoisha, int foodMinimumPoisha, int mealAdvancePoisha, String exitStatus, bool isActive, bool isResident, bool isMealEligible, bool isBillEligible, bool isManager, bool isTreasurer, bool isAuditor, bool isCookView
});




}
/// @nodoc
class __$MessMembershipCopyWithImpl<$Res>
    implements _$MessMembershipCopyWith<$Res> {
  __$MessMembershipCopyWithImpl(this._self, this._then);

  final _MessMembership _self;
  final $Res Function(_MessMembership) _then;

/// Create a copy of MessMembership
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? messId = null,Object? displayName = null,Object? email = null,Object? phone = null,Object? memberCode = null,Object? securityDepositPoisha = null,Object? defaultSeatRentPoisha = null,Object? foodMinimumPoisha = null,Object? mealAdvancePoisha = null,Object? exitStatus = null,Object? isActive = null,Object? isResident = null,Object? isMealEligible = null,Object? isBillEligible = null,Object? isManager = null,Object? isTreasurer = null,Object? isAuditor = null,Object? isCookView = null,}) {
  return _then(_MessMembership(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,memberCode: null == memberCode ? _self.memberCode : memberCode // ignore: cast_nullable_to_non_nullable
as String,securityDepositPoisha: null == securityDepositPoisha ? _self.securityDepositPoisha : securityDepositPoisha // ignore: cast_nullable_to_non_nullable
as int,defaultSeatRentPoisha: null == defaultSeatRentPoisha ? _self.defaultSeatRentPoisha : defaultSeatRentPoisha // ignore: cast_nullable_to_non_nullable
as int,foodMinimumPoisha: null == foodMinimumPoisha ? _self.foodMinimumPoisha : foodMinimumPoisha // ignore: cast_nullable_to_non_nullable
as int,mealAdvancePoisha: null == mealAdvancePoisha ? _self.mealAdvancePoisha : mealAdvancePoisha // ignore: cast_nullable_to_non_nullable
as int,exitStatus: null == exitStatus ? _self.exitStatus : exitStatus // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isResident: null == isResident ? _self.isResident : isResident // ignore: cast_nullable_to_non_nullable
as bool,isMealEligible: null == isMealEligible ? _self.isMealEligible : isMealEligible // ignore: cast_nullable_to_non_nullable
as bool,isBillEligible: null == isBillEligible ? _self.isBillEligible : isBillEligible // ignore: cast_nullable_to_non_nullable
as bool,isManager: null == isManager ? _self.isManager : isManager // ignore: cast_nullable_to_non_nullable
as bool,isTreasurer: null == isTreasurer ? _self.isTreasurer : isTreasurer // ignore: cast_nullable_to_non_nullable
as bool,isAuditor: null == isAuditor ? _self.isAuditor : isAuditor // ignore: cast_nullable_to_non_nullable
as bool,isCookView: null == isCookView ? _self.isCookView : isCookView // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
