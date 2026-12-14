import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/device_session.dart';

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

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      id: json['id'] as String? ?? '',
      deviceName: json['deviceName'] as String? ?? '',
      userAgent: json['userAgent'] as String? ?? '',
      ip: json['ip'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      lastUsedAt: DateTime.tryParse(json['lastUsedAt'] as String? ?? ''),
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
