// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diorama_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Null when no Diorama server is configured — everything then runs on
/// this device.

@ProviderFor(dioramaApi)
final dioramaApiProvider = DioramaApiProvider._();

/// Null when no Diorama server is configured — everything then runs on
/// this device.

final class DioramaApiProvider
    extends $FunctionalProvider<DioramaApi?, DioramaApi?, DioramaApi?>
    with $Provider<DioramaApi?> {
  /// Null when no Diorama server is configured — everything then runs on
  /// this device.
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

String _$dioramaApiHash() => r'0a0f4e3c85a068eb755146ff1b075e5ce698d894';
