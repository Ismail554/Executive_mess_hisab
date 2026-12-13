// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'duty_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DutyItem {

 String get id; String get messId; String get title; String get assigneeName; String get scheduleLabel;
/// Create a copy of DutyItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DutyItemCopyWith<DutyItem> get copyWith => _$DutyItemCopyWithImpl<DutyItem>(this as DutyItem, _$identity);

  /// Serializes this DutyItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DutyItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DutyItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.messId, _this.messId) || other.messId == _this.messId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.assigneeName, _this.assigneeName) || other.assigneeName == _this.assigneeName)&&(identical(other.scheduleLabel, _this.scheduleLabel) || other.scheduleLabel == _this.scheduleLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DutyItem;
  return Object.hash(runtimeType,_this.id,_this.messId,_this.title,_this.assigneeName,_this.scheduleLabel);
}

@override
String toString() {
  final _this = this as DutyItem;
  return 'DutyItem(id: ${_this.id}, messId: ${_this.messId}, title: ${_this.title}, assigneeName: ${_this.assigneeName}, scheduleLabel: ${_this.scheduleLabel})';
}


}

/// @nodoc
abstract mixin class $DutyItemCopyWith<$Res>  {
  factory $DutyItemCopyWith(DutyItem value, $Res Function(DutyItem) _then) = _$DutyItemCopyWithImpl;
@useResult
$Res call({
 String id, String messId, String title, String assigneeName, String scheduleLabel
});




}
/// @nodoc
class _$DutyItemCopyWithImpl<$Res>
    implements $DutyItemCopyWith<$Res> {
  _$DutyItemCopyWithImpl(this._self, this._then);

  final DutyItem _self;
  final $Res Function(DutyItem) _then;

/// Create a copy of DutyItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? messId = null,Object? title = null,Object? assigneeName = null,Object? scheduleLabel = null,}) {
  return _then(DutyItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,assigneeName: null == assigneeName ? _self.assigneeName : assigneeName // ignore: cast_nullable_to_non_nullable
as String,scheduleLabel: null == scheduleLabel ? _self.scheduleLabel : scheduleLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DutyItem].
extension DutyItemPatterns on DutyItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DutyItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DutyItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DutyItem value)  $default,){
final _that = this;
switch (_that) {
case _DutyItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DutyItem value)?  $default,){
final _that = this;
switch (_that) {
case _DutyItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String messId,  String title,  String assigneeName,  String scheduleLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DutyItem() when $default != null:
return $default(_that.id,_that.messId,_that.title,_that.assigneeName,_that.scheduleLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String messId,  String title,  String assigneeName,  String scheduleLabel)  $default,) {final _that = this;
switch (_that) {
case _DutyItem():
return $default(_that.id,_that.messId,_that.title,_that.assigneeName,_that.scheduleLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String messId,  String title,  String assigneeName,  String scheduleLabel)?  $default,) {final _that = this;
switch (_that) {
case _DutyItem() when $default != null:
return $default(_that.id,_that.messId,_that.title,_that.assigneeName,_that.scheduleLabel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DutyItem implements DutyItem {
  const _DutyItem({required this.id, required this.messId, required this.title, required this.assigneeName, this.scheduleLabel = ''});
  factory _DutyItem.fromJson(Map<String, dynamic> json) => _$DutyItemFromJson(json);

@override final  String id;
@override final  String messId;
@override final  String title;
@override final  String assigneeName;
@override@JsonKey() final  String scheduleLabel;

/// Create a copy of DutyItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DutyItemCopyWith<_DutyItem> get copyWith => __$DutyItemCopyWithImpl<_DutyItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DutyItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DutyItem&&(identical(other.id, id) || other.id == id)&&(identical(other.messId, messId) || other.messId == messId)&&(identical(other.title, title) || other.title == title)&&(identical(other.assigneeName, assigneeName) || other.assigneeName == assigneeName)&&(identical(other.scheduleLabel, scheduleLabel) || other.scheduleLabel == scheduleLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,messId,title,assigneeName,scheduleLabel);
}

@override
String toString() {
    return 'DutyItem(id: $id, messId: $messId, title: $title, assigneeName: $assigneeName, scheduleLabel: $scheduleLabel)';
}


}

/// @nodoc
abstract mixin class _$DutyItemCopyWith<$Res> implements $DutyItemCopyWith<$Res> {
  factory _$DutyItemCopyWith(_DutyItem value, $Res Function(_DutyItem) _then) = __$DutyItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String messId, String title, String assigneeName, String scheduleLabel
});




}
/// @nodoc
class __$DutyItemCopyWithImpl<$Res>
    implements _$DutyItemCopyWith<$Res> {
  __$DutyItemCopyWithImpl(this._self, this._then);

  final _DutyItem _self;
  final $Res Function(_DutyItem) _then;

/// Create a copy of DutyItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? messId = null,Object? title = null,Object? assigneeName = null,Object? scheduleLabel = null,}) {
  return _then(_DutyItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,assigneeName: null == assigneeName ? _self.assigneeName : assigneeName // ignore: cast_nullable_to_non_nullable
as String,scheduleLabel: null == scheduleLabel ? _self.scheduleLabel : scheduleLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
