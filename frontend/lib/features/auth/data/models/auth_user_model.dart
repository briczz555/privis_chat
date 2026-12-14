import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/auth_user.dart';
import '../dto/auth_user_dto.dart';

part 'auth_user_model.freezed.dart';

@freezed
sealed class AuthUserModel with _$AuthUserModel {
  const AuthUserModel._();

  const factory AuthUserModel({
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
  }) = _AuthUserModel;

  factory AuthUserModel.fromDto(AuthUserDto dto) {
    return AuthUserModel(
      id: dto.id,
      orgId: dto.orgId,
      email: dto.email,
      name: dto.name,
      role: dto.role,
      status: dto.status,
      mustChangePassword: dto.mustChangePassword,
      createdAt: dto.createdAt,
      updatedAt: dto.updatedAt,
      lastLoginAt: dto.lastLoginAt,
    );
  }

  AuthUser toEntity() {
    return AuthUser(
      id: id,
      orgId: orgId,
      email: email,
      name: name,
      role: role,
      status: status,
      mustChangePassword: mustChangePassword,
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastLoginAt: lastLoginAt,
    );
  }
}
