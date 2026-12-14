import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/agent_version.dart';
import '../dto/agent_version_dto.dart';

part 'agent_version_model.freezed.dart';

@freezed
sealed class AgentVersionModel with _$AgentVersionModel {
  const AgentVersionModel._();

  const factory AgentVersionModel({
    required String id,
    required String note,
    required int soulLength,
    required int memoryLength,
    required DateTime createdAt,
  }) = _AgentVersionModel;

  factory AgentVersionModel.fromDto(AgentVersionDto dto) {
    return AgentVersionModel(
      id: dto.id,
      note: dto.note,
      soulLength: dto.soulLength,
      memoryLength: dto.memoryLength,
      createdAt: dto.createdAt,
    );
  }

  AgentVersion toEntity() {
    return AgentVersion(
      id: id,
      note: note,
      soulLength: soulLength,
      memoryLength: memoryLength,
      createdAt: createdAt,
    );
  }
}
