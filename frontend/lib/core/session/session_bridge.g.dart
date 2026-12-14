// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_bridge.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sessionBridge)
final sessionBridgeProvider = SessionBridgeProvider._();

final class SessionBridgeProvider
    extends $FunctionalProvider<SessionBridge, SessionBridge, SessionBridge>
    with $Provider<SessionBridge> {
  SessionBridgeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionBridgeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionBridgeHash();

  @$internal
  @override
  $ProviderElement<SessionBridge> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SessionBridge create(Ref ref) {
    return sessionBridge(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SessionBridge value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SessionBridge>(value),
    );
  }
}

String _$sessionBridgeHash() => r'd1d92556ef7eed3f66783d6f0da100d5ca057b98';
