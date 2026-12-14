// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_version_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AgentVersionDto _$AgentVersionDtoFromJson(Map<String, dynamic> json) =>
    _AgentVersionDto(
      id: json['id'] as String,
      note: json['note'] as String,
      soulLength: (json['soulLength'] as num).toInt(),
      memoryLength: (json['memoryLength'] as num).toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$AgentVersionDtoToJson(_AgentVersionDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'note': instance.note,
      'soulLength': instance.soulLength,
      'memoryLength': instance.memoryLength,
      'createdAt': instance.createdAt.toIso8601String(),
    };
