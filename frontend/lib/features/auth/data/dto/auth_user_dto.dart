import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user_dto.freezed.dart';
part 'auth_user_dto.g.dart';

@freezed
sealed class AuthUserDto with _$AuthUserDto {
  const factory AuthUserDto({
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
  }) = _AuthUserDto;

  factory AuthUserDto.fromJson(Map<String, dynamic> json) =>
      _$AuthUserDtoFromJson(json);
}
