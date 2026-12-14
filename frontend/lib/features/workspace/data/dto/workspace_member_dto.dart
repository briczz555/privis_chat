import 'package:freezed_annotation/freezed_annotation.dart';

part 'workspace_member_dto.freezed.dart';
part 'workspace_member_dto.g.dart';

@freezed
sealed class WorkspaceMemberDto with _$WorkspaceMemberDto {
  const factory WorkspaceMemberDto({
    required String userId,
    required String name,
    required String email,
    required String role,
    required DateTime joinedAt,
  }) = _WorkspaceMemberDto;

  factory WorkspaceMemberDto.fromJson(Map<String, dynamic> json) =>
      _$WorkspaceMemberDtoFromJson(json);
}
