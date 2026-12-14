import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../auth/domain/entities/auth_user.dart';

part 'admin_user_model.freezed.dart';

@freezed
sealed class AdminUserModel with _$AdminUserModel {
  const AdminUserModel._();

  const factory AdminUserModel({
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
  }) = _AdminUserModel;

  factory AdminUserModel.fromJson(Map<String, dynamic> json) {
    return AdminUserModel(
      id: json['id'] as String? ?? '',
      orgId: json['orgId'] as String? ?? '',
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      role: json['role'] as String? ?? 'member',
      status: json['status'] as String? ?? 'active',
      mustChangePassword: json['mustChangePassword'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      lastLoginAt: DateTime.tryParse(json['lastLoginAt'] as String? ?? ''),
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
