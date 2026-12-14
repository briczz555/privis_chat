import 'package:dio/dio.dart';

import '../../../../core/network/exceptions/network_exception.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/device_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_session_model.dart';
import '../models/auth_user_model.dart';
import '../models/device_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final IAuthRemoteDataSource _remote;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final dto = await _remote.login(email: email, password: password);
      return AuthSessionModel.fromDto(dto).toEntity();
    });
  }

  @override
  Future<AuthSession> refresh(String refreshToken) {
    return _guard(() async {
      final dto = await _remote.refresh(refreshToken);
      return AuthSessionModel.fromDto(dto).toEntity();
    });
  }

  @override
  Future<AuthUser> me() {
    return _guard(() async {
      final dto = await _remote.me();
      return AuthUserModel.fromDto(dto).toEntity();
    });
  }

  @override
  Future<AuthSession> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _guard(() async {
      final dto = await _remote.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return AuthSessionModel.fromDto(dto).toEntity();
    });
  }

  @override
  Future<void> logout(String refreshToken) {
    return _guard(() => _remote.logout(refreshToken));
  }

  @override
  Future<void> logoutAll() {
    return _guard(_remote.logoutAll);
  }

  @override
  Future<List<DeviceSession>> getDevices() {
    return _guard(() async {
      final dtos = await _remote.getDevices();
      return dtos
          .map((dto) => DeviceModel.fromDto(dto).toEntity())
          .toList();
    });
  }

  @override
  Future<void> revokeDevice(String id) {
    return _guard(() => _remote.revokeDevice(id));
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
