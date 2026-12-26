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
///
/// All art is drawn from what is known at the end of its chapter (a
/// portrait: the chapter that introduces them), so it is left out until that
/// chapter is finished.

@ProviderFor(bookArtPaths)
final bookArtPathsProvider = BookArtPathsFamily._();

/// slot → image location for every generated image of a book: a file path
/// for on-device art, an `http(s)` URL for server art (rows mirrored with
/// an empty path). One stream for the whole book so a screen full of
/// portraits doesn't open a query each.
///
/// All art is drawn from what is known at the end of its chapter (a
/// portrait: the chapter that introduces them), so it is left out until that
/// chapter is finished.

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
  ///
  /// All art is drawn from what is known at the end of its chapter (a
  /// portrait: the chapter that introduces them), so it is left out until that
  /// chapter is finished.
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

String _$bookArtPathsHash() => r'188dae276647c86776d983cd5585d32ee4c5b0d1';

/// slot → image location for every generated image of a book: a file path
/// for on-device art, an `http(s)` URL for server art (rows mirrored with
/// an empty path). One stream for the whole book so a screen full of
/// portraits doesn't open a query each.
///
/// All art is drawn from what is known at the end of its chapter (a
/// portrait: the chapter that introduces them), so it is left out until that
/// chapter is finished.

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
  ///
  /// All art is drawn from what is known at the end of its chapter (a
  /// portrait: the chapter that introduces them), so it is left out until that
  /// chapter is finished.

  BookArtPathsProvider call(String bookId) =>
      BookArtPathsProvider._(argument: bookId, from: this);

  @override
  String toString() => r'bookArtPathsProvider';
}
