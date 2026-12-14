// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(agentRemoteDataSource)
final agentRemoteDataSourceProvider = AgentRemoteDataSourceProvider._();

final class AgentRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          IAgentRemoteDataSource,
          IAgentRemoteDataSource,
          IAgentRemoteDataSource
        >
    with $Provider<IAgentRemoteDataSource> {
  AgentRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'agentRemoteDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$agentRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<IAgentRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  IAgentRemoteDataSource create(Ref ref) {
    return agentRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IAgentRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IAgentRemoteDataSource>(value),
    );
  }
}

String _$agentRemoteDataSourceHash() =>
    r'a0cd8b5580833effc2eab7373be59b19489f5ca7';

@ProviderFor(agentRepository)
final agentRepositoryProvider = AgentRepositoryProvider._();

final class AgentRepositoryProvider
    extends
        $FunctionalProvider<AgentRepository, AgentRepository, AgentRepository>
    with $Provider<AgentRepository> {
  AgentRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'agentRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$agentRepositoryHash();

  @$internal
  @override
  $ProviderElement<AgentRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AgentRepository create(Ref ref) {
    return agentRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AgentRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AgentRepository>(value),
    );
  }
}

String _$agentRepositoryHash() => r'8bb15ff5955cf6a8580e6cff29b58440b7018dee';

@ProviderFor(AgentController)
final agentControllerProvider = AgentControllerProvider._();

final class AgentControllerProvider
    extends $AsyncNotifierProvider<AgentController, AgentProfile> {
  AgentControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'agentControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$agentControllerHash();

  @$internal
  @override
  AgentController create() => AgentController();
}

String _$agentControllerHash() => r'85523d216c86e2deaf5e5e3e8a53b63a1823dc2f';

abstract class _$AgentController extends $AsyncNotifier<AgentProfile> {
  FutureOr<AgentProfile> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AgentProfile>, AgentProfile>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AgentProfile>, AgentProfile>,
              AsyncValue<AgentProfile>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(agentVersions)
final agentVersionsProvider = AgentVersionsProvider._();

final class AgentVersionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AgentVersion>>,
          List<AgentVersion>,
          FutureOr<List<AgentVersion>>
        >
    with
        $FutureModifier<List<AgentVersion>>,
        $FutureProvider<List<AgentVersion>> {
  AgentVersionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'agentVersionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$agentVersionsHash();

  @$internal
  @override
  $FutureProviderElement<List<AgentVersion>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AgentVersion>> create(Ref ref) {
    return agentVersions(ref);
  }
}

String _$agentVersionsHash() => r'e3106ea80ce822d5415fa7985d179f3f459a4329';
