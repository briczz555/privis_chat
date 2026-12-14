import 'package:freezed_annotation/freezed_annotation.dart';

part 'agent_profile.freezed.dart';

@freezed
sealed class AgentProfile with _$AgentProfile {
  const factory AgentProfile({
    required String soulMd,
    required String memoryMd,
    required String model,
    required int versionCount,
    required DateTime updatedAt,
  }) = _AgentProfile;
}
