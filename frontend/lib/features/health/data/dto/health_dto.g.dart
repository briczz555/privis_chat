// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HealthDto _$HealthDtoFromJson(Map<String, dynamic> json) => _HealthDto(
  status: json['status'] as String,
  version: json['version'] as String,
  database: json['database'] as String,
  time: json['time'] == null ? null : DateTime.parse(json['time'] as String),
);

Map<String, dynamic> _$HealthDtoToJson(_HealthDto instance) =>
    <String, dynamic>{
      'status': instance.status,
      'version': instance.version,
      'database': instance.database,
      'time': instance.time?.toIso8601String(),
    };
