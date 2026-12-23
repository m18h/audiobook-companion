// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'extraction_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(extractionService)
final extractionServiceProvider = ExtractionServiceProvider._();

final class ExtractionServiceProvider
    extends
        $FunctionalProvider<
          ExtractionService,
          ExtractionService,
          ExtractionService
        >
    with $Provider<ExtractionService> {
  ExtractionServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'extractionServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$extractionServiceHash();

  @$internal
  @override
  $ProviderElement<ExtractionService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ExtractionService create(Ref ref) {
    return extractionService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExtractionService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExtractionService>(value),
    );
  }
}

String _$extractionServiceHash() => r'8a7b1f48fd46c050d0b1fe5a9bc1cd449163ff8f';
