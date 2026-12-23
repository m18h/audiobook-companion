// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connect_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(connectService)
final connectServiceProvider = ConnectServiceProvider._();

final class ConnectServiceProvider
    extends $FunctionalProvider<ConnectService, ConnectService, ConnectService>
    with $Provider<ConnectService> {
  ConnectServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectServiceHash();

  @$internal
  @override
  $ProviderElement<ConnectService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectService create(Ref ref) {
    return connectService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectService>(value),
    );
  }
}

String _$connectServiceHash() => r'8149f44c28bfcae83a48a47e48b00c1fbf7ee9e2';

/// Fire-and-forget boot validation; watched once from the app root.

@ProviderFor(bootAuthorize)
final bootAuthorizeProvider = BootAuthorizeProvider._();

/// Fire-and-forget boot validation; watched once from the app root.

final class BootAuthorizeProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Fire-and-forget boot validation; watched once from the app root.
  BootAuthorizeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bootAuthorizeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bootAuthorizeHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return bootAuthorize(ref);
  }
}

String _$bootAuthorizeHash() => r'6e8cb37a3da3c75ea998e14d16e7afab568b952b';
