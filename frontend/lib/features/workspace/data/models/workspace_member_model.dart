import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/workspace_member.dart';
import '../dto/workspace_member_dto.dart';

part 'workspace_member_model.freezed.dart';

@freezed
sealed class WorkspaceMemberModel with _$WorkspaceMemberModel {
  const WorkspaceMemberModel._();

  const factory WorkspaceMemberModel({
    required String userId,
    required String name,
    required String email,
    required String role,
    required DateTime joinedAt,
  }) = _WorkspaceMemberModel;

  factory WorkspaceMemberModel.fromDto(WorkspaceMemberDto dto) {
    return WorkspaceMemberModel(
      userId: dto.userId,
      name: dto.name,
      email: dto.email,
      role: dto.role,
      joinedAt: dto.joinedAt,
    );
  }

  WorkspaceMember toEntity() {
    return WorkspaceMember(
      userId: userId,
      name: name,
      email: email,
      role: role,
      joinedAt: joinedAt,
    );
  }
}
