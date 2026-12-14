// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_user_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdminUserDto {

 String get id; String get orgId; String get email; String get name; String get role; String get status; bool get mustChangePassword; DateTime get createdAt; DateTime get updatedAt; DateTime? get lastLoginAt;
/// Create a copy of AdminUserDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminUserDtoCopyWith<AdminUserDto> get copyWith => _$AdminUserDtoCopyWithImpl<AdminUserDto>(this as AdminUserDto, _$identity);

  /// Serializes this AdminUserDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminUserDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminUserDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.orgId, _this.orgId) || other.orgId == _this.orgId)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.mustChangePassword, _this.mustChangePassword) || other.mustChangePassword == _this.mustChangePassword)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.lastLoginAt, _this.lastLoginAt) || other.lastLoginAt == _this.lastLoginAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminUserDto;
  return Object.hash(runtimeType,_this.id,_this.orgId,_this.email,_this.name,_this.role,_this.status,_this.mustChangePassword,_this.createdAt,_this.updatedAt,_this.lastLoginAt);
}

@override
String toString() {
  final _this = this as AdminUserDto;
  return 'AdminUserDto(id: ${_this.id}, orgId: ${_this.orgId}, email: ${_this.email}, name: ${_this.name}, role: ${_this.role}, status: ${_this.status}, mustChangePassword: ${_this.mustChangePassword}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, lastLoginAt: ${_this.lastLoginAt})';
}


}

/// @nodoc
abstract mixin class $AdminUserDtoCopyWith<$Res>  {
  factory $AdminUserDtoCopyWith(AdminUserDto value, $Res Function(AdminUserDto) _then) = _$AdminUserDtoCopyWithImpl;
@useResult
$Res call({
 String id, String orgId, String email, String name, String role, String status, bool mustChangePassword, DateTime createdAt, DateTime updatedAt, DateTime? lastLoginAt
});




}
/// @nodoc
class _$AdminUserDtoCopyWithImpl<$Res>
    implements $AdminUserDtoCopyWith<$Res> {
  _$AdminUserDtoCopyWithImpl(this._self, this._then);

  final AdminUserDto _self;
  final $Res Function(AdminUserDto) _then;

/// Create a copy of AdminUserDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orgId = null,Object? email = null,Object? name = null,Object? role = null,Object? status = null,Object? mustChangePassword = null,Object? createdAt = null,Object? updatedAt = null,Object? lastLoginAt = freezed,}) {
  return _then(AdminUserDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orgId: null == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,mustChangePassword: null == mustChangePassword ? _self.mustChangePassword : mustChangePassword // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastLoginAt: freezed == lastLoginAt ? _self.lastLoginAt : lastLoginAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminUserDto].
extension AdminUserDtoPatterns on AdminUserDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminUserDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminUserDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminUserDto value)  $default,){
final _that = this;
switch (_that) {
case _AdminUserDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminUserDto value)?  $default,){
final _that = this;
switch (_that) {
case _AdminUserDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String orgId,  String email,  String name,  String role,  String status,  bool mustChangePassword,  DateTime createdAt,  DateTime updatedAt,  DateTime? lastLoginAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminUserDto() when $default != null:
return $default(_that.id,_that.orgId,_that.email,_that.name,_that.role,_that.status,_that.mustChangePassword,_that.createdAt,_that.updatedAt,_that.lastLoginAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String orgId,  String email,  String name,  String role,  String status,  bool mustChangePassword,  DateTime createdAt,  DateTime updatedAt,  DateTime? lastLoginAt)  $default,) {final _that = this;
switch (_that) {
case _AdminUserDto():
return $default(_that.id,_that.orgId,_that.email,_that.name,_that.role,_that.status,_that.mustChangePassword,_that.createdAt,_that.updatedAt,_that.lastLoginAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String orgId,  String email,  String name,  String role,  String status,  bool mustChangePassword,  DateTime createdAt,  DateTime updatedAt,  DateTime? lastLoginAt)?  $default,) {final _that = this;
switch (_that) {
case _AdminUserDto() when $default != null:
return $default(_that.id,_that.orgId,_that.email,_that.name,_that.role,_that.status,_that.mustChangePassword,_that.createdAt,_that.updatedAt,_that.lastLoginAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminUserDto implements AdminUserDto {
  const _AdminUserDto({required this.id, required this.orgId, required this.email, required this.name, required this.role, required this.status, required this.mustChangePassword, required this.createdAt, required this.updatedAt, this.lastLoginAt});
  factory _AdminUserDto.fromJson(Map<String, dynamic> json) => _$AdminUserDtoFromJson(json);

@override final  String id;
@override final  String orgId;
@override final  String email;
@override final  String name;
@override final  String role;
@override final  String status;
@override final  bool mustChangePassword;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? lastLoginAt;

/// Create a copy of AdminUserDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminUserDtoCopyWith<_AdminUserDto> get copyWith => __$AdminUserDtoCopyWithImpl<_AdminUserDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminUserDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminUserDto&&(identical(other.id, id) || other.id == id)&&(identical(other.orgId, orgId) || other.orgId == orgId)&&(identical(other.email, email) || other.email == email)&&(identical(other.name, name) || other.name == name)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&(identical(other.mustChangePassword, mustChangePassword) || other.mustChangePassword == mustChangePassword)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.lastLoginAt, lastLoginAt) || other.lastLoginAt == lastLoginAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,orgId,email,name,role,status,mustChangePassword,createdAt,updatedAt,lastLoginAt);
}

@override
String toString() {
    return 'AdminUserDto(id: $id, orgId: $orgId, email: $email, name: $name, role: $role, status: $status, mustChangePassword: $mustChangePassword, createdAt: $createdAt, updatedAt: $updatedAt, lastLoginAt: $lastLoginAt)';
}


}

/// @nodoc
abstract mixin class _$AdminUserDtoCopyWith<$Res> implements $AdminUserDtoCopyWith<$Res> {
  factory _$AdminUserDtoCopyWith(_AdminUserDto value, $Res Function(_AdminUserDto) _then) = __$AdminUserDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String orgId, String email, String name, String role, String status, bool mustChangePassword, DateTime createdAt, DateTime updatedAt, DateTime? lastLoginAt
});




}
/// @nodoc
class __$AdminUserDtoCopyWithImpl<$Res>
    implements _$AdminUserDtoCopyWith<$Res> {
  __$AdminUserDtoCopyWithImpl(this._self, this._then);

  final _AdminUserDto _self;
  final $Res Function(_AdminUserDto) _then;

/// Create a copy of AdminUserDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orgId = null,Object? email = null,Object? name = null,Object? role = null,Object? status = null,Object? mustChangePassword = null,Object? createdAt = null,Object? updatedAt = null,Object? lastLoginAt = freezed,}) {
  return _then(_AdminUserDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orgId: null == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,mustChangePassword: null == mustChangePassword ? _self.mustChangePassword : mustChangePassword // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastLoginAt: freezed == lastLoginAt ? _self.lastLoginAt : lastLoginAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
