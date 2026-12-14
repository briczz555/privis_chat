// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_version_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AgentVersionDto {

 String get id; String get note; int get soulLength; int get memoryLength; DateTime get createdAt;
/// Create a copy of AgentVersionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentVersionDtoCopyWith<AgentVersionDto> get copyWith => _$AgentVersionDtoCopyWithImpl<AgentVersionDto>(this as AgentVersionDto, _$identity);

  /// Serializes this AgentVersionDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AgentVersionDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentVersionDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.soulLength, _this.soulLength) || other.soulLength == _this.soulLength)&&(identical(other.memoryLength, _this.memoryLength) || other.memoryLength == _this.memoryLength)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AgentVersionDto;
  return Object.hash(runtimeType,_this.id,_this.note,_this.soulLength,_this.memoryLength,_this.createdAt);
}

@override
String toString() {
  final _this = this as AgentVersionDto;
  return 'AgentVersionDto(id: ${_this.id}, note: ${_this.note}, soulLength: ${_this.soulLength}, memoryLength: ${_this.memoryLength}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $AgentVersionDtoCopyWith<$Res>  {
  factory $AgentVersionDtoCopyWith(AgentVersionDto value, $Res Function(AgentVersionDto) _then) = _$AgentVersionDtoCopyWithImpl;
@useResult
$Res call({
 String id, String note, int soulLength, int memoryLength, DateTime createdAt
});




}
/// @nodoc
class _$AgentVersionDtoCopyWithImpl<$Res>
    implements $AgentVersionDtoCopyWith<$Res> {
  _$AgentVersionDtoCopyWithImpl(this._self, this._then);

  final AgentVersionDto _self;
  final $Res Function(AgentVersionDto) _then;

/// Create a copy of AgentVersionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? note = null,Object? soulLength = null,Object? memoryLength = null,Object? createdAt = null,}) {
  return _then(AgentVersionDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,soulLength: null == soulLength ? _self.soulLength : soulLength // ignore: cast_nullable_to_non_nullable
as int,memoryLength: null == memoryLength ? _self.memoryLength : memoryLength // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentVersionDto].
extension AgentVersionDtoPatterns on AgentVersionDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentVersionDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentVersionDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentVersionDto value)  $default,){
final _that = this;
switch (_that) {
case _AgentVersionDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentVersionDto value)?  $default,){
final _that = this;
switch (_that) {
case _AgentVersionDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String note,  int soulLength,  int memoryLength,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentVersionDto() when $default != null:
return $default(_that.id,_that.note,_that.soulLength,_that.memoryLength,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String note,  int soulLength,  int memoryLength,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _AgentVersionDto():
return $default(_that.id,_that.note,_that.soulLength,_that.memoryLength,_that.createdAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String note,  int soulLength,  int memoryLength,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AgentVersionDto() when $default != null:
return $default(_that.id,_that.note,_that.soulLength,_that.memoryLength,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentVersionDto implements AgentVersionDto {
  const _AgentVersionDto({required this.id, required this.note, required this.soulLength, required this.memoryLength, required this.createdAt});
  factory _AgentVersionDto.fromJson(Map<String, dynamic> json) => _$AgentVersionDtoFromJson(json);

@override final  String id;
@override final  String note;
@override final  int soulLength;
@override final  int memoryLength;
@override final  DateTime createdAt;

/// Create a copy of AgentVersionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentVersionDtoCopyWith<_AgentVersionDto> get copyWith => __$AgentVersionDtoCopyWithImpl<_AgentVersionDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentVersionDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentVersionDto&&(identical(other.id, id) || other.id == id)&&(identical(other.note, note) || other.note == note)&&(identical(other.soulLength, soulLength) || other.soulLength == soulLength)&&(identical(other.memoryLength, memoryLength) || other.memoryLength == memoryLength)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,note,soulLength,memoryLength,createdAt);
}

@override
String toString() {
    return 'AgentVersionDto(id: $id, note: $note, soulLength: $soulLength, memoryLength: $memoryLength, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AgentVersionDtoCopyWith<$Res> implements $AgentVersionDtoCopyWith<$Res> {
  factory _$AgentVersionDtoCopyWith(_AgentVersionDto value, $Res Function(_AgentVersionDto) _then) = __$AgentVersionDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String note, int soulLength, int memoryLength, DateTime createdAt
});




}
/// @nodoc
class __$AgentVersionDtoCopyWithImpl<$Res>
    implements _$AgentVersionDtoCopyWith<$Res> {
  __$AgentVersionDtoCopyWithImpl(this._self, this._then);

  final _AgentVersionDto _self;
  final $Res Function(_AgentVersionDto) _then;

/// Create a copy of AgentVersionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? note = null,Object? soulLength = null,Object? memoryLength = null,Object? createdAt = null,}) {
  return _then(_AgentVersionDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,soulLength: null == soulLength ? _self.soulLength : soulLength // ignore: cast_nullable_to_non_nullable
as int,memoryLength: null == memoryLength ? _self.memoryLength : memoryLength // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
