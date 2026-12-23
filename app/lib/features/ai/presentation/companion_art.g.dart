// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'companion_art.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// slot → image location for every generated image of a book: a file path
/// for on-device art, an `http(s)` URL for server art (rows mirrored with
/// an empty path). One stream for the whole book so a screen full of
/// portraits doesn't open a query each.

@ProviderFor(bookArtPaths)
final bookArtPathsProvider = BookArtPathsFamily._();

/// slot → image location for every generated image of a book: a file path
/// for on-device art, an `http(s)` URL for server art (rows mirrored with
/// an empty path). One stream for the whole book so a screen full of
/// portraits doesn't open a query each.

final class BookArtPathsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, String>>,
          Map<String, String>,
          Stream<Map<String, String>>
        >
    with
        $FutureModifier<Map<String, String>>,
        $StreamProvider<Map<String, String>> {
  /// slot → image location for every generated image of a book: a file path
  /// for on-device art, an `http(s)` URL for server art (rows mirrored with
  /// an empty path). One stream for the whole book so a screen full of
  /// portraits doesn't open a query each.
  BookArtPathsProvider._({
    required BookArtPathsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'bookArtPathsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$bookArtPathsHash();

  @override
  String toString() {
    return r'bookArtPathsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, String>> create(Ref ref) {
    final argument = this.argument as String;
    return bookArtPaths(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BookArtPathsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bookArtPathsHash() => r'8c585bd7e64445de8e895051fadc9f083d2888da';

/// slot → image location for every generated image of a book: a file path
/// for on-device art, an `http(s)` URL for server art (rows mirrored with
/// an empty path). One stream for the whole book so a screen full of
/// portraits doesn't open a query each.

final class BookArtPathsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Map<String, String>>, String> {
  BookArtPathsFamily._()
    : super(
        retry: null,
        name: r'bookArtPathsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// slot → image location for every generated image of a book: a file path
  /// for on-device art, an `http(s)` URL for server art (rows mirrored with
  /// an empty path). One stream for the whole book so a screen full of
  /// portraits doesn't open a query each.

  BookArtPathsProvider call(String bookId) =>
      BookArtPathsProvider._(argument: bookId, from: this);

  @override
  String toString() => r'bookArtPathsProvider';
}
