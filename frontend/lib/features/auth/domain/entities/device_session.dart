import 'package:freezed_annotation/freezed_annotation.dart';

part 'device_session.freezed.dart';

@freezed
sealed class DeviceSession with _$DeviceSession {
  const factory DeviceSession({
    required String id,
    required String deviceName,
    required String userAgent,
    required String ip,
    required DateTime createdAt,
    required DateTime expiresAt,
    DateTime? lastUsedAt,
  }) = _DeviceSession;
}
