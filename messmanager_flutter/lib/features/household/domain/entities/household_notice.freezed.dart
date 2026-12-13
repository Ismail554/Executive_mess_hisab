// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'household_notice.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HouseholdNotice {

 String get id; String get messId; String get title; String get body; int get version; DateTime? get publishedAtUtc;
/// Create a copy of HouseholdNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HouseholdNoticeCopyWith<HouseholdNotice> get copyWith => _$HouseholdNoticeCopyWithImpl<HouseholdNotice>(this as HouseholdNotice, _$identity);

  /// Serializes this HouseholdNotice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HouseholdNotice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HouseholdNotice&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.messId, _this.messId) || other.messId == _this.messId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.publishedAtUtc, _this.publishedAtUtc) || other.publishedAtUtc == _this.publishedAtUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HouseholdNotice;
  return Object.hash(runtimeType,_this.id,_this.messId,_this.title,_this.body,_this.version,_this.publishedAtUtc);
}

@override
String toString() {
  final _this = this as HouseholdNotice;
  return 'HouseholdNotice(id: ${_this.id}, messId: ${_this.messId}, title: ${_this.title}, body: ${_this.body}, version: ${_this.version}, publishedAtUtc: ${_this.publishedAtUtc})';
}


}

/// @nodoc
abstract mixin class $HouseholdNoticeCopyWith<$Res>  {
  factory $HouseholdNoticeCopyWith(HouseholdNotice value, $Res Function(HouseholdNotice) _then) = _$HouseholdNoticeCopyWithImpl;
@useResult
$Res call({
 String id, String messId, String title, String body, int version, DateTime? publishedAtUtc
});




}
/// @nodoc
class _$HouseholdNoticeCopyWithImpl<$Res>
    implements $HouseholdNoticeCopyWith<$Res> {
  _$HouseholdNoticeCopyWithImpl(this._self, this._then);

  final HouseholdNotice _self;
  final $Res Function(HouseholdNotice) _then;

/// Create a copy of HouseholdNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? messId = null,Object? title = null,Object? body = null,Object? version = null,Object? publishedAtUtc = freezed,}) {
  return _then(HouseholdNotice(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,publishedAtUtc: freezed == publishedAtUtc ? _self.publishedAtUtc : publishedAtUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [HouseholdNotice].
extension HouseholdNoticePatterns on HouseholdNotice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HouseholdNotice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HouseholdNotice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HouseholdNotice value)  $default,){
final _that = this;
switch (_that) {
case _HouseholdNotice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HouseholdNotice value)?  $default,){
final _that = this;
switch (_that) {
case _HouseholdNotice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String messId,  String title,  String body,  int version,  DateTime? publishedAtUtc)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HouseholdNotice() when $default != null:
return $default(_that.id,_that.messId,_that.title,_that.body,_that.version,_that.publishedAtUtc);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String messId,  String title,  String body,  int version,  DateTime? publishedAtUtc)  $default,) {final _that = this;
switch (_that) {
case _HouseholdNotice():
return $default(_that.id,_that.messId,_that.title,_that.body,_that.version,_that.publishedAtUtc);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String messId,  String title,  String body,  int version,  DateTime? publishedAtUtc)?  $default,) {final _that = this;
switch (_that) {
case _HouseholdNotice() when $default != null:
return $default(_that.id,_that.messId,_that.title,_that.body,_that.version,_that.publishedAtUtc);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HouseholdNotice implements HouseholdNotice {
  const _HouseholdNotice({required this.id, required this.messId, required this.title, required this.body, this.version = 1, this.publishedAtUtc});
  factory _HouseholdNotice.fromJson(Map<String, dynamic> json) => _$HouseholdNoticeFromJson(json);

@override final  String id;
@override final  String messId;
@override final  String title;
@override final  String body;
@override@JsonKey() final  int version;
@override final  DateTime? publishedAtUtc;

/// Create a copy of HouseholdNotice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HouseholdNoticeCopyWith<_HouseholdNotice> get copyWith => __$HouseholdNoticeCopyWithImpl<_HouseholdNotice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HouseholdNoticeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HouseholdNotice&&(identical(other.id, id) || other.id == id)&&(identical(other.messId, messId) || other.messId == messId)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.version, version) || other.version == version)&&(identical(other.publishedAtUtc, publishedAtUtc) || other.publishedAtUtc == publishedAtUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,messId,title,body,version,publishedAtUtc);
}

@override
String toString() {
    return 'HouseholdNotice(id: $id, messId: $messId, title: $title, body: $body, version: $version, publishedAtUtc: $publishedAtUtc)';
}


}

/// @nodoc
abstract mixin class _$HouseholdNoticeCopyWith<$Res> implements $HouseholdNoticeCopyWith<$Res> {
  factory _$HouseholdNoticeCopyWith(_HouseholdNotice value, $Res Function(_HouseholdNotice) _then) = __$HouseholdNoticeCopyWithImpl;
@override @useResult
$Res call({
 String id, String messId, String title, String body, int version, DateTime? publishedAtUtc
});




}
/// @nodoc
class __$HouseholdNoticeCopyWithImpl<$Res>
    implements _$HouseholdNoticeCopyWith<$Res> {
  __$HouseholdNoticeCopyWithImpl(this._self, this._then);

  final _HouseholdNotice _self;
  final $Res Function(_HouseholdNotice) _then;

/// Create a copy of HouseholdNotice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? messId = null,Object? title = null,Object? body = null,Object? version = null,Object? publishedAtUtc = freezed,}) {
  return _then(_HouseholdNotice(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,publishedAtUtc: freezed == publishedAtUtc ? _self.publishedAtUtc : publishedAtUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
