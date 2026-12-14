import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/datasources/agent_remote_data_source.dart';
import '../../data/repositories/agent_repository_impl.dart';
import '../../domain/entities/agent_profile.dart';
import '../../domain/entities/agent_version.dart';
import '../../domain/repositories/agent_repository.dart';

part 'agent_provider.g.dart';

@riverpod
IAgentRemoteDataSource agentRemoteDataSource(Ref ref) {
  return AgentRemoteDataSource(ref.watch(dioProvider));
}

@riverpod
AgentRepository agentRepository(Ref ref) {
  return AgentRepositoryImpl(ref.watch(agentRemoteDataSourceProvider));
}

@Riverpod(keepAlive: true)
class AgentController extends _$AgentController {
  @override
  Future<AgentProfile> build() {
    return ref.watch(agentRepositoryProvider).getProfile();
  }

  Future<void> saveSoul(String content) async {
    // Tunggu build awal selesai agar aksi tidak balapan dengan getProfile().
    await future;
    final profile = await ref.read(agentRepositoryProvider).updateSoul(content);
    if (!ref.mounted) {
      return;
    }
    state = AsyncValue.data(profile);
    ref.invalidate(agentVersionsProvider);
  }

  Future<void> saveMemory(String content) async {
    await future;
    final profile =
        await ref.read(agentRepositoryProvider).updateMemory(content);
    if (!ref.mounted) {
      return;
    }
    state = AsyncValue.data(profile);
    ref.invalidate(agentVersionsProvider);
  }

  Future<void> restoreVersion(String versionId) async {
    await future;
    final profile =
        await ref.read(agentRepositoryProvider).restoreVersion(versionId);
    if (!ref.mounted) {
      return;
    }
    state = AsyncValue.data(profile);
    ref.invalidate(agentVersionsProvider);
  }
}

@riverpod
Future<List<AgentVersion>> agentVersions(Ref ref) {
  return ref.watch(agentRepositoryProvider).versions();
}
