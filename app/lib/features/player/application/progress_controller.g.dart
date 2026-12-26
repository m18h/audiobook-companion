// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Per-book listening progress. `furthest` is monotonic: scrubbing backward
/// never re-seals content, and server merges can only advance it.
/// Persisted to prefs, per ABS account, so it survives restarts.

@ProviderFor(ProgressController)
final progressControllerProvider = ProgressControllerProvider._();

/// Per-book listening progress. `furthest` is monotonic: scrubbing backward
/// never re-seals content, and server merges can only advance it.
/// Persisted to prefs, per ABS account, so it survives restarts.
final class ProgressControllerProvider
    extends $NotifierProvider<ProgressController, Map<String, BookProgress>> {
  /// Per-book listening progress. `furthest` is monotonic: scrubbing backward
  /// never re-seals content, and server merges can only advance it.
  /// Persisted to prefs, per ABS account, so it survives restarts.
  ProgressControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'progressControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$progressControllerHash();

  @$internal
  @override
  ProgressController create() => ProgressController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, BookProgress> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, BookProgress>>(value),
    );
  }
}

String _$progressControllerHash() =>
    r'c8ae7f9ef341ca32871b2a6d4ea1319ba7b55ad9';

/// Per-book listening progress. `furthest` is monotonic: scrubbing backward
/// never re-seals content, and server merges can only advance it.
/// Persisted to prefs, per ABS account, so it survives restarts.

abstract class _$ProgressController
    extends $Notifier<Map<String, BookProgress>> {
  Map<String, BookProgress> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<Map<String, BookProgress>, Map<String, BookProgress>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, BookProgress>, Map<String, BookProgress>>,
              Map<String, BookProgress>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(bookProgress)
final bookProgressProvider = BookProgressFamily._();

final class BookProgressProvider
    extends $FunctionalProvider<BookProgress, BookProgress, BookProgress>
    with $Provider<BookProgress> {
  BookProgressProvider._({
    required BookProgressFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'bookProgressProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$bookProgressHash();

  @override
  String toString() {
    return r'bookProgressProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<BookProgress> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BookProgress create(Ref ref) {
    final argument = this.argument as String;
    return bookProgress(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BookProgress value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BookProgress>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BookProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bookProgressHash() => r'c024721b4efca07b8f79e08950cc672ef56ceb80';

final class BookProgressFamily extends $Family
    with $FunctionalFamilyOverride<BookProgress, String> {
  BookProgressFamily._()
    : super(
        retry: null,
        name: r'bookProgressProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BookProgressProvider call(String bookId) =>
      BookProgressProvider._(argument: bookId, from: this);

  @override
  String toString() => r'bookProgressProvider';
}
