import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/health_entity.dart';
import '../dto/health_dto.dart';

part 'health_model.freezed.dart';

@freezed
sealed class HealthModel with _$HealthModel {
  const HealthModel._();

  const factory HealthModel({
    required String status,
    required String version,
    required String database,
    DateTime? time,
  }) = _HealthModel;

  factory HealthModel.fromDto(HealthDto dto) {
    return HealthModel(
      status: dto.status,
      version: dto.version,
      database: dto.database,
      time: dto.time,
    );
  }

  HealthEntity toEntity() {
    return HealthEntity(
      status: status,
      version: version,
      database: database,
      time: time,
    );
  }
}
