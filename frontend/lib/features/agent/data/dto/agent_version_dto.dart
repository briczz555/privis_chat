import 'package:freezed_annotation/freezed_annotation.dart';

part 'agent_version_dto.freezed.dart';
part 'agent_version_dto.g.dart';

@freezed
sealed class AgentVersionDto with _$AgentVersionDto {
  const factory AgentVersionDto({
    required String id,
    required String note,
    required int soulLength,
    required int memoryLength,
    required DateTime createdAt,
  }) = _AgentVersionDto;

  factory AgentVersionDto.fromJson(Map<String, dynamic> json) =>
      _$AgentVersionDtoFromJson(json);
}
