import 'package:freezed_annotation/freezed_annotation.dart';

part 'health_dto.freezed.dart';
part 'health_dto.g.dart';

@freezed
sealed class HealthDto with _$HealthDto {
  const factory HealthDto({
    required String status,
    required String version,
    required String database,
    DateTime? time,
  }) = _HealthDto;

  factory HealthDto.fromJson(Map<String, dynamic> json) =>
      _$HealthDtoFromJson(json);
}
