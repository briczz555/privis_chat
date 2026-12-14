import 'package:dio/dio.dart';

import '../models/admin_user_model.dart';
import '../models/audit_log_model.dart';

abstract interface class IAdminRemoteDataSource {
  Future<List<AdminUserModel>> listUsers();

  Future<AdminUserModel> createUser({
    required String email,
    required String name,
    required String role,
    required String initialPassword,
  });

  Future<AdminUserModel> updateUser({
    required String id,
    String? name,
    String? role,
    String? status,
  });

  Future<void> resetPassword({
    required String id,
    required String newPassword,
  });

  Future<List<AuditLogModel>> listAuditLogs(int limit);
}

class AdminRemoteDataSource implements IAdminRemoteDataSource {
  AdminRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<List<AdminUserModel>> listUsers() async {
    final response = await _dio.get<dynamic>('/api/v1/admin/users');
    final data = _asObject(response.data);
    final items = data['users'];
    if (items is! List) {
      throw const FormatException('Daftar user tidak valid.');
    }

    return items.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Item user tidak valid.');
      }
      return AdminUserModel.fromJson(item);
    }).toList();
  }

  @override
  Future<AdminUserModel> createUser({
    required String email,
    required String name,
    required String role,
    required String initialPassword,
  }) async {
    final response = await _dio.post<dynamic>(
      '/api/v1/admin/users',
      data: {
        'email': email,
        'name': name,
        'role': role,
        'initialPassword': initialPassword,
      },
    );
    return AdminUserModel.fromJson(_asObject(response.data));
  }

  @override
  Future<AdminUserModel> updateUser({
    required String id,
    String? name,
    String? role,
    String? status,
  }) async {
    final payload = <String, dynamic>{};
    if (name != null) {
      payload['name'] = name;
    }
    if (role != null) {
      payload['role'] = role;
    }
    if (status != null) {
      payload['status'] = status;
    }

    final response = await _dio.patch<dynamic>(
      '/api/v1/admin/users/$id',
      data: payload,
    );
    return AdminUserModel.fromJson(_asObject(response.data));
  }

  @override
  Future<void> resetPassword({
    required String id,
    required String newPassword,
  }) async {
    await _dio.post<dynamic>(
      '/api/v1/admin/users/$id/reset-password',
      data: {'newPassword': newPassword},
    );
  }

  @override
  Future<List<AuditLogModel>> listAuditLogs(int limit) async {
    final response = await _dio.get<dynamic>(
      '/api/v1/admin/audit-logs',
      queryParameters: {'limit': limit},
    );
    final data = _asObject(response.data);
    final items = data['logs'];
    if (items is! List) {
      throw const FormatException('Daftar audit log tidak valid.');
    }

    return items.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Item audit log tidak valid.');
      }
      return AuditLogModel.fromJson(item);
    }).toList();
  }

  Map<String, dynamic> _asObject(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    throw const FormatException('Respons server tidak valid.');
  }
}
