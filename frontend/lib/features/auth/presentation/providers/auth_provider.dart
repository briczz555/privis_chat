import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/dio_provider.dart';
import '../../../../core/network/exceptions/network_exception.dart';
import '../../../../core/session/session_bridge.dart';
import '../../../../core/storage/token_store.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/device_session.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_provider.g.dart';

@riverpod
IAuthRemoteDataSource authRemoteDataSource(Ref ref) {
  return AuthRemoteDataSource(
    ref.watch(dioProvider),
    ref.watch(authDioProvider),
  );
}

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
}

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  Future<AuthUser?> build() async {
    final bridge = ref.read(sessionBridgeProvider);
    bridge.onRefresh = _refreshSession;
    bridge.onExpired = _handleExpired;

    final store = ref.read(tokenStoreProvider);
    StoredTokens? tokens;
    try {
      tokens = await store.read();
    } catch (_) {
      // Secure storage rusak/tidak tersedia: jangan biarkan app tertahan di splash.
      bridge.finishInitializing();
      return null;
    }

    if (tokens == null) {
      bridge.finishInitializing();
      return null;
    }

    bridge.restoreTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );

    try {
      final user = await ref.read(authRepositoryProvider).me();
      // Interceptor bisa saja sudah merotasi token saat /me kena 401.
      _updateBridge(
        accessToken: bridge.accessToken ?? tokens.accessToken,
        refreshToken: bridge.refreshToken ?? tokens.refreshToken,
        user: user,
      );
      return user;
    } on UnauthorizedException {
      await _clearTokens();
      bridge.clear();
      return null;
    } on NetworkException {
      // Server sedang tidak terjangkau; token lokal dibiarkan agar bisa
      // dipulihkan saat aplikasi dibuka lagi.
      return null;
    } finally {
      bridge.finishInitializing();
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final session = await ref.read(authRepositoryProvider).login(
          email: email.trim(),
          password: password,
        );
    await _persistAndBridge(session);
    if (ref.mounted) {
      state = AsyncValue.data(session.user);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final session = await ref.read(authRepositoryProvider).changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
        );
    await _persistAndBridge(session);
    if (ref.mounted) {
      state = AsyncValue.data(session.user);
    }
  }

  Future<void> logout() async {
    final bridge = ref.read(sessionBridgeProvider);
    final refreshToken = bridge.refreshToken;

    if (refreshToken != null) {
      try {
        await ref.read(authRepositoryProvider).logout(refreshToken);
      } on NetworkException {
        // Logout tetap dilanjutkan secara lokal walau server tidak terjangkau.
      }
    }

    await _clearTokens();
    bridge.clear();

    if (ref.mounted) {
      state = const AsyncValue.data(null);
    }
  }

  Future<String?> _refreshSession() async {
    final bridge = ref.read(sessionBridgeProvider);
    final refreshToken = bridge.refreshToken;
    if (refreshToken == null) {
      return null;
    }

    final session = await ref.read(authRepositoryProvider).refresh(
          refreshToken,
        );
    await _persistAndBridge(session);
    return session.accessToken;
  }

  Future<void> _persistAndBridge(AuthSession session) async {
    await ref.read(tokenStoreProvider).write(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
        );

    _updateBridge(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      user: session.user,
    );
  }

  void _updateBridge({
    required String accessToken,
    required String refreshToken,
    required AuthUser user,
  }) {
    ref.read(sessionBridgeProvider).updateSession(
          accessToken: accessToken,
          refreshToken: refreshToken,
          mustChangePassword: user.mustChangePassword,
          isAdmin: user.isAdmin,
        );
  }

  void _handleExpired() {
    unawaited(_clearTokens());
    final bridge = ref.read(sessionBridgeProvider);
    // Jangan menyentuh state saat build awal masih berjalan.
    if (ref.mounted && !bridge.isInitializing) {
      state = const AsyncValue.data(null);
    }
  }

  Future<void> _clearTokens() async {
    try {
      await ref.read(tokenStoreProvider).clear();
    } catch (_) {
      // Token lokal gagal dihapus; sesi di memori tetap sudah dibersihkan.
    }
  }
}

@riverpod
Future<List<DeviceSession>> devices(Ref ref) {
  return ref.watch(authRepositoryProvider).getDevices();
}
