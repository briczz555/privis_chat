// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(adminRemoteDataSource)
final adminRemoteDataSourceProvider = AdminRemoteDataSourceProvider._();

final class AdminRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          IAdminRemoteDataSource,
          IAdminRemoteDataSource,
          IAdminRemoteDataSource
        >
    with $Provider<IAdminRemoteDataSource> {
  AdminRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminRemoteDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<IAdminRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  IAdminRemoteDataSource create(Ref ref) {
    return adminRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IAdminRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IAdminRemoteDataSource>(value),
    );
  }
}

String _$adminRemoteDataSourceHash() =>
    r'f2bfb0ab3bc55b1803229ab2a5fc6f1a9b3dadd1';

@ProviderFor(adminRepository)
final adminRepositoryProvider = AdminRepositoryProvider._();

final class AdminRepositoryProvider
    extends
        $FunctionalProvider<AdminRepository, AdminRepository, AdminRepository>
    with $Provider<AdminRepository> {
  AdminRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminRepositoryHash();

  @$internal
  @override
  $ProviderElement<AdminRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AdminRepository create(Ref ref) {
    return adminRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AdminRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AdminRepository>(value),
    );
  }
}

String _$adminRepositoryHash() => r'a81f4ef56f2a3e4a8a1fe57452857249d1244ebd';

@ProviderFor(adminUsers)
final adminUsersProvider = AdminUsersProvider._();

final class AdminUsersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AuthUser>>,
          List<AuthUser>,
          FutureOr<List<AuthUser>>
        >
    with $FutureModifier<List<AuthUser>>, $FutureProvider<List<AuthUser>> {
  AdminUsersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminUsersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminUsersHash();

  @$internal
  @override
  $FutureProviderElement<List<AuthUser>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AuthUser>> create(Ref ref) {
    return adminUsers(ref);
  }
}

String _$adminUsersHash() => r'861324a343be9b6a2e7c91f0a59210b7ddc375cd';

@ProviderFor(auditLogs)
final auditLogsProvider = AuditLogsProvider._();

final class AuditLogsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AuditLogEntry>>,
          List<AuditLogEntry>,
          FutureOr<List<AuditLogEntry>>
        >
    with
        $FutureModifier<List<AuditLogEntry>>,
        $FutureProvider<List<AuditLogEntry>> {
  AuditLogsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'auditLogsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$auditLogsHash();

  @$internal
  @override
  $FutureProviderElement<List<AuditLogEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AuditLogEntry>> create(Ref ref) {
    return auditLogs(ref);
  }
}

String _$auditLogsHash() => r'299cf3b4b276d8a7662dd4277e9ec489519225a5';
