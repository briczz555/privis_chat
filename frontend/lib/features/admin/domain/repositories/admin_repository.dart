import '../../../auth/domain/entities/auth_user.dart';
import '../entities/audit_log_entry.dart';

abstract interface class AdminRepository {
  Future<List<AuthUser>> listUsers();

  Future<AuthUser> createUser({
    required String email,
    required String name,
    required String role,
    required String initialPassword,
  });

  Future<AuthUser> updateUser({
    required String id,
    String? name,
    String? role,
    String? status,
  });

  Future<void> resetPassword({
    required String id,
    required String newPassword,
  });

  Future<List<AuditLogEntry>> listAuditLogs({int limit});
}
