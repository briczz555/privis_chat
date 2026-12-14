import 'package:dio/dio.dart';

import '../dto/agent_profile_dto.dart';
import '../dto/agent_version_dto.dart';

abstract interface class IAgentRemoteDataSource {
  Future<AgentProfileDto> getProfile();

  Future<AgentProfileDto> updateSoul(String content);

  Future<AgentProfileDto> updateMemory(String content);

  Future<List<AgentVersionDto>> versions(int limit);

  Future<AgentProfileDto> restoreVersion(String versionId);
}

class AgentRemoteDataSource implements IAgentRemoteDataSource {
  AgentRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<AgentProfileDto> getProfile() async {
    final response = await _dio.get<dynamic>('/api/v1/agent/me');
    return AgentProfileDto.fromJson(_asObject(response.data));
  }

  @override
  Future<AgentProfileDto> updateSoul(String content) async {
    final response = await _dio.put<dynamic>(
      '/api/v1/agent/me/soul',
      data: {'content': content},
    );
    return AgentProfileDto.fromJson(_asObject(response.data));
  }

  @override
  Future<AgentProfileDto> updateMemory(String content) async {
    final response = await _dio.put<dynamic>(
      '/api/v1/agent/me/memory',
      data: {'content': content},
    );
    return AgentProfileDto.fromJson(_asObject(response.data));
  }

  @override
  Future<List<AgentVersionDto>> versions(int limit) async {
    final response = await _dio.get<dynamic>(
      '/api/v1/agent/me/versions',
      queryParameters: {'limit': limit},
    );
    final data = _asObject(response.data);
    final items = data['versions'];
    if (items is! List) {
      throw const FormatException('Daftar versi tidak valid.');
    }

    return items.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Item versi tidak valid.');
      }
      return AgentVersionDto.fromJson(item);
    }).toList();
  }

  @override
  Future<AgentProfileDto> restoreVersion(String versionId) async {
    final response = await _dio.post<dynamic>(
      '/api/v1/agent/me/versions/$versionId/restore',
    );
    return AgentProfileDto.fromJson(_asObject(response.data));
  }

  Map<String, dynamic> _asObject(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    throw const FormatException('Respons server tidak valid.');
  }
}
