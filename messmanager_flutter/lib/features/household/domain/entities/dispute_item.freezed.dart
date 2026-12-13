// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dispute_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DisputeItem {

 String get id; String get messId; String get uid; String get subject; String get description; String get status; DateTime? get createdAtUtc;
/// Create a copy of DisputeItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DisputeItemCopyWith<DisputeItem> get copyWith => _$DisputeItemCopyWithImpl<DisputeItem>(this as DisputeItem, _$identity);

  /// Serializes this DisputeItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DisputeItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DisputeItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.messId, _this.messId) || other.messId == _this.messId)&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.subject, _this.subject) || other.subject == _this.subject)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAtUtc, _this.createdAtUtc) || other.createdAtUtc == _this.createdAtUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DisputeItem;
  return Object.hash(runtimeType,_this.id,_this.messId,_this.uid,_this.subject,_this.description,_this.status,_this.createdAtUtc);
}

@override
String toString() {
  final _this = this as DisputeItem;
  return 'DisputeItem(id: ${_this.id}, messId: ${_this.messId}, uid: ${_this.uid}, subject: ${_this.subject}, description: ${_this.description}, status: ${_this.status}, createdAtUtc: ${_this.createdAtUtc})';
}


}

/// @nodoc
abstract mixin class $DisputeItemCopyWith<$Res>  {
  factory $DisputeItemCopyWith(DisputeItem value, $Res Function(DisputeItem) _then) = _$DisputeItemCopyWithImpl;
@useResult
$Res call({
 String id, String messId, String uid, String subject, String description, String status, DateTime? createdAtUtc
});




}
/// @nodoc
class _$DisputeItemCopyWithImpl<$Res>
    implements $DisputeItemCopyWith<$Res> {
  _$DisputeItemCopyWithImpl(this._self, this._then);

  final DisputeItem _self;
  final $Res Function(DisputeItem) _then;

/// Create a copy of DisputeItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? messId = null,Object? uid = null,Object? subject = null,Object? description = null,Object? status = null,Object? createdAtUtc = freezed,}) {
  return _then(DisputeItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,subject: null == subject ? _self.subject : subject // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAtUtc: freezed == createdAtUtc ? _self.createdAtUtc : createdAtUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [DisputeItem].
extension DisputeItemPatterns on DisputeItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DisputeItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DisputeItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DisputeItem value)  $default,){
final _that = this;
switch (_that) {
case _DisputeItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DisputeItem value)?  $default,){
final _that = this;
switch (_that) {
case _DisputeItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String messId,  String uid,  String subject,  String description,  String status,  DateTime? createdAtUtc)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DisputeItem() when $default != null:
return $default(_that.id,_that.messId,_that.uid,_that.subject,_that.description,_that.status,_that.createdAtUtc);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String messId,  String uid,  String subject,  String description,  String status,  DateTime? createdAtUtc)  $default,) {final _that = this;
switch (_that) {
case _DisputeItem():
return $default(_that.id,_that.messId,_that.uid,_that.subject,_that.description,_that.status,_that.createdAtUtc);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String messId,  String uid,  String subject,  String description,  String status,  DateTime? createdAtUtc)?  $default,) {final _that = this;
switch (_that) {
case _DisputeItem() when $default != null:
return $default(_that.id,_that.messId,_that.uid,_that.subject,_that.description,_that.status,_that.createdAtUtc);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DisputeItem implements DisputeItem {
  const _DisputeItem({required this.id, required this.messId, required this.uid, required this.subject, required this.description, this.status = 'open', this.createdAtUtc});
  factory _DisputeItem.fromJson(Map<String, dynamic> json) => _$DisputeItemFromJson(json);

@override final  String id;
@override final  String messId;
@override final  String uid;
@override final  String subject;
@override final  String description;
@override@JsonKey() final  String status;
@override final  DateTime? createdAtUtc;

/// Create a copy of DisputeItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DisputeItemCopyWith<_DisputeItem> get copyWith => __$DisputeItemCopyWithImpl<_DisputeItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DisputeItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DisputeItem&&(identical(other.id, id) || other.id == id)&&(identical(other.messId, messId) || other.messId == messId)&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.subject, subject) || other.subject == subject)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAtUtc, createdAtUtc) || other.createdAtUtc == createdAtUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,messId,uid,subject,description,status,createdAtUtc);
}

@override
String toString() {
    return 'DisputeItem(id: $id, messId: $messId, uid: $uid, subject: $subject, description: $description, status: $status, createdAtUtc: $createdAtUtc)';
}


}

/// @nodoc
abstract mixin class _$DisputeItemCopyWith<$Res> implements $DisputeItemCopyWith<$Res> {
  factory _$DisputeItemCopyWith(_DisputeItem value, $Res Function(_DisputeItem) _then) = __$DisputeItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String messId, String uid, String subject, String description, String status, DateTime? createdAtUtc
});




}
/// @nodoc
class __$DisputeItemCopyWithImpl<$Res>
    implements _$DisputeItemCopyWith<$Res> {
  __$DisputeItemCopyWithImpl(this._self, this._then);

  final _DisputeItem _self;
  final $Res Function(_DisputeItem) _then;

/// Create a copy of DisputeItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? messId = null,Object? uid = null,Object? subject = null,Object? description = null,Object? status = null,Object? createdAtUtc = freezed,}) {
  return _then(_DisputeItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,subject: null == subject ? _self.subject : subject // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAtUtc: freezed == createdAtUtc ? _self.createdAtUtc : createdAtUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
