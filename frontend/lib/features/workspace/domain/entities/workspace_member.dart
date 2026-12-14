import 'package:freezed_annotation/freezed_annotation.dart';

part 'workspace_member.freezed.dart';

@freezed
sealed class WorkspaceMember with _$WorkspaceMember {
  const WorkspaceMember._();

  const factory WorkspaceMember({
    required String userId,
    required String name,
    required String email,
    required String role,
    required DateTime joinedAt,
  }) = _WorkspaceMember;

  bool get isOwner => role == 'owner';
  bool get isAdmin => role == 'admin';
}
