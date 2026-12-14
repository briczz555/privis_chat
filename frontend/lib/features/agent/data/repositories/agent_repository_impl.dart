import 'package:dio/dio.dart';

import '../../../../core/network/exceptions/network_exception.dart';
import '../../domain/entities/agent_profile.dart';
import '../../domain/entities/agent_version.dart';
import '../../domain/repositories/agent_repository.dart';
import '../datasources/agent_remote_data_source.dart';
import '../models/agent_profile_model.dart';
import '../models/agent_version_model.dart';

class AgentRepositoryImpl implements AgentRepository {
  AgentRepositoryImpl(this._remote);

  final IAgentRemoteDataSource _remote;

  @override
  Future<AgentProfile> getProfile() {
    return _guard(() async {
      final dto = await _remote.getProfile();
      return AgentProfileModel.fromDto(dto).toEntity();
    });
  }

  @override
  Future<AgentProfile> updateSoul(String content) {
    return _guard(() async {
      final dto = await _remote.updateSoul(content);
      return AgentProfileModel.fromDto(dto).toEntity();
    });
  }

  @override
  Future<AgentProfile> updateMemory(String content) {
    return _guard(() async {
      final dto = await _remote.updateMemory(content);
      return AgentProfileModel.fromDto(dto).toEntity();
    });
  }

  @override
  Future<List<AgentVersion>> versions({int limit = 20}) {
    return _guard(() async {
      final dtos = await _remote.versions(limit);
      return dtos
          .map((dto) => AgentVersionModel.fromDto(dto).toEntity())
          .toList();
    });
  }

  @override
  Future<AgentProfile> restoreVersion(String versionId) {
    return _guard(() async {
      final dto = await _remote.restoreVersion(versionId);
      return AgentProfileModel.fromDto(dto).toEntity();
    });
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      throw mapDioException(e);
    } on FormatException catch (e) {
      throw UnknownNetworkException(e.message);
    } on TypeError {
      throw const UnknownNetworkException('Format respons server tidak valid.');
    }
  }
}
