import 'package:freezed_annotation/freezed_annotation.dart';

part 'audit_log_dto.freezed.dart';
part 'audit_log_dto.g.dart';

@freezed
sealed class AuditLogDto with _$AuditLogDto {
  const factory AuditLogDto({
    required String id,
    required String action,
    required String targetType,
    required String targetId,
    required Map<String, dynamic> meta,
    required DateTime createdAt,
    String? actorName,
    String? actorEmail,
  }) = _AuditLogDto;

  factory AuditLogDto.fromJson(Map<String, dynamic> json) =>
      _$AuditLogDtoFromJson(json);
}
