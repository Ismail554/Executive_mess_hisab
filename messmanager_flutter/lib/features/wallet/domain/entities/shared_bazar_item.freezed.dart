// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shared_bazar_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SharedBazarItem {

 String get id; String get messId; String get summaryTitle; int get approvedTotalPoisha; String get purchaseDateIso; String get buyerDisplayName;
/// Create a copy of SharedBazarItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharedBazarItemCopyWith<SharedBazarItem> get copyWith => _$SharedBazarItemCopyWithImpl<SharedBazarItem>(this as SharedBazarItem, _$identity);

  /// Serializes this SharedBazarItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SharedBazarItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharedBazarItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.messId, _this.messId) || other.messId == _this.messId)&&(identical(other.summaryTitle, _this.summaryTitle) || other.summaryTitle == _this.summaryTitle)&&(identical(other.approvedTotalPoisha, _this.approvedTotalPoisha) || other.approvedTotalPoisha == _this.approvedTotalPoisha)&&(identical(other.purchaseDateIso, _this.purchaseDateIso) || other.purchaseDateIso == _this.purchaseDateIso)&&(identical(other.buyerDisplayName, _this.buyerDisplayName) || other.buyerDisplayName == _this.buyerDisplayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SharedBazarItem;
  return Object.hash(runtimeType,_this.id,_this.messId,_this.summaryTitle,_this.approvedTotalPoisha,_this.purchaseDateIso,_this.buyerDisplayName);
}

@override
String toString() {
  final _this = this as SharedBazarItem;
  return 'SharedBazarItem(id: ${_this.id}, messId: ${_this.messId}, summaryTitle: ${_this.summaryTitle}, approvedTotalPoisha: ${_this.approvedTotalPoisha}, purchaseDateIso: ${_this.purchaseDateIso}, buyerDisplayName: ${_this.buyerDisplayName})';
}


}

/// @nodoc
abstract mixin class $SharedBazarItemCopyWith<$Res>  {
  factory $SharedBazarItemCopyWith(SharedBazarItem value, $Res Function(SharedBazarItem) _then) = _$SharedBazarItemCopyWithImpl;
@useResult
$Res call({
 String id, String messId, String summaryTitle, int approvedTotalPoisha, String purchaseDateIso, String buyerDisplayName
});




}
/// @nodoc
class _$SharedBazarItemCopyWithImpl<$Res>
    implements $SharedBazarItemCopyWith<$Res> {
  _$SharedBazarItemCopyWithImpl(this._self, this._then);

  final SharedBazarItem _self;
  final $Res Function(SharedBazarItem) _then;

/// Create a copy of SharedBazarItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? messId = null,Object? summaryTitle = null,Object? approvedTotalPoisha = null,Object? purchaseDateIso = null,Object? buyerDisplayName = null,}) {
  return _then(SharedBazarItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,summaryTitle: null == summaryTitle ? _self.summaryTitle : summaryTitle // ignore: cast_nullable_to_non_nullable
as String,approvedTotalPoisha: null == approvedTotalPoisha ? _self.approvedTotalPoisha : approvedTotalPoisha // ignore: cast_nullable_to_non_nullable
as int,purchaseDateIso: null == purchaseDateIso ? _self.purchaseDateIso : purchaseDateIso // ignore: cast_nullable_to_non_nullable
as String,buyerDisplayName: null == buyerDisplayName ? _self.buyerDisplayName : buyerDisplayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SharedBazarItem].
extension SharedBazarItemPatterns on SharedBazarItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SharedBazarItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SharedBazarItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SharedBazarItem value)  $default,){
final _that = this;
switch (_that) {
case _SharedBazarItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SharedBazarItem value)?  $default,){
final _that = this;
switch (_that) {
case _SharedBazarItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String messId,  String summaryTitle,  int approvedTotalPoisha,  String purchaseDateIso,  String buyerDisplayName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SharedBazarItem() when $default != null:
return $default(_that.id,_that.messId,_that.summaryTitle,_that.approvedTotalPoisha,_that.purchaseDateIso,_that.buyerDisplayName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String messId,  String summaryTitle,  int approvedTotalPoisha,  String purchaseDateIso,  String buyerDisplayName)  $default,) {final _that = this;
switch (_that) {
case _SharedBazarItem():
return $default(_that.id,_that.messId,_that.summaryTitle,_that.approvedTotalPoisha,_that.purchaseDateIso,_that.buyerDisplayName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String messId,  String summaryTitle,  int approvedTotalPoisha,  String purchaseDateIso,  String buyerDisplayName)?  $default,) {final _that = this;
switch (_that) {
case _SharedBazarItem() when $default != null:
return $default(_that.id,_that.messId,_that.summaryTitle,_that.approvedTotalPoisha,_that.purchaseDateIso,_that.buyerDisplayName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SharedBazarItem extends SharedBazarItem {
  const _SharedBazarItem({required this.id, required this.messId, required this.summaryTitle, required this.approvedTotalPoisha, required this.purchaseDateIso, this.buyerDisplayName = ''}): super._();
  factory _SharedBazarItem.fromJson(Map<String, dynamic> json) => _$SharedBazarItemFromJson(json);

@override final  String id;
@override final  String messId;
@override final  String summaryTitle;
@override final  int approvedTotalPoisha;
@override final  String purchaseDateIso;
@override@JsonKey() final  String buyerDisplayName;

/// Create a copy of SharedBazarItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SharedBazarItemCopyWith<_SharedBazarItem> get copyWith => __$SharedBazarItemCopyWithImpl<_SharedBazarItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SharedBazarItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SharedBazarItem&&(identical(other.id, id) || other.id == id)&&(identical(other.messId, messId) || other.messId == messId)&&(identical(other.summaryTitle, summaryTitle) || other.summaryTitle == summaryTitle)&&(identical(other.approvedTotalPoisha, approvedTotalPoisha) || other.approvedTotalPoisha == approvedTotalPoisha)&&(identical(other.purchaseDateIso, purchaseDateIso) || other.purchaseDateIso == purchaseDateIso)&&(identical(other.buyerDisplayName, buyerDisplayName) || other.buyerDisplayName == buyerDisplayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,messId,summaryTitle,approvedTotalPoisha,purchaseDateIso,buyerDisplayName);
}

@override
String toString() {
    return 'SharedBazarItem(id: $id, messId: $messId, summaryTitle: $summaryTitle, approvedTotalPoisha: $approvedTotalPoisha, purchaseDateIso: $purchaseDateIso, buyerDisplayName: $buyerDisplayName)';
}


}

/// @nodoc
abstract mixin class _$SharedBazarItemCopyWith<$Res> implements $SharedBazarItemCopyWith<$Res> {
  factory _$SharedBazarItemCopyWith(_SharedBazarItem value, $Res Function(_SharedBazarItem) _then) = __$SharedBazarItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String messId, String summaryTitle, int approvedTotalPoisha, String purchaseDateIso, String buyerDisplayName
});




}
/// @nodoc
class __$SharedBazarItemCopyWithImpl<$Res>
    implements _$SharedBazarItemCopyWith<$Res> {
  __$SharedBazarItemCopyWithImpl(this._self, this._then);

  final _SharedBazarItem _self;
  final $Res Function(_SharedBazarItem) _then;

/// Create a copy of SharedBazarItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? messId = null,Object? summaryTitle = null,Object? approvedTotalPoisha = null,Object? purchaseDateIso = null,Object? buyerDisplayName = null,}) {
  return _then(_SharedBazarItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,messId: null == messId ? _self.messId : messId // ignore: cast_nullable_to_non_nullable
as String,summaryTitle: null == summaryTitle ? _self.summaryTitle : summaryTitle // ignore: cast_nullable_to_non_nullable
as String,approvedTotalPoisha: null == approvedTotalPoisha ? _self.approvedTotalPoisha : approvedTotalPoisha // ignore: cast_nullable_to_non_nullable
as int,purchaseDateIso: null == purchaseDateIso ? _self.purchaseDateIso : purchaseDateIso // ignore: cast_nullable_to_non_nullable
as String,buyerDisplayName: null == buyerDisplayName ? _self.buyerDisplayName : buyerDisplayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
