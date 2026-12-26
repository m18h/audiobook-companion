// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'companion_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(companionRepository)
final companionRepositoryProvider = CompanionRepositoryProvider._();

final class CompanionRepositoryProvider
    extends
        $FunctionalProvider<
          CompanionRepository,
          CompanionRepository,
          CompanionRepository
        >
    with $Provider<CompanionRepository> {
  CompanionRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'companionRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$companionRepositoryHash();

  @$internal
  @override
  $ProviderElement<CompanionRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CompanionRepository create(Ref ref) {
    return companionRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CompanionRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CompanionRepository>(value),
    );
  }
}

String _$companionRepositoryHash() =>
    r'e37635dcd3381de2835a9b6441a5c3fb8e8dc2fd';

/// Real books: entities streamed from Drift and mapped to the domain model.

@ProviderFor(dbEntities)
final dbEntitiesProvider = DbEntitiesFamily._();

/// Real books: entities streamed from Drift and mapped to the domain model.

final class DbEntitiesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<StoryEntity>>,
          List<StoryEntity>,
          Stream<List<StoryEntity>>
        >
    with
        $FutureModifier<List<StoryEntity>>,
        $StreamProvider<List<StoryEntity>> {
  /// Real books: entities streamed from Drift and mapped to the domain model.
  DbEntitiesProvider._({
    required DbEntitiesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'dbEntitiesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$dbEntitiesHash();

  @override
  String toString() {
    return r'dbEntitiesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<StoryEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<StoryEntity>> create(Ref ref) {
    final argument = this.argument as String;
    return dbEntities(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DbEntitiesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$dbEntitiesHash() => r'6b519324ecdc9829cf15eaedf1f60aa49a11e641';

/// Real books: entities streamed from Drift and mapped to the domain model.

final class DbEntitiesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<StoryEntity>>, String> {
  DbEntitiesFamily._()
    : super(
        retry: null,
        name: r'dbEntitiesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Real books: entities streamed from Drift and mapped to the domain model.

  DbEntitiesProvider call(String bookId) =>
      DbEntitiesProvider._(argument: bookId, from: this);

  @override
  String toString() => r'dbEntitiesProvider';
}

/// See [revealedChapterIdx].

@ProviderFor(revealedChapter)
final revealedChapterProvider = RevealedChapterFamily._();

/// See [revealedChapterIdx].

final class RevealedChapterProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// See [revealedChapterIdx].
  RevealedChapterProvider._({
    required RevealedChapterFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'revealedChapterProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$revealedChapterHash();

  @override
  String toString() {
    return r'revealedChapterProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    final argument = this.argument as String;
    return revealedChapter(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RevealedChapterProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$revealedChapterHash() => r'b5f74bcf315ae07d43bf62a7faf91dec3e9a27c0';

/// See [revealedChapterIdx].

final class RevealedChapterFamily extends $Family
    with $FunctionalFamilyOverride<int, String> {
  RevealedChapterFamily._()
    : super(
        retry: null,
        name: r'revealedChapterProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// See [revealedChapterIdx].

  RevealedChapterProvider call(String bookId) =>
      RevealedChapterProvider._(argument: bookId, from: this);

  @override
  String toString() => r'revealedChapterProvider';
}

@ProviderFor(gatedEntities)
final gatedEntitiesProvider = GatedEntitiesFamily._();

final class GatedEntitiesProvider
    extends
        $FunctionalProvider<
          List<GatedEntity>,
          List<GatedEntity>,
          List<GatedEntity>
        >
    with $Provider<List<GatedEntity>> {
  GatedEntitiesProvider._({
    required GatedEntitiesFamily super.from,
    required (String, EntityKind) super.argument,
  }) : super(
         retry: null,
         name: r'gatedEntitiesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$gatedEntitiesHash();

  @override
  String toString() {
    return r'gatedEntitiesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<List<GatedEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<GatedEntity> create(Ref ref) {
    final argument = this.argument as (String, EntityKind);
    return gatedEntities(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<GatedEntity> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<GatedEntity>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GatedEntitiesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$gatedEntitiesHash() => r'a15513d17be6c20348099df27c52e9a9b91f6373';

final class GatedEntitiesFamily extends $Family
    with $FunctionalFamilyOverride<List<GatedEntity>, (String, EntityKind)> {
  GatedEntitiesFamily._()
    : super(
        retry: null,
        name: r'gatedEntitiesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GatedEntitiesProvider call(String bookId, EntityKind kind) =>
      GatedEntitiesProvider._(argument: (bookId, kind), from: this);

  @override
  String toString() => r'gatedEntitiesProvider';
}

@ProviderFor(gatedChapters)
final gatedChaptersProvider = GatedChaptersFamily._();

final class GatedChaptersProvider
    extends
        $FunctionalProvider<
          List<GatedChapter>,
          List<GatedChapter>,
          List<GatedChapter>
        >
    with $Provider<List<GatedChapter>> {
  GatedChaptersProvider._({
    required GatedChaptersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'gatedChaptersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$gatedChaptersHash();

  @override
  String toString() {
    return r'gatedChaptersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<GatedChapter>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<GatedChapter> create(Ref ref) {
    final argument = this.argument as String;
    return gatedChapters(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<GatedChapter> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<GatedChapter>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GatedChaptersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$gatedChaptersHash() => r'fde944341f45c9e558af6029fd7826e3636a4c72';

final class GatedChaptersFamily extends $Family
    with $FunctionalFamilyOverride<List<GatedChapter>, String> {
  GatedChaptersFamily._()
    : super(
        retry: null,
        name: r'gatedChaptersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GatedChaptersProvider call(String bookId) =>
      GatedChaptersProvider._(argument: bookId, from: this);

  @override
  String toString() => r'gatedChaptersProvider';
}

@ProviderFor(entityDetail)
final entityDetailProvider = EntityDetailFamily._();

final class EntityDetailProvider
    extends
        $FunctionalProvider<UnlockedEntity?, UnlockedEntity?, UnlockedEntity?>
    with $Provider<UnlockedEntity?> {
  EntityDetailProvider._({
    required EntityDetailFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'entityDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$entityDetailHash();

  @override
  String toString() {
    return r'entityDetailProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<UnlockedEntity?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UnlockedEntity? create(Ref ref) {
    final argument = this.argument as (String, String);
    return entityDetail(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UnlockedEntity? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UnlockedEntity?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is EntityDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$entityDetailHash() => r'bede642e97ca1c6c3c874e509a142bb7d432a9c0';

final class EntityDetailFamily extends $Family
    with $FunctionalFamilyOverride<UnlockedEntity?, (String, String)> {
  EntityDetailFamily._()
    : super(
        retry: null,
        name: r'entityDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  EntityDetailProvider call(String bookId, String entityId) =>
      EntityDetailProvider._(argument: (bookId, entityId), from: this);

  @override
  String toString() => r'entityDetailProvider';
}

/// What hearing from [fromMs] to [toMs] for the first time opens, as toasts.

@ProviderFor(unlocksBetween)
final unlocksBetweenProvider = UnlocksBetweenFamily._();

/// What hearing from [fromMs] to [toMs] for the first time opens, as toasts.

final class UnlocksBetweenProvider
    extends $FunctionalProvider<List<String>, List<String>, List<String>>
    with $Provider<List<String>> {
  /// What hearing from [fromMs] to [toMs] for the first time opens, as toasts.
  UnlocksBetweenProvider._({
    required UnlocksBetweenFamily super.from,
    required (String, int, int) super.argument,
  }) : super(
         retry: null,
         name: r'unlocksBetweenProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$unlocksBetweenHash();

  @override
  String toString() {
    return r'unlocksBetweenProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<List<String>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<String> create(Ref ref) {
    final argument = this.argument as (String, int, int);
    return unlocksBetween(ref, argument.$1, argument.$2, argument.$3);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is UnlocksBetweenProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$unlocksBetweenHash() => r'3bec8ca9364836b819773fdcb0bd25d605a3bc3a';

/// What hearing from [fromMs] to [toMs] for the first time opens, as toasts.

final class UnlocksBetweenFamily extends $Family
    with $FunctionalFamilyOverride<List<String>, (String, int, int)> {
  UnlocksBetweenFamily._()
    : super(
        retry: null,
        name: r'unlocksBetweenProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What hearing from [fromMs] to [toMs] for the first time opens, as toasts.

  UnlocksBetweenProvider call(String bookId, int fromMs, int toMs) =>
      UnlocksBetweenProvider._(argument: (bookId, fromMs, toMs), from: this);

  @override
  String toString() => r'unlocksBetweenProvider';
}

@ProviderFor(inScene)
final inSceneProvider = InSceneFamily._();

final class InSceneProvider
    extends
        $FunctionalProvider<
          List<UnlockedEntity>,
          List<UnlockedEntity>,
          List<UnlockedEntity>
        >
    with $Provider<List<UnlockedEntity>> {
  InSceneProvider._({
    required InSceneFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'inSceneProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$inSceneHash();

  @override
  String toString() {
    return r'inSceneProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<UnlockedEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<UnlockedEntity> create(Ref ref) {
    final argument = this.argument as String;
    return inScene(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<UnlockedEntity> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<UnlockedEntity>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is InSceneProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$inSceneHash() => r'c49ee0d0a9bb4a115aa8cee95073d9bbf83f5a39';

final class InSceneFamily extends $Family
    with $FunctionalFamilyOverride<List<UnlockedEntity>, String> {
  InSceneFamily._()
    : super(
        retry: null,
        name: r'inSceneProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  InSceneProvider call(String bookId) =>
      InSceneProvider._(argument: bookId, from: this);

  @override
  String toString() => r'inSceneProvider';
}

/// Chapter containing the current position — mock and real books alike.

@ProviderFor(chapterAtPosition)
final chapterAtPositionProvider = ChapterAtPositionFamily._();

/// Chapter containing the current position — mock and real books alike.

final class ChapterAtPositionProvider
    extends $FunctionalProvider<Chapter?, Chapter?, Chapter?>
    with $Provider<Chapter?> {
  /// Chapter containing the current position — mock and real books alike.
  ChapterAtPositionProvider._({
    required ChapterAtPositionFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chapterAtPositionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterAtPositionHash();

  @override
  String toString() {
    return r'chapterAtPositionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Chapter?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Chapter? create(Ref ref) {
    final argument = this.argument as String;
    return chapterAtPosition(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Chapter? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Chapter?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterAtPositionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterAtPositionHash() => r'76b94f43e9f72a2ab519625e9978dc9eef02c691';

/// Chapter containing the current position — mock and real books alike.

final class ChapterAtPositionFamily extends $Family
    with $FunctionalFamilyOverride<Chapter?, String> {
  ChapterAtPositionFamily._()
    : super(
        retry: null,
        name: r'chapterAtPositionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Chapter containing the current position — mock and real books alike.

  ChapterAtPositionProvider call(String bookId) =>
      ChapterAtPositionProvider._(argument: bookId, from: this);

  @override
  String toString() => r'chapterAtPositionProvider';
}
