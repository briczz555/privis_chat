import '../entities/workspace.dart';
import '../entities/workspace_member.dart';

abstract interface class WorkspaceRepository {
  Future<List<Workspace>> list();

  Future<Workspace> create({required String name});

  Future<Workspace> get(String id);

  Future<Workspace> update({
    required String id,
    String? name,
    String? instructions,
  });

  Future<void> archive(String id);

  Future<List<WorkspaceMember>> members(String id);

  Future<WorkspaceMember> addMember({
    required String workspaceId,
    required String email,
    required String role,
  });

  Future<WorkspaceMember> updateMemberRole({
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
