import '../entities/auth_session.dart';
import '../entities/auth_user.dart';
import '../entities/device_session.dart';

abstract interface class AuthRepository {
  Future<AuthSession> login({
    required String email,
    required String password,
  });

  Future<AuthSession> refresh(String refreshToken);

  Future<AuthUser> me();

  Future<AuthSession> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> logout(String refreshToken);

  Future<void> logoutAll();

  Future<List<DeviceSession>> getDevices();

  Future<void> revokeDevice(String id);
}
