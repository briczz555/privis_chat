import 'package:freezed_annotation/freezed_annotation.dart';

part 'agent_profile_dto.freezed.dart';
part 'agent_profile_dto.g.dart';

@freezed
sealed class AgentProfileDto with _$AgentProfileDto {
  const factory AgentProfileDto({
    required String soulMd,
    required String memoryMd,
    required String model,
    required int versionCount,
    required DateTime updatedAt,
  }) = _AgentProfileDto;

  factory AgentProfileDto.fromJson(Map<String, dynamic> json) =>
      _$AgentProfileDtoFromJson(json);
}
