import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/workspace.dart';
import '../dto/workspace_dto.dart';

part 'workspace_model.freezed.dart';

@freezed
sealed class WorkspaceModel with _$WorkspaceModel {
  const WorkspaceModel._();

  const factory WorkspaceModel({
    required String id,
    required String orgId,
    required String kind,
    required String name,
    required String slug,
    required String ownerId,
    required String instructions,
    required String role,
    required int memberCount,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? archivedAt,
  }) = _WorkspaceModel;

  factory WorkspaceModel.fromDto(WorkspaceDto dto) {
    return WorkspaceModel(
      id: dto.id,
      orgId: dto.orgId,
      kind: dto.kind,
      name: dto.name,
      slug: dto.slug,
      ownerId: dto.ownerId,
      instructions: dto.instructions,
      role: dto.role,
      memberCount: dto.memberCount,
      createdAt: dto.createdAt,
      updatedAt: dto.updatedAt,
      archivedAt: dto.archivedAt,
    );
  }

  Workspace toEntity() {
    return Workspace(
      id: id,
      orgId: orgId,
      kind: kind,
      name: name,
      slug: slug,
      ownerId: ownerId,
      instructions: instructions,
      role: role,
      memberCount: memberCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
      archivedAt: archivedAt,
    );
  }
}
