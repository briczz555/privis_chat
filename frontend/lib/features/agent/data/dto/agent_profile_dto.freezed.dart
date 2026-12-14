// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_profile_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AgentProfileDto {

 String get soulMd; String get memoryMd; String get model; int get versionCount; DateTime get updatedAt;
/// Create a copy of AgentProfileDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentProfileDtoCopyWith<AgentProfileDto> get copyWith => _$AgentProfileDtoCopyWithImpl<AgentProfileDto>(this as AgentProfileDto, _$identity);

  /// Serializes this AgentProfileDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AgentProfileDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentProfileDto&&(identical(other.soulMd, _this.soulMd) || other.soulMd == _this.soulMd)&&(identical(other.memoryMd, _this.memoryMd) || other.memoryMd == _this.memoryMd)&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.versionCount, _this.versionCount) || other.versionCount == _this.versionCount)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AgentProfileDto;
  return Object.hash(runtimeType,_this.soulMd,_this.memoryMd,_this.model,_this.versionCount,_this.updatedAt);
}

@override
String toString() {
  final _this = this as AgentProfileDto;
  return 'AgentProfileDto(soulMd: ${_this.soulMd}, memoryMd: ${_this.memoryMd}, model: ${_this.model}, versionCount: ${_this.versionCount}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $AgentProfileDtoCopyWith<$Res>  {
  factory $AgentProfileDtoCopyWith(AgentProfileDto value, $Res Function(AgentProfileDto) _then) = _$AgentProfileDtoCopyWithImpl;
@useResult
$Res call({
 String soulMd, String memoryMd, String model, int versionCount, DateTime updatedAt
});




}
/// @nodoc
class _$AgentProfileDtoCopyWithImpl<$Res>
    implements $AgentProfileDtoCopyWith<$Res> {
  _$AgentProfileDtoCopyWithImpl(this._self, this._then);

  final AgentProfileDto _self;
  final $Res Function(AgentProfileDto) _then;

/// Create a copy of AgentProfileDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? soulMd = null,Object? memoryMd = null,Object? model = null,Object? versionCount = null,Object? updatedAt = null,}) {
  return _then(AgentProfileDto(
soulMd: null == soulMd ? _self.soulMd : soulMd // ignore: cast_nullable_to_non_nullable
as String,memoryMd: null == memoryMd ? _self.memoryMd : memoryMd // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,versionCount: null == versionCount ? _self.versionCount : versionCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentProfileDto].
extension AgentProfileDtoPatterns on AgentProfileDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentProfileDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentProfileDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentProfileDto value)  $default,){
final _that = this;
switch (_that) {
case _AgentProfileDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentProfileDto value)?  $default,){
final _that = this;
switch (_that) {
case _AgentProfileDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String soulMd,  String memoryMd,  String model,  int versionCount,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentProfileDto() when $default != null:
return $default(_that.soulMd,_that.memoryMd,_that.model,_that.versionCount,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String soulMd,  String memoryMd,  String model,  int versionCount,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _AgentProfileDto():
return $default(_that.soulMd,_that.memoryMd,_that.model,_that.versionCount,_that.updatedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String soulMd,  String memoryMd,  String model,  int versionCount,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _AgentProfileDto() when $default != null:
return $default(_that.soulMd,_that.memoryMd,_that.model,_that.versionCount,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentProfileDto implements AgentProfileDto {
  const _AgentProfileDto({required this.soulMd, required this.memoryMd, required this.model, required this.versionCount, required this.updatedAt});
  factory _AgentProfileDto.fromJson(Map<String, dynamic> json) => _$AgentProfileDtoFromJson(json);

@override final  String soulMd;
@override final  String memoryMd;
@override final  String model;
@override final  int versionCount;
@override final  DateTime updatedAt;

/// Create a copy of AgentProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentProfileDtoCopyWith<_AgentProfileDto> get copyWith => __$AgentProfileDtoCopyWithImpl<_AgentProfileDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentProfileDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentProfileDto&&(identical(other.soulMd, soulMd) || other.soulMd == soulMd)&&(identical(other.memoryMd, memoryMd) || other.memoryMd == memoryMd)&&(identical(other.model, model) || other.model == model)&&(identical(other.versionCount, versionCount) || other.versionCount == versionCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,soulMd,memoryMd,model,versionCount,updatedAt);
}

@override
String toString() {
    return 'AgentProfileDto(soulMd: $soulMd, memoryMd: $memoryMd, model: $model, versionCount: $versionCount, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$AgentProfileDtoCopyWith<$Res> implements $AgentProfileDtoCopyWith<$Res> {
  factory _$AgentProfileDtoCopyWith(_AgentProfileDto value, $Res Function(_AgentProfileDto) _then) = __$AgentProfileDtoCopyWithImpl;
@override @useResult
$Res call({
 String soulMd, String memoryMd, String model, int versionCount, DateTime updatedAt
});




}
/// @nodoc
class __$AgentProfileDtoCopyWithImpl<$Res>
    implements _$AgentProfileDtoCopyWith<$Res> {
  __$AgentProfileDtoCopyWithImpl(this._self, this._then);

  final _AgentProfileDto _self;
  final $Res Function(_AgentProfileDto) _then;

/// Create a copy of AgentProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? soulMd = null,Object? memoryMd = null,Object? model = null,Object? versionCount = null,Object? updatedAt = null,}) {
  return _then(_AgentProfileDto(
soulMd: null == soulMd ? _self.soulMd : soulMd // ignore: cast_nullable_to_non_nullable
as String,memoryMd: null == memoryMd ? _self.memoryMd : memoryMd // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,versionCount: null == versionCount ? _self.versionCount : versionCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
