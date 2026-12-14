// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkspaceDto _$WorkspaceDtoFromJson(Map<String, dynamic> json) =>
    _WorkspaceDto(
      id: json['id'] as String,
      orgId: json['orgId'] as String,
      kind: json['kind'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      ownerId: json['ownerId'] as String,
      instructions: json['instructions'] as String,
      role: json['role'] as String,
      memberCount: (json['memberCount'] as num).toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      archivedAt: json['archivedAt'] == null
          ? null
          : DateTime.parse(json['archivedAt'] as String),
    );

Map<String, dynamic> _$WorkspaceDtoToJson(_WorkspaceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orgId': instance.orgId,
      'kind': instance.kind,
      'name': instance.name,
      'slug': instance.slug,
      'ownerId': instance.ownerId,
      'instructions': instance.instructions,
      'role': instance.role,
      'memberCount': instance.memberCount,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'archivedAt': instance.archivedAt?.toIso8601String(),
    };
