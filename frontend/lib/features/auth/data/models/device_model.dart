import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/device_session.dart';
import '../dto/device_dto.dart';

part 'device_model.freezed.dart';

@freezed
sealed class DeviceModel with _$DeviceModel {
  const DeviceModel._();

  const factory DeviceModel({
    required String id,
    required String deviceName,
    required String userAgent,
    required String ip,
    required DateTime createdAt,
    required DateTime expiresAt,
    DateTime? lastUsedAt,
  }) = _DeviceModel;

  factory DeviceModel.fromDto(DeviceDto dto) {
    return DeviceModel(
      id: dto.id,
      deviceName: dto.deviceName,
      userAgent: dto.userAgent,
      ip: dto.ip,
      createdAt: dto.createdAt,
      expiresAt: dto.expiresAt,
      lastUsedAt: dto.lastUsedAt,
    );
  }

  DeviceSession toEntity() {
    return DeviceSession(
      id: id,
      deviceName: deviceName,
      userAgent: userAgent,
      ip: ip,
      createdAt: createdAt,
      expiresAt: expiresAt,
      lastUsedAt: lastUsedAt,
    );
  }
}
