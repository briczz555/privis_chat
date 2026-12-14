import 'package:flutter_test/flutter_test.dart';
import 'package:privis_chat/core/session/session_bridge.dart';

void main() {
  test('refresh token hanya dijalankan sekali untuk request paralel', () async {
    final bridge = SessionBridge();
    bridge.restoreTokens(accessToken: 'lama', refreshToken: 'refresh');

    var calls = 0;
    bridge.onRefresh = () async {
      calls++;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return 'baru';
    };

    final results = await Future.wait([
      bridge.refreshAccessToken(),
      bridge.refreshAccessToken(),
    ]);

    expect(calls, 1);
    expect(results, ['baru', 'baru']);
    expect(bridge.accessToken, 'baru');

    bridge.dispose();
  });

  test('refresh gagal memanggil onExpired dan membersihkan sesi', () async {
    final bridge = SessionBridge();
    bridge.restoreTokens(accessToken: 'lama', refreshToken: 'refresh');

    var expired = false;
    bridge.onExpired = () => expired = true;
    bridge.onRefresh = () async => throw Exception('token kedaluwarsa');

    final token = await bridge.refreshAccessToken();

    expect(token, isNull);
    expect(expired, isTrue);
    expect(bridge.accessToken, isNull);
    expect(bridge.isAuthenticated, isFalse);

    bridge.dispose();
  });

  test('tanpa refresh token tidak mencoba refresh', () async {
    final bridge = SessionBridge();
    var called = false;
    bridge.onRefresh = () async {
      called = true;
      return 'baru';
    };

    final token = await bridge.refreshAccessToken();

    expect(token, isNull);
    expect(called, isFalse);

    bridge.dispose();
  });
}
