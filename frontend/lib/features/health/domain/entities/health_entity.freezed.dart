// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'health_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HealthEntity {

 String get status; String get version; String get database; DateTime? get time;
/// Create a copy of HealthEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HealthEntityCopyWith<HealthEntity> get copyWith => _$HealthEntityCopyWithImpl<HealthEntity>(this as HealthEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HealthEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HealthEntity&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.database, _this.database) || other.database == _this.database)&&(identical(other.time, _this.time) || other.time == _this.time));
}


@override
int get hashCode {
  final _this = this as HealthEntity;
  return Object.hash(runtimeType,_this.status,_this.version,_this.database,_this.time);
}

@override
String toString() {
  final _this = this as HealthEntity;
  return 'HealthEntity(status: ${_this.status}, version: ${_this.version}, database: ${_this.database}, time: ${_this.time})';
}


}

/// @nodoc
abstract mixin class $HealthEntityCopyWith<$Res>  {
  factory $HealthEntityCopyWith(HealthEntity value, $Res Function(HealthEntity) _then) = _$HealthEntityCopyWithImpl;
@useResult
$Res call({
 String status, String version, String database, DateTime? time
});




}
/// @nodoc
class _$HealthEntityCopyWithImpl<$Res>
    implements $HealthEntityCopyWith<$Res> {
  _$HealthEntityCopyWithImpl(this._self, this._then);

  final HealthEntity _self;
  final $Res Function(HealthEntity) _then;

/// Create a copy of HealthEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? version = null,Object? database = null,Object? time = freezed,}) {
  return _then(HealthEntity(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,database: null == database ? _self.database : database // ignore: cast_nullable_to_non_nullable
as String,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [HealthEntity].
extension HealthEntityPatterns on HealthEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HealthEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HealthEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HealthEntity value)  $default,){
final _that = this;
switch (_that) {
case _HealthEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HealthEntity value)?  $default,){
final _that = this;
switch (_that) {
case _HealthEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  String version,  String database,  DateTime? time)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HealthEntity() when $default != null:
return $default(_that.status,_that.version,_that.database,_that.time);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  String version,  String database,  DateTime? time)  $default,) {final _that = this;
switch (_that) {
case _HealthEntity():
return $default(_that.status,_that.version,_that.database,_that.time);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  String version,  String database,  DateTime? time)?  $default,) {final _that = this;
switch (_that) {
case _HealthEntity() when $default != null:
return $default(_that.status,_that.version,_that.database,_that.time);case _:
  return null;

}
}

}

/// @nodoc


class _HealthEntity extends HealthEntity {
  const _HealthEntity({required this.status, required this.version, required this.database, this.time}): super._();
  

@override final  String status;
@override final  String version;
@override final  String database;
@override final  DateTime? time;

/// Create a copy of HealthEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HealthEntityCopyWith<_HealthEntity> get copyWith => __$HealthEntityCopyWithImpl<_HealthEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HealthEntity&&(identical(other.status, status) || other.status == status)&&(identical(other.version, version) || other.version == version)&&(identical(other.database, database) || other.database == database)&&(identical(other.time, time) || other.time == time));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,version,database,time);
}

@override
String toString() {
    return 'HealthEntity(status: $status, version: $version, database: $database, time: $time)';
}


}

/// @nodoc
abstract mixin class _$HealthEntityCopyWith<$Res> implements $HealthEntityCopyWith<$Res> {
  factory _$HealthEntityCopyWith(_HealthEntity value, $Res Function(_HealthEntity) _then) = __$HealthEntityCopyWithImpl;
@override @useResult
$Res call({
 String status, String version, String database, DateTime? time
});




}
/// @nodoc
class __$HealthEntityCopyWithImpl<$Res>
    implements _$HealthEntityCopyWith<$Res> {
  __$HealthEntityCopyWithImpl(this._self, this._then);

  final _HealthEntity _self;
  final $Res Function(_HealthEntity) _then;

/// Create a copy of HealthEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? version = null,Object? database = null,Object? time = freezed,}) {
  return _then(_HealthEntity(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,database: null == database ? _self.database : database // ignore: cast_nullable_to_non_nullable
as String,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
