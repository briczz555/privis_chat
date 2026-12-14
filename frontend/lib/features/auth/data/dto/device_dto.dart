import 'package:freezed_annotation/freezed_annotation.dart';

part 'device_dto.freezed.dart';
part 'device_dto.g.dart';

@freezed
sealed class DeviceDto with _$DeviceDto {
  const factory DeviceDto({
    required String id,
    required String deviceName,
    required String userAgent,
    required String ip,
    required DateTime createdAt,
    required DateTime expiresAt,
    DateTime? lastUsedAt,
  }) = _DeviceDto;

  factory DeviceDto.fromJson(Map<String, dynamic> json) =>
      _$DeviceDtoFromJson(json);
}
