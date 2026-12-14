import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_user_dto.freezed.dart';
part 'admin_user_dto.g.dart';

@freezed
sealed class AdminUserDto with _$AdminUserDto {
  const factory AdminUserDto({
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
  }) = _AdminUserDto;

  factory AdminUserDto.fromJson(Map<String, dynamic> json) =>
      _$AdminUserDtoFromJson(json);
}
