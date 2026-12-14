// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AgentProfileDto _$AgentProfileDtoFromJson(Map<String, dynamic> json) =>
    _AgentProfileDto(
      soulMd: json['soulMd'] as String,
      memoryMd: json['memoryMd'] as String,
      model: json['model'] as String,
      versionCount: (json['versionCount'] as num).toInt(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$AgentProfileDtoToJson(_AgentProfileDto instance) =>
    <String, dynamic>{
      'soulMd': instance.soulMd,
      'memoryMd': instance.memoryMd,
      'model': instance.model,
      'versionCount': instance.versionCount,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
