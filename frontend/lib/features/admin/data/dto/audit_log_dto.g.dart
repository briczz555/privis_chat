// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_log_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuditLogDto _$AuditLogDtoFromJson(Map<String, dynamic> json) => _AuditLogDto(
  id: json['id'] as String,
  action: json['action'] as String,
  targetType: json['targetType'] as String,
  targetId: json['targetId'] as String,
  meta: json['meta'] as Map<String, dynamic>,
  createdAt: DateTime.parse(json['createdAt'] as String),
  actorName: json['actorName'] as String?,
  actorEmail: json['actorEmail'] as String?,
);

Map<String, dynamic> _$AuditLogDtoToJson(_AuditLogDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'action': instance.action,
      'targetType': instance.targetType,
      'targetId': instance.targetId,
      'meta': instance.meta,
      'createdAt': instance.createdAt.toIso8601String(),
      'actorName': instance.actorName,
      'actorEmail': instance.actorEmail,
    };
