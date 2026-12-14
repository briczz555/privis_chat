// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdminUserDto _$AdminUserDtoFromJson(Map<String, dynamic> json) =>
    _AdminUserDto(
      id: json['id'] as String,
      orgId: json['orgId'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      role: json['role'] as String,
      status: json['status'] as String,
      mustChangePassword: json['mustChangePassword'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      lastLoginAt: json['lastLoginAt'] == null
          ? null
          : DateTime.parse(json['lastLoginAt'] as String),
    );

Map<String, dynamic> _$AdminUserDtoToJson(_AdminUserDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orgId': instance.orgId,
      'email': instance.email,
      'name': instance.name,
      'role': instance.role,
      'status': instance.status,
      'mustChangePassword': instance.mustChangePassword,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'lastLoginAt': instance.lastLoginAt?.toIso8601String(),
    };
