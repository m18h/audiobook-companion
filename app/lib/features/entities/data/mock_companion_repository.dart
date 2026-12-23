import '../../library/domain/book.dart';
import '../domain/companion_repository.dart';
import '../domain/story_entity.dart';
import '../../library/data/mock_library.dart';

/// Companion data exists only for the mock book until the real pipeline
/// lands; chapters come straight from the mock dataset so this repository
/// stays synchronous (the spoiler gate is pure logic).
class MockCompanionRepository implements CompanionRepository {
  MockCompanionRepository();

  List<StoryEntity> _entitiesOf(String bookId, [EntityKind? kind]) =>
      MockLibrary.entities
          .where((e) => e.bookId == bookId && (kind == null || e.kind == kind))
          .toList();

  List<Chapter> _chaptersOf(String bookId) =>
      bookId == MockLibrary.saltCartographerId
          ? MockLibrary.chapters
          : const [];

  @override
  Chapter? chapterAt(String bookId, int positionMs) {
    final chapters = _chaptersOf(bookId);
    for (final c in chapters) {
      if (positionMs >= c.startMs && positionMs < c.endMs) return c;
    }
    return chapters.isEmpty ? null : chapters.last;
  }

  bool _unlocked(int t, int furthestMs, bool spoilers) =>
      !spoilers || t <= furthestMs;

  UnlockedEntity _unlock(StoryEntity e, int furthestMs, bool spoilers) {
    final furthestCh = chapterAt(e.bookId, furthestMs)?.idx ?? 0;
    final visibleCh = spoilers ? furthestCh : 1 << 30;
    final unlockedIdxs =
        e.chapterIdxs.where((i) => i <= visibleCh).toList(growable: false);
    return UnlockedEntity(
      entity: e,
      visibleVersion: e.versionAsOf(visibleCh),
      unlockedChapterIdxs: unlockedIdxs,
      sealedAppearancesRemain: unlockedIdxs.length < e.chapterIdxs.length,
    );
  }

  @override
  List<GatedEntity> entities(
    String bookId, {
    required EntityKind kind,
    required int furthestMs,
    required bool spoilerProtection,
  }) {
    return _entitiesOf(bookId, kind)
        .map<GatedEntity>(
          (e) => _unlocked(e.firstHeardMs, furthestMs, spoilerProtection)
              ? _unlock(e, furthestMs, spoilerProtection)
              : SealedEntity(kind: e.kind, firstChapterIdx: e.firstChapterIdx),
        )
        .toList(growable: false);
  }

  @override
  List<GatedChapter> chapters(
    String bookId, {
    required int furthestMs,
    required int currentMs,
    required bool spoilerProtection,
  }) =>
      gateChapters(
        _chaptersOf(bookId),
        furthestMs: furthestMs,
        currentMs: currentMs,
        spoilerProtection: spoilerProtection,
      );

  @override
  UnlockedEntity? entityDetail(
    String bookId,
    String entityId, {
    required int furthestMs,
    required bool spoilerProtection,
  }) {
    for (final e in _entitiesOf(bookId)) {
      if (e.id == entityId) {
        if (!_unlocked(e.firstHeardMs, furthestMs, spoilerProtection)) {
          return null;
        }
        return _unlock(e, furthestMs, spoilerProtection);
      }
    }
    return null;
  }

  @override
  List<String> unlockEventsBetween(String bookId, int fromMs, int toMs) {
    if (toMs <= fromMs) return const [];
    final events = <String>[];
    for (final c in _chaptersOf(bookId)) {
      if (c.startMs > fromMs && c.startMs <= toMs && c.idx > 0) {
        events.add('Chapter unlocked: ${c.title}');
      }
    }
    for (final e in _entitiesOf(bookId)) {
      if (e.firstHeardMs > fromMs && e.firstHeardMs <= toMs) {
        events.add(e.kind == EntityKind.character
            ? 'New character: ${e.name}'
            : 'New place: ${e.name}');
      }
    }
    return events;
  }

  @override
  List<UnlockedEntity> inScene(
    String bookId, {
    required int positionMs,
    required int furthestMs,
    required bool spoilerProtection,
  }) {
    final ch = chapterAt(bookId, positionMs);
    if (ch == null) return const [];
    return _entitiesOf(bookId, EntityKind.character)
        .where((e) =>
            e.chapterIdxs.contains(ch.idx) &&
            _unlocked(e.firstHeardMs, furthestMs, spoilerProtection))
        .map((e) => _unlock(e, furthestMs, spoilerProtection))
        .toList(growable: false);
  }
}
