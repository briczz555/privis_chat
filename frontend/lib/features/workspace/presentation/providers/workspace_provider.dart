import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/datasources/workspace_remote_data_source.dart';
import '../../data/repositories/workspace_repository_impl.dart';
import '../../domain/entities/workspace.dart';
import '../../domain/entities/workspace_member.dart';
import '../../domain/repositories/workspace_repository.dart';

part 'workspace_provider.g.dart';

@riverpod
IWorkspaceRemoteDataSource workspaceRemoteDataSource(Ref ref) {
  return WorkspaceRemoteDataSource(ref.watch(dioProvider));
}

@riverpod
WorkspaceRepository workspaceRepository(Ref ref) {
  return WorkspaceRepositoryImpl(ref.watch(workspaceRemoteDataSourceProvider));
}

@riverpod
Future<List<Workspace>> workspaceList(Ref ref) {
  return ref.watch(workspaceRepositoryProvider).list();
}

@riverpod
Future<Workspace> workspaceDetail(Ref ref, String id) {
  return ref.watch(workspaceRepositoryProvider).get(id);
}

@riverpod
Future<List<WorkspaceMember>> workspaceMembers(Ref ref, String id) {
  return ref.watch(workspaceRepositoryProvider).members(id);
}
