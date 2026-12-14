import 'package:dio/dio.dart';

import '../../../../core/network/exceptions/network_exception.dart';
import '../../domain/entities/health_entity.dart';
import '../../domain/repositories/health_repository.dart';
import '../datasources/health_remote_data_source.dart';
import '../models/health_model.dart';

class HealthRepositoryImpl implements HealthRepository {
  HealthRepositoryImpl(this._remote);

  final IHealthRemoteDataSource _remote;

  @override
  Future<HealthEntity> getHealth() async {
    try {
      final dto = await _remote.fetchHealth();
      return HealthModel.fromDto(dto).toEntity();
    } on DioException catch (e) {
      Error.throwWithStackTrace(mapDioException(e), e.stackTrace);
    } on FormatException catch (e) {
      throw UnknownNetworkException(e.message);
    }
  }
}
