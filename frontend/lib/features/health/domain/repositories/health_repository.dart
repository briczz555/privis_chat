import '../entities/health_entity.dart';

abstract interface class HealthRepository {
  Future<HealthEntity> getHealth();
}
