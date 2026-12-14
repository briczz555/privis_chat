import 'package:freezed_annotation/freezed_annotation.dart';

part 'audit_log_entry.freezed.dart';

@freezed
sealed class AuditLogEntry with _$AuditLogEntry {
  const factory AuditLogEntry({
    required String id,
    required String action,
    required String targetType,
    required String targetId,
    required Map<String, dynamic> meta,
    required DateTime createdAt,
    String? actorName,
    String? actorEmail,
  }) = _AuditLogEntry;
}
