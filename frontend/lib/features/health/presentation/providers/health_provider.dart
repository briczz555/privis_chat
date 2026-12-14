import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/datasources/health_remote_data_source.dart';
import '../../data/repositories/health_repository_impl.dart';
import '../../domain/entities/health_entity.dart';
import '../../domain/repositories/health_repository.dart';
import '../../domain/usecases/get_health_usecase.dart';

part 'health_provider.g.dart';

@riverpod
IHealthRemoteDataSource healthRemoteDataSource(Ref ref) {
  return HealthRemoteDataSource(ref.watch(dioProvider));
}

@riverpod
HealthRepository healthRepository(Ref ref) {
  return HealthRepositoryImpl(ref.watch(healthRemoteDataSourceProvider));
}

@riverpod
GetHealthUsecase getHealthUsecase(Ref ref) {
  return GetHealthUsecase(ref.watch(healthRepositoryProvider));
}

@riverpod
Future<HealthEntity> health(Ref ref) {
  return ref.watch(getHealthUsecaseProvider).call();
}
