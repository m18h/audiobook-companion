import '../../library/domain/book.dart';
import 'story_entity.dart';

/// Pure entity gate — shared by the mock repo and the Drift-backed real
/// path so the spoiler invariant has exactly one implementation.
int chapterIdxAt(List<Chapter> chapters, int positionMs) {
  var idx = 0;
  for (final c in chapters) {
    if (positionMs >= c.startMs) idx = c.idx;
  }
  return idx;
}

/// Whether the listener has heard [c] to its end. Players rarely stop on the
/// exact millisecond, and the last chapter follows the app's "finished" rule
/// (under a minute left).
bool isChapterFinished(Chapter c, List<Chapter> chapters, int furthestMs) {
  final slackMs = c.idx == chapters.last.idx ? 60000 : 1000;
  return furthestMs >= c.startMs && furthestMs >= c.endMs - slackMs;
}

/// Newest chapter whose summary, art and descriptions may show (-1 = none
/// yet). They are made from the whole chapter, so they wait until it has
/// been heard to its end.
int revealedChapterIdx(
  List<Chapter> chapters, {
  required int furthestMs,
  required bool spoilerProtection,
}) {
  if (!spoilerProtection) return 1 << 30;
  var idx = -1;
  for (final c in chapters) {
    if (isChapterFinished(c, chapters, furthestMs)) idx = c.idx;
  }
  return idx;
}

UnlockedEntity unlockEntity(
  StoryEntity e, {
  required List<Chapter> chapters,
  required int furthestMs,
  required bool spoilerProtection,
}) {
  final visibleCh = spoilerProtection
      ? chapterIdxAt(chapters, furthestMs)
      : 1 << 30;
  final revealedCh = revealedChapterIdx(chapters,
      furthestMs: furthestMs, spoilerProtection: spoilerProtection);
  final unlockedIdxs =
      e.chapterIdxs.where((i) => i <= visibleCh).toList(growable: false);
  return UnlockedEntity(
    entity: e,
    visibleVersion: e.versionAsOf(revealedCh),
    unlockedChapterIdxs: unlockedIdxs,
    sealedAppearancesRemain: unlockedIdxs.length < e.chapterIdxs.length,
  );
}

List<GatedEntity> gateEntities(
  List<StoryEntity> entities, {
  required List<Chapter> chapters,
  required int furthestMs,
  required bool spoilerProtection,
}) {
  return entities
      .map<GatedEntity>(
        (e) => (!spoilerProtection || e.firstHeardMs <= furthestMs)
            ? unlockEntity(e,
                chapters: chapters,
                furthestMs: furthestMs,
                spoilerProtection: spoilerProtection)
            : SealedEntity(kind: e.kind, firstChapterIdx: e.firstChapterIdx),
      )
      .toList(growable: false);
}

/// Pure spoiler gate for chapter lists — shared by the mock companion repo
/// and the provider that gates real ABS chapters.
List<GatedChapter> gateChapters(
  List<Chapter> chapters, {
  required int furthestMs,
  required int currentMs,
  required bool spoilerProtection,
}) {
  final revealedCh = revealedChapterIdx(chapters,
      furthestMs: furthestMs, spoilerProtection: spoilerProtection);
  return chapters.map<GatedChapter>((c) {
    if (spoilerProtection && c.startMs > furthestMs) {
      return SealedChapter(idx: c.idx, unlocksAtMs: c.startMs);
    }
    final badge = currentMs >= c.startMs && currentMs < c.endMs
        ? ChapterBadge.now
        : currentMs >= c.endMs
            ? ChapterBadge.finished
            : ChapterBadge.none;
    final sealed = c.idx > revealedCh;
    return UnlockedChapter(
      chapter: sealed ? c.copyWith(summary: '') : c,
      badge: badge,
      summarySealed: sealed && c.summary.isNotEmpty,
    );
  }).toList(growable: false);
}

/// All companion reads go through this gate. The spoiler invariant
/// (`unlocked(t) = !spoilerProtection || t <= furthestMs`, where chapter
/// summaries, chapter art and descriptions count from the END of their
/// chapter) is enforced HERE, in the repository layer — widgets can only ever
/// receive gated views.
abstract class CompanionRepository {
  List<GatedEntity> entities(
    String bookId, {
    required EntityKind kind,
    required int furthestMs,
    required bool spoilerProtection,
  });

  List<GatedChapter> chapters(
    String bookId, {
    required int furthestMs,
    required int currentMs,
    required bool spoilerProtection,
  });

  /// Detail view for an entity; null while the entity is still sealed.
  UnlockedEntity? entityDetail(
    String bookId,
    String entityId, {
    required int furthestMs,
    required bool spoilerProtection,
  });

  /// Unlocked characters appearing in the chapter containing [positionMs].
  List<UnlockedEntity> inScene(
    String bookId, {
    required int positionMs,
    required int furthestMs,
    required bool spoilerProtection,
  });

  Chapter? chapterAt(String bookId, int positionMs);

  /// Toast labels for unlock boundaries crossed while playing from [fromMs]
  /// (exclusive) to [toMs] (inclusive) — e.g. "New character: Wren Halloway".
  /// Safe to surface: by definition the listener just heard them.
  List<String> unlockEventsBetween(String bookId, int fromMs, int toMs);
}
