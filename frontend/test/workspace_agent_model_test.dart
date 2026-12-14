import 'package:flutter_test/flutter_test.dart';
import 'package:privis_chat/features/agent/data/dto/agent_profile_dto.dart';
import 'package:privis_chat/features/agent/data/models/agent_profile_model.dart';
import 'package:privis_chat/features/workspace/data/dto/workspace_dto.dart';
import 'package:privis_chat/features/workspace/data/models/workspace_model.dart';

void main() {
  test('WorkspaceDto dipetakan menjadi entity workspace', () {
    final dto = WorkspaceDto.fromJson({
      'id': 'ws-1',
      'orgId': 'org-1',
      'kind': 'project',
      'name': 'Proyek Alpha',
      'slug': 'proyek-alpha-abc123',
      'ownerId': 'user-1',
      'instructions': 'Fokus Q1',
      'role': 'owner',
      'memberCount': 3,
      'createdAt': '2026-12-14T08:00:00Z',
      'updatedAt': '2026-12-14T09:00:00Z',
      'archivedAt': null,
    });

    final workspace = WorkspaceModel.fromDto(dto).toEntity();

    expect(workspace.name, 'Proyek Alpha');
    expect(workspace.isProject, isTrue);
    expect(workspace.isOwner, isTrue);
    expect(workspace.canManageMembers, isTrue);
    expect(workspace.memberCount, 3);
  });

  test('AgentProfileDto dipetakan menjadi entity', () {
    final dto = AgentProfileDto.fromJson({
      'soulMd': 'Soul',
      'memoryMd': 'Memory',
      'model': 'deepseek',
      'versionCount': 2,
      'updatedAt': '2026-12-14T09:00:00Z',
    });

    final profile = AgentProfileModel.fromDto(dto).toEntity();

    expect(profile.soulMd, 'Soul');
    expect(profile.memoryMd, 'Memory');
    expect(profile.versionCount, 2);
  });
}
