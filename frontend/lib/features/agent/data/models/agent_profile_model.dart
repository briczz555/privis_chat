import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/agent_profile.dart';
import '../dto/agent_profile_dto.dart';

part 'agent_profile_model.freezed.dart';

@freezed
sealed class AgentProfileModel with _$AgentProfileModel {
  const AgentProfileModel._();

  const factory AgentProfileModel({
    required String soulMd,
    required String memoryMd,
    required String model,
    required int versionCount,
    required DateTime updatedAt,
  }) = _AgentProfileModel;

  factory AgentProfileModel.fromDto(AgentProfileDto dto) {
    return AgentProfileModel(
      soulMd: dto.soulMd,
      memoryMd: dto.memoryMd,
      model: dto.model,
      versionCount: dto.versionCount,
      updatedAt: dto.updatedAt,
    );
  }

  AgentProfile toEntity() {
    return AgentProfile(
      soulMd: soulMd,
      memoryMd: memoryMd,
      model: model,
      versionCount: versionCount,
      updatedAt: updatedAt,
    );
  }
}
