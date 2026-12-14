import 'package:flutter_test/flutter_test.dart';
import 'package:privis_chat/features/health/data/dto/health_dto.dart';
import 'package:privis_chat/features/health/data/models/health_model.dart';

void main() {
  test('HealthDto mem-parsing respons API dan memetakannya ke entity', () {
    final dto = HealthDto.fromJson({
      'status': 'ok',
      'version': 'dev',
      'database': 'up',
      'time': '2026-12-14T08:30:00Z',
    });

    final entity = HealthModel.fromDto(dto).toEntity();

    expect(entity.status, 'ok');
    expect(entity.database, 'up');
    expect(entity.version, 'dev');
    expect(entity.isHealthy, isTrue);
    expect(entity.time, isNotNull);
  });

  test('Status degraded tidak dianggap sehat', () {
    final dto = HealthDto.fromJson({
      'status': 'degraded',
      'version': 'dev',
      'database': 'down',
    });

    final entity = HealthModel.fromDto(dto).toEntity();

    expect(entity.isHealthy, isFalse);
  });
}
