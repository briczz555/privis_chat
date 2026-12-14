import 'package:flutter_test/flutter_test.dart';
import 'package:privis_chat/features/auth/data/models/auth_session_model.dart';

void main() {
  test('AuthSessionModel mem-parsing sesi dan user', () {
    final session = AuthSessionModel.fromJson({
      'accessToken': 'access-123',
      'refreshToken': 'refresh-456',
      'expiresIn': 900,
      'user': {
        'id': 'user-1',
        'orgId': 'org-1',
        'email': 'admin@privis.local',
        'name': 'Administrator',
        'role': 'admin',
        'status': 'active',
        'mustChangePassword': true,
        'createdAt': '2026-12-14T08:00:00Z',
        'updatedAt': '2026-12-14T08:00:00Z',
        'lastLoginAt': null,
      },
    }).toEntity();

    expect(session.accessToken, 'access-123');
    expect(session.refreshToken, 'refresh-456');
    expect(session.expiresIn, 900);
    expect(session.user.email, 'admin@privis.local');
    expect(session.user.isAdmin, isTrue);
    expect(session.user.mustChangePassword, isTrue);
  });

  test('Sesi tanpa data user ditolak', () {
    expect(
      () => AuthSessionModel.fromJson({
        'accessToken': 'a',
        'refreshToken': 'b',
        'expiresIn': 1,
        'user': 'bukan-objek',
      }),
      throwsA(isA<FormatException>()),
    );
  });
}
