import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/dio_provider.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../data/datasources/admin_remote_data_source.dart';
import '../../data/repositories/admin_repository_impl.dart';
import '../../domain/entities/audit_log_entry.dart';
import '../../domain/repositories/admin_repository.dart';

part 'admin_provider.g.dart';

@riverpod
IAdminRemoteDataSource adminRemoteDataSource(Ref ref) {
  return AdminRemoteDataSource(ref.watch(dioProvider));
}

@riverpod
AdminRepository adminRepository(Ref ref) {
  return AdminRepositoryImpl(ref.watch(adminRemoteDataSourceProvider));
}

@riverpod
Future<List<AuthUser>> adminUsers(Ref ref) {
  return ref.watch(adminRepositoryProvider).listUsers();
}

@riverpod
Future<List<AuditLogEntry>> auditLogs(Ref ref) {
  return ref.watch(adminRepositoryProvider).listAuditLogs();
}
