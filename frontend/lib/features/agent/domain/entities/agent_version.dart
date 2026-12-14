import 'package:freezed_annotation/freezed_annotation.dart';

part 'agent_version.freezed.dart';

@freezed
sealed class AgentVersion with _$AgentVersion {
  const AgentVersion._();

  const factory AgentVersion({
    required String id,
    required String note,
    required int soulLength,
    required int memoryLength,
    required DateTime createdAt,
  }) = _AgentVersion;

  String get noteLabel {
    return switch (note) {
      'soul' => 'Soul disimpan',
      'memory' => 'Memory disimpan',
      'restore' => 'Versi dipulihkan',
      _ => note,
    };
  }
}
