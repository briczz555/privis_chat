import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privis_chat/app.dart';
import 'package:privis_chat/core/network/exceptions/network_exception.dart';
import 'package:privis_chat/core/storage/token_store.dart';
import 'package:privis_chat/features/auth/domain/entities/auth_session.dart';
import 'package:privis_chat/features/auth/domain/entities/auth_user.dart';
import 'package:privis_chat/features/auth/domain/entities/device_session.dart';
import 'package:privis_chat/features/auth/domain/repositories/auth_repository.dart';
import 'package:privis_chat/features/auth/presentation/providers/auth_provider.dart';
import 'package:privis_chat/features/workspace/domain/entities/workspace.dart';
import 'package:privis_chat/features/workspace/domain/entities/workspace_member.dart';
import 'package:privis_chat/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:privis_chat/features/workspace/presentation/providers/workspace_provider.dart';

AuthUser _user({bool mustChangePassword = false}) {
  final now = DateTime.utc(2026, 12, 14, 8);
  return AuthUser(
    id: 'user-1',
    orgId: 'org-1',
    email: 'admin@privis.local',
    name: 'Administrator',
    role: 'admin',
    status: 'active',
    mustChangePassword: mustChangePassword,
    createdAt: now,
    updatedAt: now,
  );
}

class _FakeTokenStore extends TokenStore {
  _FakeTokenStore([this.tokens]) : super(const FlutterSecureStorage());

  StoredTokens? tokens;

  @override
  Future<StoredTokens?> read() async => tokens;

  @override
  Future<void> write({
    required String accessToken,
    required String refreshToken,
  }) async {
    tokens = StoredTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  @override
  Future<void> clear() async {
    tokens = null;
  }
}

class _ThrowingTokenStore extends TokenStore {
  _ThrowingTokenStore() : super(const FlutterSecureStorage());

  @override
  Future<StoredTokens?> read() async {
    throw Exception('secure storage tidak tersedia');
  }

  @override
  Future<void> clear() async {}
}

class _FakeWorkspaceRepository implements WorkspaceRepository {
  @override
  Future<List<Workspace>> list() async => [];

  @override
  Future<Workspace> create({required String name}) =>
      throw UnimplementedError();

  @override
  Future<Workspace> get(String id) => throw UnimplementedError();

  @override
  Future<Workspace> update({
    required String id,
    String? name,
    String? instructions,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> archive(String id) => throw UnimplementedError();

  @override
  Future<List<WorkspaceMember>> members(String id) =>
      throw UnimplementedError();

  @override
  Future<WorkspaceMember> addMember({
    required String workspaceId,
    required String email,
    required String role,
  }) =>
      throw UnimplementedError();

  @override
  Future<WorkspaceMember> updateMemberRole({
    required String workspaceId,
    required String userId,
    required String role,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> removeMember({
    required String workspaceId,
    required String userId,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> transferOwner({
    required String workspaceId,
    required String userId,
  }) =>
      throw UnimplementedError();
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.currentUser});

  AuthUser? currentUser;

  @override
  Future<AuthUser> me() async {
    final user = currentUser;
    if (user == null) {
      throw const UnauthorizedException();
    }
    return user;
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final user = currentUser ?? _user();
    currentUser = user;
    return AuthSession(
      accessToken: 'access',
      refreshToken: 'refresh',
      expiresIn: 900,
      user: user,
    );
  }

  @override
  Future<AuthSession> refresh(String refreshToken) async {
    final user = currentUser ?? _user();
    return AuthSession(
      accessToken: 'access-baru',
      refreshToken: 'refresh-baru',
      expiresIn: 900,
      user: user,
    );
  }

  @override
  Future<AuthSession> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _user();
    currentUser = user;
    return AuthSession(
      accessToken: 'access',
      refreshToken: 'refresh',
      expiresIn: 900,
      user: user,
    );
  }

  @override
  Future<void> logout(String refreshToken) async {}

  @override
  Future<void> logoutAll() async {}

  @override
  Future<List<DeviceSession>> getDevices() async => [];

  @override
  Future<void> revokeDevice(String id) async {}
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required TokenStore tokenStore,
  required _FakeAuthRepository repository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        tokenStoreProvider.overrideWithValue(tokenStore),
        authRepositoryProvider.overrideWithValue(repository),
        workspaceRepositoryProvider.overrideWithValue(
          _FakeWorkspaceRepository(),
        ),
      ],
      child: const PrivisChatApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tanpa token diarahkan ke halaman login', (tester) async {
    await _pumpApp(
      tester,
      tokenStore: _FakeTokenStore(),
      repository: _FakeAuthRepository(),
    );

    expect(find.text('Masuk untuk melanjutkan'), findsOneWidget);
  });

  testWidgets('secure storage gagal tetap membuka halaman login',
      (tester) async {
    await _pumpApp(
      tester,
      tokenStore: _ThrowingTokenStore(),
      repository: _FakeAuthRepository(),
    );

    expect(find.text('Masuk untuk melanjutkan'), findsOneWidget);
  });

  testWidgets('token tersimpan memulihkan sesi ke home', (tester) async {
    await _pumpApp(
      tester,
      tokenStore: _FakeTokenStore(
        const StoredTokens(accessToken: 'a', refreshToken: 'r'),
      ),
      repository: _FakeAuthRepository(currentUser: _user()),
    );

    expect(find.text('Administrator'), findsOneWidget);
    expect(find.text('admin@privis.local'), findsOneWidget);
  });

  testWidgets('mustChangePassword memaksa halaman ganti password',
      (tester) async {
    await _pumpApp(
      tester,
      tokenStore: _FakeTokenStore(
        const StoredTokens(accessToken: 'a', refreshToken: 'r'),
      ),
      repository: _FakeAuthRepository(
        currentUser: _user(mustChangePassword: true),
      ),
    );

    expect(find.text('Ganti Password'), findsOneWidget);
  });

  testWidgets('login berhasil membawa user ke home', (tester) async {
    await _pumpApp(
      tester,
      tokenStore: _FakeTokenStore(),
      repository: _FakeAuthRepository(currentUser: _user()),
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'admin@privis.local',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Admin12345678');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Administrator'), findsOneWidget);
    expect(find.text('admin@privis.local'), findsOneWidget);
  });
}
