import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_bridge.g.dart';

@Riverpod(keepAlive: true)
SessionBridge sessionBridge(Ref ref) {
  final bridge = SessionBridge();
  ref.onDispose(bridge.dispose);
  return bridge;
}

/// Menjembatani state sesi ke layer network dan router tanpa membuat
/// `core/` bergantung pada fitur auth.
///
/// Kontrak: `AuthController` wajib mengisi [onRefresh] dan [onExpired] saat
/// build pertama, lalu memanggil [updateSession] / [clear] setiap kali sesi
/// berubah. Router dan interceptor hanya membaca state dari sini.
class SessionBridge extends ChangeNotifier {
  bool _initializing = true;
  bool _authenticated = false;
  bool _mustChangePassword = false;
  bool _admin = false;
  String? _accessToken;
  String? _refreshToken;
  Future<String?>? _refreshing;

  Future<String?> Function()? onRefresh;
  void Function()? onExpired;

  bool get isInitializing => _initializing;
  bool get isAuthenticated => _authenticated;
  bool get mustChangePassword => _mustChangePassword;
  bool get isAdmin => _admin;
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  bool get canRefresh => _refreshToken != null && onRefresh != null;

  void restoreTokens({
    required String accessToken,
    required String refreshToken,
  }) {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  void updateSession({
    required String accessToken,
    required String refreshToken,
    required bool mustChangePassword,
    required bool isAdmin,
  }) {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _mustChangePassword = mustChangePassword;
    _admin = isAdmin;
    _authenticated = true;
    _initializing = false;
    notifyListeners();
  }

  void finishInitializing() {
    if (!_initializing) {
      return;
    }
    _initializing = false;
    notifyListeners();
  }

  void clear() {
    final wasActive = _authenticated || _accessToken != null;
    _accessToken = null;
    _refreshToken = null;
    _authenticated = false;
    _mustChangePassword = false;
    _admin = false;
    _initializing = false;

    if (wasActive) {
      notifyListeners();
    }
  }

  /// Refresh token hanya dipanggil sekali meski banyak request kena 401.
  Future<String?> refreshAccessToken() {
    if (!canRefresh) {
      return Future.value(null);
    }

    final pending = _refreshing;
    if (pending != null) {
      return pending;
    }

    final future = _runRefresh();
    _refreshing = future;
    return future.whenComplete(() {
      _refreshing = null;
    });
  }

  Future<String?> _runRefresh() async {
    try {
      final callback = onRefresh;
      if (callback == null) {
        return null;
      }

      final token = await callback().timeout(const Duration(seconds: 20));
      if (token == null) {
        _expire();
        return null;
      }

      _accessToken = token;
      return token;
    } catch (_) {
      _expire();
      return null;
    }
  }

  void _expire() {
    _accessToken = null;
    _refreshToken = null;
    _authenticated = false;
    _mustChangePassword = false;
    _admin = false;
    onExpired?.call();
    notifyListeners();
  }
}
