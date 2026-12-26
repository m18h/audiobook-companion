// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'abs_http.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Authenticated dio for the connected server (a Companion server fronting
/// ABS, or ABS itself): Bearer token on every request + single-flight
/// refresh-on-401 with one retry.

@ProviderFor(absDio)
final absDioProvider = AbsDioProvider._();

/// Authenticated dio for the connected server (a Companion server fronting
/// ABS, or ABS itself): Bearer token on every request + single-flight
/// refresh-on-401 with one retry.

final class AbsDioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// Authenticated dio for the connected server (a Companion server fronting
  /// ABS, or ABS itself): Bearer token on every request + single-flight
  /// refresh-on-401 with one retry.
  AbsDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'absDioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$absDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return absDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$absDioHash() => r'3338e32d337d7854f925ab7530fb7ab4d46211c3';

@ProviderFor(absApi)
final absApiProvider = AbsApiProvider._();

final class AbsApiProvider extends $FunctionalProvider<AbsApi, AbsApi, AbsApi>
    with $Provider<AbsApi> {
  AbsApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'absApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$absApiHash();

  @$internal
  @override
  $ProviderElement<AbsApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AbsApi create(Ref ref) {
    return absApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AbsApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AbsApi>(value),
    );
  }
}

String _$absApiHash() => r'f0ea1100a483ba29cab8414500a7a662bda1afa2';
