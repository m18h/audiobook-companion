// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_generation_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(imageGenerationService)
final imageGenerationServiceProvider = ImageGenerationServiceProvider._();

final class ImageGenerationServiceProvider
    extends
        $FunctionalProvider<
          ImageGenerationService,
          ImageGenerationService,
          ImageGenerationService
        >
    with $Provider<ImageGenerationService> {
  ImageGenerationServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'imageGenerationServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$imageGenerationServiceHash();

  @$internal
  @override
  $ProviderElement<ImageGenerationService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ImageGenerationService create(Ref ref) {
    return imageGenerationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImageGenerationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImageGenerationService>(value),
    );
  }
}

String _$imageGenerationServiceHash() =>
    r'24fd1dc6ebb29ebe258301237b62ccd6e42d8057';
