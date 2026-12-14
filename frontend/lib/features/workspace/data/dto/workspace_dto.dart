import 'package:freezed_annotation/freezed_annotation.dart';

part 'workspace_dto.freezed.dart';
part 'workspace_dto.g.dart';

@freezed
sealed class WorkspaceDto with _$WorkspaceDto {
  const factory WorkspaceDto({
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
  }) = _WorkspaceDto;

  factory WorkspaceDto.fromJson(Map<String, dynamic> json) =>
      _$WorkspaceDtoFromJson(json);
}
