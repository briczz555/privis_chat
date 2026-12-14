import '../entities/health_entity.dart';
import '../repositories/health_repository.dart';

class GetHealthUsecase {
  const GetHealthUsecase(this._repository);

  final HealthRepository _repository;

  Future<HealthEntity> call() => _repository.getHealth();
}
