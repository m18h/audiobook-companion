// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pipeline_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Pipeline status per book — DB-backed for real books, mock dataset flag
/// in demo mode.

@ProviderFor(companionStatus)
final companionStatusProvider = CompanionStatusFamily._();

/// Pipeline status per book — DB-backed for real books, mock dataset flag
/// in demo mode.

final class CompanionStatusProvider
    extends
        $FunctionalProvider<CompanionStatus, CompanionStatus, CompanionStatus>
    with $Provider<CompanionStatus> {
  /// Pipeline status per book — DB-backed for real books, mock dataset flag
  /// in demo mode.
  CompanionStatusProvider._({
    required CompanionStatusFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'companionStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$companionStatusHash();

  @override
  String toString() {
    return r'companionStatusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<CompanionStatus> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CompanionStatus create(Ref ref) {
    final argument = this.argument as String;
    return companionStatus(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CompanionStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CompanionStatus>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CompanionStatusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$companionStatusHash() => r'dfa11ca8b8932f004ad0db3ccb01fb248ebddd14';

/// Pipeline status per book — DB-backed for real books, mock dataset flag
/// in demo mode.

final class CompanionStatusFamily extends $Family
    with $FunctionalFamilyOverride<CompanionStatus, String> {
  CompanionStatusFamily._()
    : super(
        retry: null,
        name: r'companionStatusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Pipeline status per book — DB-backed for real books, mock dataset flag
  /// in demo mode.

  CompanionStatusProvider call(String bookId) =>
      CompanionStatusProvider._(argument: bookId, from: this);

  @override
  String toString() => r'companionStatusProvider';
}

@ProviderFor(_companionRow)
final _companionRowProvider = _CompanionRowFamily._();

final class _CompanionRowProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, Stream<String?>>
    with $FutureModifier<String?>, $StreamProvider<String?> {
  _CompanionRowProvider._({
    required _CompanionRowFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'_companionRowProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$_companionRowHash();

  @override
  String toString() {
    return r'_companionRowProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<String?> create(Ref ref) {
    final argument = this.argument as String;
    return _companionRow(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is _CompanionRowProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$_companionRowHash() => r'014e650697e02dd2f57f692b846577096b65983d';

final class _CompanionRowFamily extends $Family
    with $FunctionalFamilyOverride<Stream<String?>, String> {
  _CompanionRowFamily._()
    : super(
        retry: null,
        name: r'_companionRowProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  _CompanionRowProvider call(String bookId) =>
      _CompanionRowProvider._(argument: bookId, from: this);

  @override
  String toString() => r'_companionRowProvider';
}

@ProviderFor(_bookJobs)
final _bookJobsProvider = _BookJobsFamily._();

final class _BookJobsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<JobInfo>>,
          List<JobInfo>,
          Stream<List<JobInfo>>
        >
    with $FutureModifier<List<JobInfo>>, $StreamProvider<List<JobInfo>> {
  _BookJobsProvider._({
    required _BookJobsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'_bookJobsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$_bookJobsHash();

  @override
  String toString() {
    return r'_bookJobsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<JobInfo>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<JobInfo>> create(Ref ref) {
    final argument = this.argument as String;
    return _bookJobs(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is _BookJobsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$_bookJobsHash() => r'5debdf213e722e789374f4606cd9096a1f7db94a';

final class _BookJobsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<JobInfo>>, String> {
  _BookJobsFamily._()
    : super(
        retry: null,
        name: r'_bookJobsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  _BookJobsProvider call(String bookId) =>
      _BookJobsProvider._(argument: bookId, from: this);

  @override
  String toString() => r'_bookJobsProvider';
}

/// done/total jobs — 0/0 when nothing enqueued.

@ProviderFor(bookJobProgress)
final bookJobProgressProvider = BookJobProgressFamily._();

/// done/total jobs — 0/0 when nothing enqueued.

final class BookJobProgressProvider
    extends $FunctionalProvider<JobProgress, JobProgress, JobProgress>
    with $Provider<JobProgress> {
  /// done/total jobs — 0/0 when nothing enqueued.
  BookJobProgressProvider._({
    required BookJobProgressFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'bookJobProgressProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$bookJobProgressHash();

  @override
  String toString() {
    return r'bookJobProgressProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<JobProgress> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  JobProgress create(Ref ref) {
    final argument = this.argument as String;
    return bookJobProgress(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(JobProgress value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<JobProgress>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BookJobProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bookJobProgressHash() => r'aa6f93d7533b7e334c509d7dad60f9a6567f3ad2';

/// done/total jobs — 0/0 when nothing enqueued.

final class BookJobProgressFamily extends $Family
    with $FunctionalFamilyOverride<JobProgress, String> {
  BookJobProgressFamily._()
    : super(
        retry: null,
        name: r'bookJobProgressProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// done/total jobs — 0/0 when nothing enqueued.

  BookJobProgressProvider call(String bookId) =>
      BookJobProgressProvider._(argument: bookId, from: this);

  @override
  String toString() => r'bookJobProgressProvider';
}

@ProviderFor(_allCompanionRows)
final _allCompanionRowsProvider = _AllCompanionRowsProvider._();

final class _AllCompanionRowsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CompanionInfo>>,
          List<CompanionInfo>,
          Stream<List<CompanionInfo>>
        >
    with
        $FutureModifier<List<CompanionInfo>>,
        $StreamProvider<List<CompanionInfo>> {
  _AllCompanionRowsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'_allCompanionRowsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_allCompanionRowsHash();

  @$internal
  @override
  $StreamProviderElement<List<CompanionInfo>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CompanionInfo>> create(Ref ref) {
    return _allCompanionRows(ref);
  }
}

String _$_allCompanionRowsHash() => r'63d18ca8961004188fd5b5267a51db7463dd1231';

@ProviderFor(_allJobs)
final _allJobsProvider = _AllJobsProvider._();

final class _AllJobsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<JobInfo>>,
          List<JobInfo>,
          Stream<List<JobInfo>>
        >
    with $FutureModifier<List<JobInfo>>, $StreamProvider<List<JobInfo>> {
  _AllJobsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'_allJobsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_allJobsHash();

  @$internal
  @override
  $StreamProviderElement<List<JobInfo>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<JobInfo>> create(Ref ref) {
    return _allJobs(ref);
  }
}

String _$_allJobsHash() => r'dcf9839bc4c818c135cc7755aac792c94cb17fd7';

@ProviderFor(realQueueView)
final realQueueViewProvider = RealQueueViewProvider._();

final class RealQueueViewProvider
    extends $FunctionalProvider<RealQueueView, RealQueueView, RealQueueView>
    with $Provider<RealQueueView> {
  RealQueueViewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'realQueueViewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$realQueueViewHash();

  @$internal
  @override
  $ProviderElement<RealQueueView> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RealQueueView create(Ref ref) {
    return realQueueView(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RealQueueView value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RealQueueView>(value),
    );
  }
}

String _$realQueueViewHash() => r'76c47bbbd29a42f29d7949675cd0475f42acc3a2';

@ProviderFor(gpuSupport)
final gpuSupportProvider = GpuSupportProvider._();

final class GpuSupportProvider
    extends
        $FunctionalProvider<
          AsyncValue<GpuSupport>,
          GpuSupport,
          FutureOr<GpuSupport>
        >
    with $FutureModifier<GpuSupport>, $FutureProvider<GpuSupport> {
  GpuSupportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gpuSupportProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gpuSupportHash();

  @$internal
  @override
  $FutureProviderElement<GpuSupport> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<GpuSupport> create(Ref ref) {
    return gpuSupport(ref);
  }
}

String _$gpuSupportHash() => r'ad1fe77c25854b6f4e4dd0f31310373914726ad2';

@ProviderFor(_excerptLines)
final _excerptLinesProvider = _ExcerptLinesFamily._();

final class _ExcerptLinesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ExcerptLine>>,
          List<ExcerptLine>,
          FutureOr<List<ExcerptLine>>
        >
    with
        $FutureModifier<List<ExcerptLine>>,
        $FutureProvider<List<ExcerptLine>> {
  _ExcerptLinesProvider._({
    required _ExcerptLinesFamily super.from,
    required (String, int) super.argument,
  }) : super(
         retry: null,
         name: r'_excerptLinesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$_excerptLinesHash();

  @override
  String toString() {
    return r'_excerptLinesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<ExcerptLine>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ExcerptLine>> create(Ref ref) {
    final argument = this.argument as (String, int);
    return _excerptLines(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is _ExcerptLinesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$_excerptLinesHash() => r'ea0c06692e30807e66c0b3703d50be2bcfb5e766';

final class _ExcerptLinesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ExcerptLine>>, (String, int)> {
  _ExcerptLinesFamily._()
    : super(
        retry: null,
        name: r'_excerptLinesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  _ExcerptLinesProvider call(String bookId, int chapterIdx) =>
      _ExcerptLinesProvider._(argument: (bookId, chapterIdx), from: this);

  @override
  String toString() => r'_excerptLinesProvider';
}

/// The lines of [_excerptLines] that were heard already.

@ProviderFor(chapterExcerpt)
final chapterExcerptProvider = ChapterExcerptFamily._();

/// The lines of [_excerptLines] that were heard already.

final class ChapterExcerptProvider
    extends
        $FunctionalProvider<
          List<ExcerptLine>,
          List<ExcerptLine>,
          List<ExcerptLine>
        >
    with $Provider<List<ExcerptLine>> {
  /// The lines of [_excerptLines] that were heard already.
  ChapterExcerptProvider._({
    required ChapterExcerptFamily super.from,
    required (String, int) super.argument,
  }) : super(
         retry: null,
         name: r'chapterExcerptProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterExcerptHash();

  @override
  String toString() {
    return r'chapterExcerptProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<List<ExcerptLine>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<ExcerptLine> create(Ref ref) {
    final argument = this.argument as (String, int);
    return chapterExcerpt(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ExcerptLine> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ExcerptLine>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterExcerptProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterExcerptHash() => r'e15504577e72a349290d0ffbbb6357cc20e4bd30';

/// The lines of [_excerptLines] that were heard already.

final class ChapterExcerptFamily extends $Family
    with $FunctionalFamilyOverride<List<ExcerptLine>, (String, int)> {
  ChapterExcerptFamily._()
    : super(
        retry: null,
        name: r'chapterExcerptProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The lines of [_excerptLines] that were heard already.

  ChapterExcerptProvider call(String bookId, int chapterIdx) =>
      ChapterExcerptProvider._(argument: (bookId, chapterIdx), from: this);

  @override
  String toString() => r'chapterExcerptProvider';
}
