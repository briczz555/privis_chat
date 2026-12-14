// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(healthRemoteDataSource)
final healthRemoteDataSourceProvider = HealthRemoteDataSourceProvider._();

final class HealthRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          IHealthRemoteDataSource,
          IHealthRemoteDataSource,
          IHealthRemoteDataSource
        >
    with $Provider<IHealthRemoteDataSource> {
  HealthRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'healthRemoteDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$healthRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<IHealthRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  IHealthRemoteDataSource create(Ref ref) {
    return healthRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IHealthRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IHealthRemoteDataSource>(value),
    );
  }
}

String _$healthRemoteDataSourceHash() =>
    r'1af00b187e3e993889f40e10e31bec2d2d6d12f6';

@ProviderFor(healthRepository)
final healthRepositoryProvider = HealthRepositoryProvider._();

final class HealthRepositoryProvider
    extends
        $FunctionalProvider<
          HealthRepository,
          HealthRepository,
          HealthRepository
        >
    with $Provider<HealthRepository> {
  HealthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'healthRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$healthRepositoryHash();

  @$internal
  @override
  $ProviderElement<HealthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HealthRepository create(Ref ref) {
    return healthRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HealthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HealthRepository>(value),
    );
  }
}

String _$healthRepositoryHash() => r'ee5509388f3e31fa3f883ed0861193f6d8c3fd0d';

@ProviderFor(getHealthUsecase)
final getHealthUsecaseProvider = GetHealthUsecaseProvider._();

final class GetHealthUsecaseProvider
    extends
        $FunctionalProvider<
          GetHealthUsecase,
          GetHealthUsecase,
          GetHealthUsecase
        >
    with $Provider<GetHealthUsecase> {
  GetHealthUsecaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getHealthUsecaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getHealthUsecaseHash();

  @$internal
  @override
  $ProviderElement<GetHealthUsecase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetHealthUsecase create(Ref ref) {
    return getHealthUsecase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetHealthUsecase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetHealthUsecase>(value),
    );
  }
}

String _$getHealthUsecaseHash() => r'7a0006f6fed6bb1960e16cd9c875d9aa8b2b3f8f';

@ProviderFor(health)
final healthProvider = HealthProvider._();

final class HealthProvider
    extends
        $FunctionalProvider<
          AsyncValue<HealthEntity>,
          HealthEntity,
          FutureOr<HealthEntity>
        >
    with $FutureModifier<HealthEntity>, $FutureProvider<HealthEntity> {
  HealthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'healthProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$healthHash();

  @$internal
  @override
  $FutureProviderElement<HealthEntity> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<HealthEntity> create(Ref ref) {
    return health(ref);
  }
}

String _$healthHash() => r'3c747ee7380e238f0314c098260d094a64f5119c';
