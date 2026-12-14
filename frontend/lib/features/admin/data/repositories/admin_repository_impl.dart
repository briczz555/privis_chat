import 'package:dio/dio.dart';

import '../../../../core/network/exceptions/network_exception.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../domain/entities/audit_log_entry.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/admin_remote_data_source.dart';

class AdminRepositoryImpl implements AdminRepository {
  AdminRepositoryImpl(this._remote);

  final IAdminRemoteDataSource _remote;

  @override
  Future<List<AuthUser>> listUsers() {
    return _guard(() async {
      final models = await _remote.listUsers();
      return models.map((model) => model.toEntity()).toList();
    });
  }

  @override
  Future<AuthUser> createUser({
    required String email,
    required String name,
    required String role,
    required String initialPassword,
  }) {
    return _guard(() async {
      final model = await _remote.createUser(
        email: email,
        name: name,
        role: role,
        initialPassword: initialPassword,
      );
      return model.toEntity();
    });
  }

  @override
  Future<AuthUser> updateUser({
    required String id,
    String? name,
    String? role,
    String? status,
  }) {
    return _guard(() async {
      final model = await _remote.updateUser(
        id: id,
        name: name,
        role: role,
        status: status,
      );
      return model.toEntity();
    });
  }

  @override
  Future<void> resetPassword({
    required String id,
    required String newPassword,
  }) {
    return _guard(
      () => _remote.resetPassword(id: id, newPassword: newPassword),
    );
  }

  @override
  Future<List<AuditLogEntry>> listAuditLogs({int limit = 100}) {
    return _guard(() async {
      final models = await _remote.listAuditLogs(limit);
      return models.map((model) => model.toEntity()).toList();
    });
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      throw mapDioException(e);
    } on FormatException catch (e) {
      throw UnknownNetworkException(e.message);
    } on TypeError {
      throw const UnknownNetworkException('Format respons server tidak valid.');
    }
  }
}
