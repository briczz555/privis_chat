import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/auth_session.dart';
import '../dto/auth_session_dto.dart';
import 'auth_user_model.dart';

part 'auth_session_model.freezed.dart';

@freezed
sealed class AuthSessionModel with _$AuthSessionModel {
  const AuthSessionModel._();

  const factory AuthSessionModel({
    required String accessToken,
    required String refreshToken,
    required int expiresIn,
    required AuthUserModel user,
  }) = _AuthSessionModel;

  factory AuthSessionModel.fromDto(AuthSessionDto dto) {
    return AuthSessionModel(
      accessToken: dto.accessToken,
      refreshToken: dto.refreshToken,
      expiresIn: dto.expiresIn,
      user: AuthUserModel.fromDto(dto.user),
    );
  }

  AuthSession toEntity() {
    return AuthSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresIn: expiresIn,
      user: user.toEntity(),
    );
  }
}
