// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(workspaceRemoteDataSource)
final workspaceRemoteDataSourceProvider = WorkspaceRemoteDataSourceProvider._();

final class WorkspaceRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          IWorkspaceRemoteDataSource,
          IWorkspaceRemoteDataSource,
          IWorkspaceRemoteDataSource
        >
    with $Provider<IWorkspaceRemoteDataSource> {
  WorkspaceRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workspaceRemoteDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workspaceRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<IWorkspaceRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  IWorkspaceRemoteDataSource create(Ref ref) {
    return workspaceRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IWorkspaceRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IWorkspaceRemoteDataSource>(value),
    );
  }
}

String _$workspaceRemoteDataSourceHash() =>
    r'524c5fac0043c08db14ba2b7856940b879121f2a';

@ProviderFor(workspaceRepository)
final workspaceRepositoryProvider = WorkspaceRepositoryProvider._();

final class WorkspaceRepositoryProvider
    extends
        $FunctionalProvider<
          WorkspaceRepository,
          WorkspaceRepository,
          WorkspaceRepository
        >
    with $Provider<WorkspaceRepository> {
  WorkspaceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workspaceRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workspaceRepositoryHash();

  @$internal
  @override
  $ProviderElement<WorkspaceRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WorkspaceRepository create(Ref ref) {
    return workspaceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkspaceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkspaceRepository>(value),
    );
  }
}

String _$workspaceRepositoryHash() =>
    r'f0068a7e33d373fbc3b172ae308856d6477ea2f6';

@ProviderFor(workspaceList)
final workspaceListProvider = WorkspaceListProvider._();

final class WorkspaceListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Workspace>>,
          List<Workspace>,
          FutureOr<List<Workspace>>
        >
    with $FutureModifier<List<Workspace>>, $FutureProvider<List<Workspace>> {
  WorkspaceListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workspaceListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workspaceListHash();

  @$internal
  @override
  $FutureProviderElement<List<Workspace>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Workspace>> create(Ref ref) {
    return workspaceList(ref);
  }
}

String _$workspaceListHash() => r'29c636edd5bcf57379cb88db7baaaee76abe6356';

@ProviderFor(workspaceDetail)
final workspaceDetailProvider = WorkspaceDetailFamily._();

final class WorkspaceDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<Workspace>,
          Workspace,
          FutureOr<Workspace>
        >
    with $FutureModifier<Workspace>, $FutureProvider<Workspace> {
  WorkspaceDetailProvider._({
    required WorkspaceDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'workspaceDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$workspaceDetailHash();

  @override
  String toString() {
    return r'workspaceDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Workspace> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Workspace> create(Ref ref) {
    final argument = this.argument as String;
    return workspaceDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is WorkspaceDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workspaceDetailHash() => r'743c785a1ca67a22321bf56ca8692d45eadcd41a';

final class WorkspaceDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Workspace>, String> {
  WorkspaceDetailFamily._()
    : super(
        retry: null,
        name: r'workspaceDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  WorkspaceDetailProvider call(String id) =>
      WorkspaceDetailProvider._(argument: id, from: this);

  @override
  String toString() => r'workspaceDetailProvider';
}

@ProviderFor(workspaceMembers)
final workspaceMembersProvider = WorkspaceMembersFamily._();

final class WorkspaceMembersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WorkspaceMember>>,
          List<WorkspaceMember>,
          FutureOr<List<WorkspaceMember>>
        >
    with
        $FutureModifier<List<WorkspaceMember>>,
        $FutureProvider<List<WorkspaceMember>> {
  WorkspaceMembersProvider._({
    required WorkspaceMembersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'workspaceMembersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$workspaceMembersHash();

  @override
  String toString() {
    return r'workspaceMembersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<WorkspaceMember>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<WorkspaceMember>> create(Ref ref) {
    final argument = this.argument as String;
    return workspaceMembers(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is WorkspaceMembersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workspaceMembersHash() => r'8b8fbc46e2db5fdb11e6b151cf02e062c64a05eb';

final class WorkspaceMembersFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<WorkspaceMember>>, String> {
  WorkspaceMembersFamily._()
    : super(
        retry: null,
        name: r'workspaceMembersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  WorkspaceMembersProvider call(String id) =>
      WorkspaceMembersProvider._(argument: id, from: this);

  @override
  String toString() => r'workspaceMembersProvider';
}
