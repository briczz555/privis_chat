import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/audit_log_entry.dart';
import '../dto/audit_log_dto.dart';

part 'audit_log_model.freezed.dart';

@freezed
sealed class AuditLogModel with _$AuditLogModel {
  const AuditLogModel._();

  const factory AuditLogModel({
    required String id,
    required String action,
    required String targetType,
    required String targetId,
    required Map<String, dynamic> meta,
    required DateTime createdAt,
    String? actorName,
    String? actorEmail,
  }) = _AuditLogModel;

  factory AuditLogModel.fromDto(AuditLogDto dto) {
    return AuditLogModel(
      id: dto.id,
      action: dto.action,
      targetType: dto.targetType,
      targetId: dto.targetId,
      meta: dto.meta,
      createdAt: dto.createdAt,
      actorName: dto.actorName,
      actorEmail: dto.actorEmail,
    );
  }

  AuditLogEntry toEntity() {
    return AuditLogEntry(
      id: id,
      action: action,
      targetType: targetType,
      targetId: targetId,
      meta: meta,
      createdAt: createdAt,
      actorName: actorName,
      actorEmail: actorEmail,
    );
  }
}
