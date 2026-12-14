import 'package:freezed_annotation/freezed_annotation.dart';

part 'health_entity.freezed.dart';

@freezed
sealed class HealthEntity with _$HealthEntity {
  const HealthEntity._();

  const factory HealthEntity({
    required String status,
    required String version,
    required String database,
    DateTime? time,
  }) = _HealthEntity;

  bool get isHealthy => status == 'ok' && database == 'up';
}
