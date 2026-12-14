import 'package:dio/dio.dart';

import '../models/auth_session_model.dart';
import '../models/auth_user_model.dart';
import '../models/device_model.dart';

abstract interface class IAuthRemoteDataSource {
  Future<AuthSessionModel> login({
    required String email,
    required String password,
  });

  Future<AuthSessionModel> refresh(String refreshToken);

  Future<AuthUserModel> me();

  Future<AuthSessionModel> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> logout(String refreshToken);

  Future<void> logoutAll();

  Future<List<DeviceModel>> getDevices();

  Future<void> revokeDevice(String id);
}

class AuthRemoteDataSource implements IAuthRemoteDataSource {
  AuthRemoteDataSource(this._dio, this._authDio);

  final Dio _dio;
  final Dio _authDio;

  @override
  Future<AuthSessionModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _authDio.post<dynamic>(
      '/api/v1/auth/login',
      data: {'email': email, 'password': password},
    );
    return AuthSessionModel.fromJson(_asObject(response.data));
  }

  @override
  Future<AuthSessionModel> refresh(String refreshToken) async {
    final response = await _authDio.post<dynamic>(
      '/api/v1/auth/refresh',
      data: {'refreshToken': refreshToken},
    );
    return AuthSessionModel.fromJson(_asObject(response.data));
  }

  @override
  Future<AuthUserModel> me() async {
    final response = await _dio.get<dynamic>('/api/v1/auth/me');
    return AuthUserModel.fromJson(_asObject(response.data));
  }

  @override
  Future<AuthSessionModel> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await _dio.post<dynamic>(
      '/api/v1/auth/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
    return AuthSessionModel.fromJson(_asObject(response.data));
  }

  @override
  Future<void> logout(String refreshToken) async {
    await _authDio.post<dynamic>(
      '/api/v1/auth/logout',
      data: {'refreshToken': refreshToken},
    );
  }

  @override
  Future<void> logoutAll() async {
    await _dio.post<dynamic>('/api/v1/auth/logout-all');
  }

  @override
  Future<List<DeviceModel>> getDevices() async {
    final response = await _dio.get<dynamic>('/api/v1/auth/devices');
    final data = _asObject(response.data);
    final items = data['devices'];
    if (items is! List) {
      throw const FormatException('Daftar perangkat tidak valid.');
    }

    return items.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Item perangkat tidak valid.');
      }
      return DeviceModel.fromJson(item);
    }).toList();
  }

  @override
  Future<void> revokeDevice(String id) async {
    await _dio.delete<dynamic>('/api/v1/auth/devices/$id');
  }

  Map<String, dynamic> _asObject(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    throw const FormatException('Respons server tidak valid.');
  }
}
