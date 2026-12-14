import '../entities/agent_profile.dart';
import '../entities/agent_version.dart';

abstract interface class AgentRepository {
  Future<AgentProfile> getProfile();

  Future<AgentProfile> updateSoul(String content);

  Future<AgentProfile> updateMemory(String content);

  Future<List<AgentVersion>> versions({int limit = 20});

  Future<AgentProfile> restoreVersion(String versionId);
}
