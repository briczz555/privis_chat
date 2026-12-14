import 'package:dio/dio.dart';

import '../dto/health_dto.dart';

abstract interface class IHealthRemoteDataSource {
  Future<HealthDto> fetchHealth();
}

class HealthRemoteDataSource implements IHealthRemoteDataSource {
  HealthRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<HealthDto> fetchHealth() async {
    final response = await _dio.get<dynamic>('/healthz');
    final data = response.data;

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons health check bukan objek JSON.');
    }

    return HealthDto.fromJson(data);
  }
}
