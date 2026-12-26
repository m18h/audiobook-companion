// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transcript_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(transcriptRepository)
final transcriptRepositoryProvider = TranscriptRepositoryProvider._();

final class TranscriptRepositoryProvider
    extends
        $FunctionalProvider<
          TranscriptRepository,
          TranscriptRepository,
          TranscriptRepository
        >
    with $Provider<TranscriptRepository> {
  TranscriptRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'transcriptRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transcriptRepositoryHash();

  @$internal
  @override
  $ProviderElement<TranscriptRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TranscriptRepository create(Ref ref) {
    return transcriptRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TranscriptRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TranscriptRepository>(value),
    );
  }
}

String _$transcriptRepositoryHash() =>
    r'4b52be09caee8257641202e990f6b80445313144';

@ProviderFor(chapterSegments)
final chapterSegmentsProvider = ChapterSegmentsFamily._();

final class ChapterSegmentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TranscriptSegment>>,
          List<TranscriptSegment>,
          FutureOr<List<TranscriptSegment>>
        >
    with
        $FutureModifier<List<TranscriptSegment>>,
        $FutureProvider<List<TranscriptSegment>> {
  ChapterSegmentsProvider._({
    required ChapterSegmentsFamily super.from,
    required (String, int) super.argument,
  }) : super(
         retry: null,
         name: r'chapterSegmentsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterSegmentsHash();

  @override
  String toString() {
    return r'chapterSegmentsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<TranscriptSegment>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<TranscriptSegment>> create(Ref ref) {
    final argument = this.argument as (String, int);
    return chapterSegments(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterSegmentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterSegmentsHash() => r'5999d6d567622545bafc0a9b9d0629ca80914cd7';

final class ChapterSegmentsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<TranscriptSegment>>,
          (String, int)
        > {
  ChapterSegmentsFamily._()
    : super(
        retry: null,
        name: r'chapterSegmentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChapterSegmentsProvider call(String bookId, int chapterIdx) =>
      ChapterSegmentsProvider._(argument: (bookId, chapterIdx), from: this);

  @override
  String toString() => r'chapterSegmentsProvider';
}

/// [lines] transcript lines around what is playing, the current one
/// included. With spoiler protection on, lines not heard yet stay out.

@ProviderFor(liveTranscript)
final liveTranscriptProvider = LiveTranscriptFamily._();

/// [lines] transcript lines around what is playing, the current one
/// included. With spoiler protection on, lines not heard yet stay out.

final class LiveTranscriptProvider
    extends
        $FunctionalProvider<
          List<TranscriptSegment>,
          List<TranscriptSegment>,
          List<TranscriptSegment>
        >
    with $Provider<List<TranscriptSegment>> {
  /// [lines] transcript lines around what is playing, the current one
  /// included. With spoiler protection on, lines not heard yet stay out.
  LiveTranscriptProvider._({
    required LiveTranscriptFamily super.from,
    required (String, int) super.argument,
  }) : super(
         retry: null,
         name: r'liveTranscriptProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveTranscriptHash();

  @override
  String toString() {
    return r'liveTranscriptProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<List<TranscriptSegment>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<TranscriptSegment> create(Ref ref) {
    final argument = this.argument as (String, int);
    return liveTranscript(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TranscriptSegment> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TranscriptSegment>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LiveTranscriptProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveTranscriptHash() => r'1b29e08530be5324478e8fe11e298b2b6eee3b64';

/// [lines] transcript lines around what is playing, the current one
/// included. With spoiler protection on, lines not heard yet stay out.

final class LiveTranscriptFamily extends $Family
    with $FunctionalFamilyOverride<List<TranscriptSegment>, (String, int)> {
  LiveTranscriptFamily._()
    : super(
        retry: null,
        name: r'liveTranscriptProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// [lines] transcript lines around what is playing, the current one
  /// included. With spoiler protection on, lines not heard yet stay out.

  LiveTranscriptProvider call(String bookId, int lines) =>
      LiveTranscriptProvider._(argument: (bookId, lines), from: this);

  @override
  String toString() => r'liveTranscriptProvider';
}

/// The line being spoken.

@ProviderFor(currentLine)
final currentLineProvider = CurrentLineFamily._();

/// The line being spoken.

final class CurrentLineProvider
    extends
        $FunctionalProvider<
          TranscriptSegment?,
          TranscriptSegment?,
          TranscriptSegment?
        >
    with $Provider<TranscriptSegment?> {
  /// The line being spoken.
  CurrentLineProvider._({
    required CurrentLineFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'currentLineProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$currentLineHash();

  @override
  String toString() {
    return r'currentLineProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<TranscriptSegment?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TranscriptSegment? create(Ref ref) {
    final argument = this.argument as String;
    return currentLine(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TranscriptSegment? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TranscriptSegment?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CurrentLineProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$currentLineHash() => r'762f04628e72b0d4e5448c6f418629f690b2e88e';

/// The line being spoken.

final class CurrentLineFamily extends $Family
    with $FunctionalFamilyOverride<TranscriptSegment?, String> {
  CurrentLineFamily._()
    : super(
        retry: null,
        name: r'currentLineProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The line being spoken.

  CurrentLineProvider call(String bookId) =>
      CurrentLineProvider._(argument: bookId, from: this);

  @override
  String toString() => r'currentLineProvider';
}
