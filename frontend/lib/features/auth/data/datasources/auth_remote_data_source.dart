import 'package:dio/dio.dart';

import '../dto/auth_session_dto.dart';
import '../dto/auth_user_dto.dart';
import '../dto/device_dto.dart';

abstract interface class IAuthRemoteDataSource {
  Future<AuthSessionDto> login({
    required String email,
    required String password,
  });

  Future<AuthSessionDto> refresh(String refreshToken);

  Future<AuthUserDto> me();

  Future<AuthSessionDto> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> logout(String refreshToken);

  Future<void> logoutAll();

  Future<List<DeviceDto>> getDevices();

  Future<void> revokeDevice(String id);
}

class AuthRemoteDataSource implements IAuthRemoteDataSource {
  AuthRemoteDataSource(this._dio, this._authDio);

  final Dio _dio;
  final Dio _authDio;

  @override
  Future<AuthSessionDto> login({
    required String email,
    required String password,
  }) async {
    final response = await _authDio.post<dynamic>(
      '/api/v1/auth/login',
      data: {'email': email, 'password': password},
    );
    return AuthSessionDto.fromJson(_asObject(response.data));
  }

  @override
  Future<AuthSessionDto> refresh(String refreshToken) async {
    final response = await _authDio.post<dynamic>(
      '/api/v1/auth/refresh',
      data: {'refreshToken': refreshToken},
    );
    return AuthSessionDto.fromJson(_asObject(response.data));
  }

  @override
  Future<AuthUserDto> me() async {
    final response = await _dio.get<dynamic>('/api/v1/auth/me');
    return AuthUserDto.fromJson(_asObject(response.data));
  }

  @override
  Future<AuthSessionDto> changePassword({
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
    return AuthSessionDto.fromJson(_asObject(response.data));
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
  Future<List<DeviceDto>> getDevices() async {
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
      return DeviceDto.fromJson(item);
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
