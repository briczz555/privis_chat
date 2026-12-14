import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/audit_log_entry.dart';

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

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    final meta = json['meta'];

    return AuditLogModel(
      id: json['id'] as String? ?? '',
      action: json['action'] as String? ?? '',
      targetType: json['targetType'] as String? ?? '',
      targetId: json['targetId'] as String? ?? '',
      meta: meta is Map<String, dynamic> ? meta : const {},
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      actorName: json['actorName'] as String?,
      actorEmail: json['actorEmail'] as String?,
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
