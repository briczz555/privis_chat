import 'package:dio/dio.dart';

import '../dto/workspace_dto.dart';
import '../dto/workspace_member_dto.dart';

abstract interface class IWorkspaceRemoteDataSource {
  Future<List<WorkspaceDto>> list();

  Future<WorkspaceDto> create(String name);

  Future<WorkspaceDto> get(String id);

  Future<WorkspaceDto> update({
    required String id,
    String? name,
    String? instructions,
  });

  Future<void> archive(String id);

  Future<List<WorkspaceMemberDto>> members(String id);

  Future<WorkspaceMemberDto> addMember({
    required String workspaceId,
    required String email,
    required String role,
  });

  Future<WorkspaceMemberDto> updateMemberRole({
    required String workspaceId,
    required String userId,
    required String role,
  });

  Future<void> removeMember({
    required String workspaceId,
    required String userId,
  });

  Future<void> transferOwner({
    required String workspaceId,
    required String userId,
  });
}

class WorkspaceRemoteDataSource implements IWorkspaceRemoteDataSource {
  WorkspaceRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<List<WorkspaceDto>> list() async {
    final response = await _dio.get<dynamic>('/api/v1/workspaces');
    final data = _asObject(response.data);
    final items = data['workspaces'];
    if (items is! List) {
      throw const FormatException('Daftar workspace tidak valid.');
    }

    return items.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Item workspace tidak valid.');
      }
      return WorkspaceDto.fromJson(item);
    }).toList();
  }

  @override
  Future<WorkspaceDto> create(String name) async {
    final response = await _dio.post<dynamic>(
      '/api/v1/workspaces',
      data: {'name': name},
    );
    return WorkspaceDto.fromJson(_asObject(response.data));
  }

  @override
  Future<WorkspaceDto> get(String id) async {
    final response = await _dio.get<dynamic>('/api/v1/workspaces/$id');
    return WorkspaceDto.fromJson(_asObject(response.data));
  }

  @override
  Future<WorkspaceDto> update({
    required String id,
    String? name,
    String? instructions,
  }) async {
    final payload = <String, dynamic>{};
    if (name != null) {
      payload['name'] = name;
    }
    if (instructions != null) {
      payload['instructions'] = instructions;
    }

    final response = await _dio.patch<dynamic>(
      '/api/v1/workspaces/$id',
      data: payload,
    );
    return WorkspaceDto.fromJson(_asObject(response.data));
  }

  @override
  Future<void> archive(String id) async {
    await _dio.delete<dynamic>('/api/v1/workspaces/$id');
  }

  @override
  Future<List<WorkspaceMemberDto>> members(String id) async {
    final response = await _dio.get<dynamic>('/api/v1/workspaces/$id/members');
    final data = _asObject(response.data);
    final items = data['members'];
    if (items is! List) {
      throw const FormatException('Daftar anggota tidak valid.');
    }

    return items.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Item anggota tidak valid.');
      }
      return WorkspaceMemberDto.fromJson(item);
    }).toList();
  }

  @override
  Future<WorkspaceMemberDto> addMember({
    required String workspaceId,
    required String email,
    required String role,
  }) async {
    final response = await _dio.post<dynamic>(
      '/api/v1/workspaces/$workspaceId/members',
      data: {'email': email, 'role': role},
    );
    return WorkspaceMemberDto.fromJson(_asObject(response.data));
  }

  @override
  Future<WorkspaceMemberDto> updateMemberRole({
    required String workspaceId,
    required String userId,
    required String role,
  }) async {
    final response = await _dio.patch<dynamic>(
      '/api/v1/workspaces/$workspaceId/members/$userId',
      data: {'role': role},
    );
    return WorkspaceMemberDto.fromJson(_asObject(response.data));
  }

  @override
  Future<void> removeMember({
    required String workspaceId,
    required String userId,
  }) async {
    await _dio.delete<dynamic>(
      '/api/v1/workspaces/$workspaceId/members/$userId',
    );
  }

  @override
  Future<void> transferOwner({
    required String workspaceId,
    required String userId,
  }) async {
    await _dio.post<dynamic>(
      '/api/v1/workspaces/$workspaceId/transfer-owner',
      data: {'userId': userId},
    );
  }

  Map<String, dynamic> _asObject(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    throw const FormatException('Respons server tidak valid.');
  }
}
