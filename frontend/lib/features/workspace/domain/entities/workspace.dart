import 'package:freezed_annotation/freezed_annotation.dart';

part 'workspace.freezed.dart';

@freezed
sealed class Workspace with _$Workspace {
  const Workspace._();

  const factory Workspace({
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
  }) = _Workspace;

  bool get isPersonal => kind == 'personal';
  bool get isProject => kind == 'project';
  bool get isOwner => role == 'owner';
  bool get canManageMembers => role == 'owner' || role == 'admin';
  bool get canEditContent =>
      role == 'owner' || role == 'admin' || role == 'editor';
}
