// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_member_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkspaceMemberDto _$WorkspaceMemberDtoFromJson(Map<String, dynamic> json) =>
    _WorkspaceMemberDto(
      userId: json['userId'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      joinedAt: DateTime.parse(json['joinedAt'] as String),
    );

Map<String, dynamic> _$WorkspaceMemberDtoToJson(_WorkspaceMemberDto instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'name': instance.name,
      'email': instance.email,
      'role': instance.role,
      'joinedAt': instance.joinedAt.toIso8601String(),
    };
