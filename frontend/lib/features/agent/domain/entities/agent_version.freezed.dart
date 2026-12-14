// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_version.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AgentVersion {

 String get id; String get note; int get soulLength; int get memoryLength; DateTime get createdAt;
/// Create a copy of AgentVersion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentVersionCopyWith<AgentVersion> get copyWith => _$AgentVersionCopyWithImpl<AgentVersion>(this as AgentVersion, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AgentVersion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentVersion&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.soulLength, _this.soulLength) || other.soulLength == _this.soulLength)&&(identical(other.memoryLength, _this.memoryLength) || other.memoryLength == _this.memoryLength)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as AgentVersion;
  return Object.hash(runtimeType,_this.id,_this.note,_this.soulLength,_this.memoryLength,_this.createdAt);
}

@override
String toString() {
  final _this = this as AgentVersion;
  return 'AgentVersion(id: ${_this.id}, note: ${_this.note}, soulLength: ${_this.soulLength}, memoryLength: ${_this.memoryLength}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $AgentVersionCopyWith<$Res>  {
  factory $AgentVersionCopyWith(AgentVersion value, $Res Function(AgentVersion) _then) = _$AgentVersionCopyWithImpl;
@useResult
$Res call({
 String id, String note, int soulLength, int memoryLength, DateTime createdAt
});




}
/// @nodoc
class _$AgentVersionCopyWithImpl<$Res>
    implements $AgentVersionCopyWith<$Res> {
  _$AgentVersionCopyWithImpl(this._self, this._then);

  final AgentVersion _self;
  final $Res Function(AgentVersion) _then;

/// Create a copy of AgentVersion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? note = null,Object? soulLength = null,Object? memoryLength = null,Object? createdAt = null,}) {
  return _then(AgentVersion(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,soulLength: null == soulLength ? _self.soulLength : soulLength // ignore: cast_nullable_to_non_nullable
as int,memoryLength: null == memoryLength ? _self.memoryLength : memoryLength // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentVersion].
extension AgentVersionPatterns on AgentVersion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentVersion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentVersion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentVersion value)  $default,){
final _that = this;
switch (_that) {
case _AgentVersion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentVersion value)?  $default,){
final _that = this;
switch (_that) {
case _AgentVersion() when $default != null:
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
case _AgentVersion() when $default != null:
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
case _AgentVersion():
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
case _AgentVersion() when $default != null:
return $default(_that.id,_that.note,_that.soulLength,_that.memoryLength,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _AgentVersion extends AgentVersion {
  const _AgentVersion({required this.id, required this.note, required this.soulLength, required this.memoryLength, required this.createdAt}): super._();
  

@override final  String id;
@override final  String note;
@override final  int soulLength;
@override final  int memoryLength;
@override final  DateTime createdAt;

/// Create a copy of AgentVersion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentVersionCopyWith<_AgentVersion> get copyWith => __$AgentVersionCopyWithImpl<_AgentVersion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentVersion&&(identical(other.id, id) || other.id == id)&&(identical(other.note, note) || other.note == note)&&(identical(other.soulLength, soulLength) || other.soulLength == soulLength)&&(identical(other.memoryLength, memoryLength) || other.memoryLength == memoryLength)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,note,soulLength,memoryLength,createdAt);
}

@override
String toString() {
    return 'AgentVersion(id: $id, note: $note, soulLength: $soulLength, memoryLength: $memoryLength, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AgentVersionCopyWith<$Res> implements $AgentVersionCopyWith<$Res> {
  factory _$AgentVersionCopyWith(_AgentVersion value, $Res Function(_AgentVersion) _then) = __$AgentVersionCopyWithImpl;
@override @useResult
$Res call({
 String id, String note, int soulLength, int memoryLength, DateTime createdAt
});




}
/// @nodoc
class __$AgentVersionCopyWithImpl<$Res>
    implements _$AgentVersionCopyWith<$Res> {
  __$AgentVersionCopyWithImpl(this._self, this._then);

  final _AgentVersion _self;
  final $Res Function(_AgentVersion) _then;

/// Create a copy of AgentVersion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? note = null,Object? soulLength = null,Object? memoryLength = null,Object? createdAt = null,}) {
  return _then(_AgentVersion(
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
