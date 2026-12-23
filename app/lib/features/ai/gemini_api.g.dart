// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gemini_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(geminiApi)
final geminiApiProvider = GeminiApiProvider._();

final class GeminiApiProvider
    extends $FunctionalProvider<GeminiApi, GeminiApi, GeminiApi>
    with $Provider<GeminiApi> {
  GeminiApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geminiApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geminiApiHash();

  @$internal
  @override
  $ProviderElement<GeminiApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GeminiApi create(Ref ref) {
    return geminiApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeminiApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeminiApi>(value),
    );
  }
}

String _$geminiApiHash() => r'3771c3f6c43083bc702950c54888a511ca10dbf3';
