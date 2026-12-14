import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user.freezed.dart';

@freezed
sealed class AuthUser with _$AuthUser {
  const AuthUser._();

  const factory AuthUser({
    required String id,
    required String orgId,
    required String email,
    required String name,
    required String role,
    required String status,
    required bool mustChangePassword,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? lastLoginAt,
  }) = _AuthUser;

  bool get isAdmin => role == 'admin';
  bool get isActive => status == 'active';
}
