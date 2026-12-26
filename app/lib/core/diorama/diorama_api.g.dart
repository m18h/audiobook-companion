// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diorama_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Null when connected straight to ABS — books then process on this device.
/// Shares [absDio] so both APIs refresh tokens through one single flight.

@ProviderFor(dioramaApi)
final dioramaApiProvider = DioramaApiProvider._();

/// Null when connected straight to ABS — books then process on this device.
/// Shares [absDio] so both APIs refresh tokens through one single flight.

final class DioramaApiProvider
    extends $FunctionalProvider<DioramaApi?, DioramaApi?, DioramaApi?>
    with $Provider<DioramaApi?> {
  /// Null when connected straight to ABS — books then process on this device.
  /// Shares [absDio] so both APIs refresh tokens through one single flight.
  DioramaApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioramaApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioramaApiHash();

  @$internal
  @override
  $ProviderElement<DioramaApi?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DioramaApi? create(Ref ref) {
    return dioramaApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DioramaApi? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DioramaApi?>(value),
    );
  }
}

String _$dioramaApiHash() => r'ce5b7d27648a1812baee149a1005716ef2fa56a9';
