// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workspace_member_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkspaceMemberDto {

 String get userId; String get name; String get email; String get role; DateTime get joinedAt;
/// Create a copy of WorkspaceMemberDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkspaceMemberDtoCopyWith<WorkspaceMemberDto> get copyWith => _$WorkspaceMemberDtoCopyWithImpl<WorkspaceMemberDto>(this as WorkspaceMemberDto, _$identity);

  /// Serializes this WorkspaceMemberDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkspaceMemberDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkspaceMemberDto&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkspaceMemberDto;
  return Object.hash(runtimeType,_this.userId,_this.name,_this.email,_this.role,_this.joinedAt);
}

@override
String toString() {
  final _this = this as WorkspaceMemberDto;
  return 'WorkspaceMemberDto(userId: ${_this.userId}, name: ${_this.name}, email: ${_this.email}, role: ${_this.role}, joinedAt: ${_this.joinedAt})';
}


}

/// @nodoc
abstract mixin class $WorkspaceMemberDtoCopyWith<$Res>  {
  factory $WorkspaceMemberDtoCopyWith(WorkspaceMemberDto value, $Res Function(WorkspaceMemberDto) _then) = _$WorkspaceMemberDtoCopyWithImpl;
@useResult
$Res call({
 String userId, String name, String email, String role, DateTime joinedAt
});




}
/// @nodoc
class _$WorkspaceMemberDtoCopyWithImpl<$Res>
    implements $WorkspaceMemberDtoCopyWith<$Res> {
  _$WorkspaceMemberDtoCopyWithImpl(this._self, this._then);

  final WorkspaceMemberDto _self;
  final $Res Function(WorkspaceMemberDto) _then;

/// Create a copy of WorkspaceMemberDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,Object? email = null,Object? role = null,Object? joinedAt = null,}) {
  return _then(WorkspaceMemberDto(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkspaceMemberDto].
extension WorkspaceMemberDtoPatterns on WorkspaceMemberDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkspaceMemberDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkspaceMemberDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkspaceMemberDto value)  $default,){
final _that = this;
switch (_that) {
case _WorkspaceMemberDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkspaceMemberDto value)?  $default,){
final _that = this;
switch (_that) {
case _WorkspaceMemberDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name,  String email,  String role,  DateTime joinedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkspaceMemberDto() when $default != null:
return $default(_that.userId,_that.name,_that.email,_that.role,_that.joinedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name,  String email,  String role,  DateTime joinedAt)  $default,) {final _that = this;
switch (_that) {
case _WorkspaceMemberDto():
return $default(_that.userId,_that.name,_that.email,_that.role,_that.joinedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name,  String email,  String role,  DateTime joinedAt)?  $default,) {final _that = this;
switch (_that) {
case _WorkspaceMemberDto() when $default != null:
return $default(_that.userId,_that.name,_that.email,_that.role,_that.joinedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkspaceMemberDto implements WorkspaceMemberDto {
  const _WorkspaceMemberDto({required this.userId, required this.name, required this.email, required this.role, required this.joinedAt});
  factory _WorkspaceMemberDto.fromJson(Map<String, dynamic> json) => _$WorkspaceMemberDtoFromJson(json);

@override final  String userId;
@override final  String name;
@override final  String email;
@override final  String role;
@override final  DateTime joinedAt;

/// Create a copy of WorkspaceMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceMemberDtoCopyWith<_WorkspaceMemberDto> get copyWith => __$WorkspaceMemberDtoCopyWithImpl<_WorkspaceMemberDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkspaceMemberDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceMemberDto&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,name,email,role,joinedAt);
}

@override
String toString() {
    return 'WorkspaceMemberDto(userId: $userId, name: $name, email: $email, role: $role, joinedAt: $joinedAt)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceMemberDtoCopyWith<$Res> implements $WorkspaceMemberDtoCopyWith<$Res> {
  factory _$WorkspaceMemberDtoCopyWith(_WorkspaceMemberDto value, $Res Function(_WorkspaceMemberDto) _then) = __$WorkspaceMemberDtoCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name, String email, String role, DateTime joinedAt
});




}
/// @nodoc
class __$WorkspaceMemberDtoCopyWithImpl<$Res>
    implements _$WorkspaceMemberDtoCopyWith<$Res> {
  __$WorkspaceMemberDtoCopyWithImpl(this._self, this._then);

  final _WorkspaceMemberDto _self;
  final $Res Function(_WorkspaceMemberDto) _then;

/// Create a copy of WorkspaceMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,Object? email = null,Object? role = null,Object? joinedAt = null,}) {
  return _then(_WorkspaceMemberDto(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
