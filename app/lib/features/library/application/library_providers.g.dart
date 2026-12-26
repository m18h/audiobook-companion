// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(bookRepository)
final bookRepositoryProvider = BookRepositoryProvider._();

final class BookRepositoryProvider
    extends $FunctionalProvider<BookRepository, BookRepository, BookRepository>
    with $Provider<BookRepository> {
  BookRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bookRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bookRepositoryHash();

  @$internal
  @override
  $ProviderElement<BookRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BookRepository create(Ref ref) {
    return bookRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BookRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BookRepository>(value),
    );
  }
}

String _$bookRepositoryHash() => r'd3a8052fdbd59e2adbed07d1ceda3e128a9203b6';

/// Syncs the ABS library listing into the local cache. State is the
/// "syncing" flag (drives pull-to-refresh / future UI).

@ProviderFor(LibrarySync)
final librarySyncProvider = LibrarySyncProvider._();

/// Syncs the ABS library listing into the local cache. State is the
/// "syncing" flag (drives pull-to-refresh / future UI).
final class LibrarySyncProvider extends $NotifierProvider<LibrarySync, bool> {
  /// Syncs the ABS library listing into the local cache. State is the
  /// "syncing" flag (drives pull-to-refresh / future UI).
  LibrarySyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'librarySyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$librarySyncHash();

  @$internal
  @override
  LibrarySync create() => LibrarySync();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$librarySyncHash() => r'38b672df8b680f8a6ebac791e7db547d7eba1810';

/// Syncs the ABS library listing into the local cache. State is the
/// "syncing" flag (drives pull-to-refresh / future UI).

abstract class _$LibrarySync extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Local-first library: cached rows paint immediately, a once-per-session
/// background sync (or pull-to-refresh) reconciles against ABS. First-ever
/// load blocks on the sync so the UI shows a spinner, not an empty shelf.

@ProviderFor(allBooks)
final allBooksProvider = AllBooksProvider._();

/// Local-first library: cached rows paint immediately, a once-per-session
/// background sync (or pull-to-refresh) reconciles against ABS. First-ever
/// load blocks on the sync so the UI shows a spinner, not an empty shelf.

final class AllBooksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Book>>,
          List<Book>,
          Stream<List<Book>>
        >
    with $FutureModifier<List<Book>>, $StreamProvider<List<Book>> {
  /// Local-first library: cached rows paint immediately, a once-per-session
  /// background sync (or pull-to-refresh) reconciles against ABS. First-ever
  /// load blocks on the sync so the UI shows a spinner, not an empty shelf.
  AllBooksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allBooksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allBooksHash();

  @$internal
  @override
  $StreamProviderElement<List<Book>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Book>> create(Ref ref) {
    return allBooks(ref);
  }
}

String _$allBooksHash() => r'b59575f22189ae8bd3238e75bc91db5d04686032';

@ProviderFor(bookById)
final bookByIdProvider = BookByIdFamily._();

final class BookByIdProvider
    extends $FunctionalProvider<AsyncValue<Book?>, Book?, FutureOr<Book?>>
    with $FutureModifier<Book?>, $FutureProvider<Book?> {
  BookByIdProvider._({
    required BookByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'bookByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$bookByIdHash();

  @override
  String toString() {
    return r'bookByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Book?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Book?> create(Ref ref) {
    final argument = this.argument as String;
    return bookById(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BookByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bookByIdHash() => r'4a81d672d1ba36fb0a73c4a0d48a186f4ed24e52';

final class BookByIdFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Book?>, String> {
  BookByIdFamily._()
    : super(
        retry: null,
        name: r'bookByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BookByIdProvider call(String id) =>
      BookByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'bookByIdProvider';
}

@ProviderFor(dbChapters)
final dbChaptersProvider = DbChaptersFamily._();

final class DbChaptersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Chapter>>,
          List<Chapter>,
          Stream<List<Chapter>>
        >
    with $FutureModifier<List<Chapter>>, $StreamProvider<List<Chapter>> {
  DbChaptersProvider._({
    required DbChaptersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'dbChaptersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$dbChaptersHash();

  @override
  String toString() {
    return r'dbChaptersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Chapter>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Chapter>> create(Ref ref) {
    final argument = this.argument as String;
    return dbChapters(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DbChaptersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$dbChaptersHash() => r'6cfa406a22058858a7d3e7fe936b22f00a3a7f9c';

final class DbChaptersFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Chapter>>, String> {
  DbChaptersFamily._()
    : super(
        retry: null,
        name: r'dbChaptersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DbChaptersProvider call(String bookId) =>
      DbChaptersProvider._(argument: bookId, from: this);

  @override
  String toString() => r'dbChaptersProvider';
}

/// Real books read chapters DB-first (processed rows carry Gemini summaries
/// and update live); ABS metadata is the fallback before processing, and what
/// it said last time when it can't be reached.

@ProviderFor(chaptersOf)
final chaptersOfProvider = ChaptersOfFamily._();

/// Real books read chapters DB-first (processed rows carry Gemini summaries
/// and update live); ABS metadata is the fallback before processing, and what
/// it said last time when it can't be reached.

final class ChaptersOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Chapter>>,
          List<Chapter>,
          FutureOr<List<Chapter>>
        >
    with $FutureModifier<List<Chapter>>, $FutureProvider<List<Chapter>> {
  /// Real books read chapters DB-first (processed rows carry Gemini summaries
  /// and update live); ABS metadata is the fallback before processing, and what
  /// it said last time when it can't be reached.
  ChaptersOfProvider._({
    required ChaptersOfFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chaptersOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chaptersOfHash();

  @override
  String toString() {
    return r'chaptersOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Chapter>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Chapter>> create(Ref ref) {
    final argument = this.argument as String;
    return chaptersOf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChaptersOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chaptersOfHash() => r'575b9c96cfa205d178dc611f9533bcfa74cc7b03';

/// Real books read chapters DB-first (processed rows carry Gemini summaries
/// and update live); ABS metadata is the fallback before processing, and what
/// it said last time when it can't be reached.

final class ChaptersOfFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Chapter>>, String> {
  ChaptersOfFamily._()
    : super(
        retry: null,
        name: r'chaptersOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Real books read chapters DB-first (processed rows carry Gemini summaries
  /// and update live); ABS metadata is the fallback before processing, and what
  /// it said last time when it can't be reached.

  ChaptersOfProvider call(String bookId) =>
      ChaptersOfProvider._(argument: bookId, from: this);

  @override
  String toString() => r'chaptersOfProvider';
}
