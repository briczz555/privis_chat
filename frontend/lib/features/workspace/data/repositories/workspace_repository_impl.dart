import 'package:dio/dio.dart';

import '../../../../core/network/exceptions/network_exception.dart';
import '../../domain/entities/workspace.dart';
import '../../domain/entities/workspace_member.dart';
import '../../domain/repositories/workspace_repository.dart';
import '../datasources/workspace_remote_data_source.dart';
import '../models/workspace_member_model.dart';
import '../models/workspace_model.dart';

class WorkspaceRepositoryImpl implements WorkspaceRepository {
  WorkspaceRepositoryImpl(this._remote);

  final IWorkspaceRemoteDataSource _remote;

  @override
  Future<List<Workspace>> list() {
    return _guard(() async {
      final dtos = await _remote.list();
      return dtos
          .map((dto) => WorkspaceModel.fromDto(dto).toEntity())
          .toList();
    });
  }

  @override
  Future<Workspace> create({required String name}) {
    return _guard(() async {
      final dto = await _remote.create(name);
      return WorkspaceModel.fromDto(dto).toEntity();
    });
  }

  @override
  Future<Workspace> get(String id) {
    return _guard(() async {
      final dto = await _remote.get(id);
      return WorkspaceModel.fromDto(dto).toEntity();
    });
  }

  @override
  Future<Workspace> update({
    required String id,
    String? name,
    String? instructions,
  }) {
    return _guard(() async {
      final dto = await _remote.update(
        id: id,
        name: name,
        instructions: instructions,
      );
      return WorkspaceModel.fromDto(dto).toEntity();
    });
  }

  @override
  Future<void> archive(String id) {
    return _guard(() => _remote.archive(id));
  }

  @override
  Future<List<WorkspaceMember>> members(String id) {
    return _guard(() async {
      final dtos = await _remote.members(id);
      return dtos
          .map((dto) => WorkspaceMemberModel.fromDto(dto).toEntity())
          .toList();
    });
  }

  @override
  Future<WorkspaceMember> addMember({
    required String workspaceId,
    required String email,
    required String role,
  }) {
    return _guard(() async {
      final dto = await _remote.addMember(
        workspaceId: workspaceId,
        email: email,
        role: role,
      );
      return WorkspaceMemberModel.fromDto(dto).toEntity();
    });
  }

  @override
  Future<WorkspaceMember> updateMemberRole({
    required String workspaceId,
    required String userId,
    required String role,
  }) {
    return _guard(() async {
      final dto = await _remote.updateMemberRole(
        workspaceId: workspaceId,
        userId: userId,
        role: role,
      );
      return WorkspaceMemberModel.fromDto(dto).toEntity();
    });
  }

  @override
  Future<void> removeMember({
    required String workspaceId,
    required String userId,
  }) {
    return _guard(
      () => _remote.removeMember(workspaceId: workspaceId, userId: userId),
    );
  }

  @override
  Future<void> transferOwner({
    required String workspaceId,
    required String userId,
  }) {
    return _guard(
      () => _remote.transferOwner(workspaceId: workspaceId, userId: userId),
    );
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
