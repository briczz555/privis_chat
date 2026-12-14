// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audit_log_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuditLogDto {

 String get id; String get action; String get targetType; String get targetId; Map<String, dynamic> get meta; DateTime get createdAt; String? get actorName; String? get actorEmail;
/// Create a copy of AuditLogDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditLogDtoCopyWith<AuditLogDto> get copyWith => _$AuditLogDtoCopyWithImpl<AuditLogDto>(this as AuditLogDto, _$identity);

  /// Serializes this AuditLogDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuditLogDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditLogDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.targetType, _this.targetType) || other.targetType == _this.targetType)&&(identical(other.targetId, _this.targetId) || other.targetId == _this.targetId)&&const DeepCollectionEquality().equals(other.meta, _this.meta)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.actorName, _this.actorName) || other.actorName == _this.actorName)&&(identical(other.actorEmail, _this.actorEmail) || other.actorEmail == _this.actorEmail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuditLogDto;
  return Object.hash(runtimeType,_this.id,_this.action,_this.targetType,_this.targetId,const DeepCollectionEquality().hash(_this.meta),_this.createdAt,_this.actorName,_this.actorEmail);
}

@override
String toString() {
  final _this = this as AuditLogDto;
  return 'AuditLogDto(id: ${_this.id}, action: ${_this.action}, targetType: ${_this.targetType}, targetId: ${_this.targetId}, meta: ${_this.meta}, createdAt: ${_this.createdAt}, actorName: ${_this.actorName}, actorEmail: ${_this.actorEmail})';
}


}

/// @nodoc
abstract mixin class $AuditLogDtoCopyWith<$Res>  {
  factory $AuditLogDtoCopyWith(AuditLogDto value, $Res Function(AuditLogDto) _then) = _$AuditLogDtoCopyWithImpl;
@useResult
$Res call({
 String id, String action, String targetType, String targetId, Map<String, dynamic> meta, DateTime createdAt, String? actorName, String? actorEmail
});




}
/// @nodoc
class _$AuditLogDtoCopyWithImpl<$Res>
    implements $AuditLogDtoCopyWith<$Res> {
  _$AuditLogDtoCopyWithImpl(this._self, this._then);

  final AuditLogDto _self;
  final $Res Function(AuditLogDto) _then;

/// Create a copy of AuditLogDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? action = null,Object? targetType = null,Object? targetId = null,Object? meta = null,Object? createdAt = null,Object? actorName = freezed,Object? actorEmail = freezed,}) {
  return _then(AuditLogDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,actorName: freezed == actorName ? _self.actorName : actorName // ignore: cast_nullable_to_non_nullable
as String?,actorEmail: freezed == actorEmail ? _self.actorEmail : actorEmail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AuditLogDto].
extension AuditLogDtoPatterns on AuditLogDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuditLogDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuditLogDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuditLogDto value)  $default,){
final _that = this;
switch (_that) {
case _AuditLogDto():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuditLogDto value)?  $default,){
final _that = this;
switch (_that) {
case _AuditLogDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String action,  String targetType,  String targetId,  Map<String, dynamic> meta,  DateTime createdAt,  String? actorName,  String? actorEmail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditLogDto() when $default != null:
return $default(_that.id,_that.action,_that.targetType,_that.targetId,_that.meta,_that.createdAt,_that.actorName,_that.actorEmail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String action,  String targetType,  String targetId,  Map<String, dynamic> meta,  DateTime createdAt,  String? actorName,  String? actorEmail)  $default,) {final _that = this;
switch (_that) {
case _AuditLogDto():
return $default(_that.id,_that.action,_that.targetType,_that.targetId,_that.meta,_that.createdAt,_that.actorName,_that.actorEmail);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String action,  String targetType,  String targetId,  Map<String, dynamic> meta,  DateTime createdAt,  String? actorName,  String? actorEmail)?  $default,) {final _that = this;
switch (_that) {
case _AuditLogDto() when $default != null:
return $default(_that.id,_that.action,_that.targetType,_that.targetId,_that.meta,_that.createdAt,_that.actorName,_that.actorEmail);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuditLogDto implements AuditLogDto {
  const _AuditLogDto({required this.id, required this.action, required this.targetType, required this.targetId, required  Map<String, dynamic> meta, required this.createdAt, this.actorName, this.actorEmail}): _meta = meta;
  factory _AuditLogDto.fromJson(Map<String, dynamic> json) => _$AuditLogDtoFromJson(json);

@override final  String id;
@override final  String action;
@override final  String targetType;
@override final  String targetId;
 final  Map<String, dynamic> _meta;
@override Map<String, dynamic> get meta {
  if (_meta is EqualUnmodifiableMapView) return _meta;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_meta);
}

@override final  DateTime createdAt;
@override final  String? actorName;
@override final  String? actorEmail;

/// Create a copy of AuditLogDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuditLogDtoCopyWith<_AuditLogDto> get copyWith => __$AuditLogDtoCopyWithImpl<_AuditLogDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuditLogDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditLogDto&&(identical(other.id, id) || other.id == id)&&(identical(other.action, action) || other.action == action)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&const DeepCollectionEquality().equals(other.meta, _meta)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.actorName, actorName) || other.actorName == actorName)&&(identical(other.actorEmail, actorEmail) || other.actorEmail == actorEmail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,action,targetType,targetId,const DeepCollectionEquality().hash(_meta),createdAt,actorName,actorEmail);
}

@override
String toString() {
    return 'AuditLogDto(id: $id, action: $action, targetType: $targetType, targetId: $targetId, meta: $meta, createdAt: $createdAt, actorName: $actorName, actorEmail: $actorEmail)';
}


}

/// @nodoc
abstract mixin class _$AuditLogDtoCopyWith<$Res> implements $AuditLogDtoCopyWith<$Res> {
  factory _$AuditLogDtoCopyWith(_AuditLogDto value, $Res Function(_AuditLogDto) _then) = __$AuditLogDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String action, String targetType, String targetId, Map<String, dynamic> meta, DateTime createdAt, String? actorName, String? actorEmail
});




}
/// @nodoc
class __$AuditLogDtoCopyWithImpl<$Res>
    implements _$AuditLogDtoCopyWith<$Res> {
  __$AuditLogDtoCopyWithImpl(this._self, this._then);

  final _AuditLogDto _self;
  final $Res Function(_AuditLogDto) _then;

/// Create a copy of AuditLogDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? action = null,Object? targetType = null,Object? targetId = null,Object? meta = null,Object? createdAt = null,Object? actorName = freezed,Object? actorEmail = freezed,}) {
  return _then(_AuditLogDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,meta: null == meta ? _self._meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,actorName: freezed == actorName ? _self.actorName : actorName // ignore: cast_nullable_to_non_nullable
as String?,actorEmail: freezed == actorEmail ? _self.actorEmail : actorEmail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
