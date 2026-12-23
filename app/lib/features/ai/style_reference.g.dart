// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'style_reference.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider wrapper for UI use.

@ProviderFor(styleReferenceCovers)
final styleReferenceCoversProvider = StyleReferenceCoversFamily._();

/// Provider wrapper for UI use.

final class StyleReferenceCoversProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// Provider wrapper for UI use.
  StyleReferenceCoversProvider._({
    required StyleReferenceCoversFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'styleReferenceCoversProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$styleReferenceCoversHash();

  @override
  String toString() {
    return r'styleReferenceCoversProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    final argument = this.argument as String;
    return styleReferenceCovers(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is StyleReferenceCoversProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$styleReferenceCoversHash() =>
    r'40da88a1dc003136a82065e1d1e074c056003247';

/// Provider wrapper for UI use.

final class StyleReferenceCoversFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<String>>, String> {
  StyleReferenceCoversFamily._()
    : super(
        retry: null,
        name: r'styleReferenceCoversProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provider wrapper for UI use.

  StyleReferenceCoversProvider call(String bookId) =>
      StyleReferenceCoversProvider._(argument: bookId, from: this);

  @override
  String toString() => r'styleReferenceCoversProvider';
}
