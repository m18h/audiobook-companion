import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/db_provider.dart';
import '../../../core/utils/mock_flags.dart';
import '../../library/application/library_providers.dart';
import '../../library/domain/book.dart';
import '../../player/application/progress_controller.dart';
import '../../settings/application/settings_controller.dart';
import '../data/mock_companion_repository.dart';
import '../domain/companion_repository.dart';
import '../domain/story_entity.dart';

part 'companion_providers.g.dart';

@Riverpod(keepAlive: true)
CompanionRepository companionRepository(Ref ref) => MockCompanionRepository();

/// Real books: entities streamed from Drift and mapped to the domain model.
@riverpod
Stream<List<StoryEntity>> dbEntities(Ref ref, String bookId) {
  final db = ref.watch(appDatabaseProvider);
  return db.watchEntities(bookId).asyncMap((rows) async {
    final versions = await db.versionsForBook(bookId);
    final byEntity = <String, List<EntityVersion>>{};
    for (final v in versions) {
      byEntity.putIfAbsent(v.entityId, () => []).add(EntityVersion(
            asOfChapter: v.asOfChapter,
            descriptor: v.descriptor,
            description: v.description,
          ));
    }
    return [
      for (final r in rows)
        StoryEntity(
          id: r.id,
          bookId: r.bookId,
          kind: r.kind == 'place' ? EntityKind.place : EntityKind.character,
          name: r.name,
          role: r.role,
          firstHeardMs: r.firstHeardMs,
          firstChapterIdx: r.firstChapterIdx,
          chapterIdxs:
              (jsonDecode(r.chapterIdxsJson) as List).cast<int>(),
          versions: byEntity[r.id] ?? const [],
        ),
    ];
  });
}

(int, bool) _gateInputs(Ref ref, String bookId) {
  final progress = ref.watch(bookProgressProvider(bookId));
  final spoilers =
      ref.watch(settingsControllerProvider.select((s) => s.spoilerProtection));
  return (progress.furthestMs, spoilers);
}

/// See [revealedChapterIdx].
@riverpod
int revealedChapter(Ref ref, String bookId) {
  final (furthestMs, spoilers) = _gateInputs(ref, bookId);
  return revealedChapterIdx(
    ref.watch(chaptersOfProvider(bookId)).value ?? const [],
    furthestMs: furthestMs,
    spoilerProtection: spoilers,
  );
}

@riverpod
List<GatedEntity> gatedEntities(Ref ref, String bookId, EntityKind kind) {
  final (furthestMs, spoilers) = _gateInputs(ref, bookId);
  if (mockSignedIn) {
    return ref.watch(companionRepositoryProvider).entities(
          bookId,
          kind: kind,
          furthestMs: furthestMs,
          spoilerProtection: spoilers,
        );
  }
  final entities = ref.watch(dbEntitiesProvider(bookId)).value ?? const [];
  final chapters = ref.watch(chaptersOfProvider(bookId)).value ?? const [];
  return gateEntities(
    entities.where((e) => e.kind == kind).toList(),
    chapters: chapters,
    furthestMs: furthestMs,
    spoilerProtection: spoilers,
  );
}

@riverpod
List<GatedChapter> gatedChapters(Ref ref, String bookId) {
  final progress = ref.watch(bookProgressProvider(bookId));
  final spoilers =
      ref.watch(settingsControllerProvider.select((s) => s.spoilerProtection));
  final chapters = ref.watch(chaptersOfProvider(bookId)).value ?? const [];
  return gateChapters(
    chapters,
    furthestMs: progress.furthestMs,
    currentMs: progress.currentMs,
    spoilerProtection: spoilers,
  );
}

@riverpod
UnlockedEntity? entityDetail(Ref ref, String bookId, String entityId) {
  final (furthestMs, spoilers) = _gateInputs(ref, bookId);
  if (mockSignedIn) {
    return ref.watch(companionRepositoryProvider).entityDetail(
          bookId,
          entityId,
          furthestMs: furthestMs,
          spoilerProtection: spoilers,
        );
  }
  final entities = ref.watch(dbEntitiesProvider(bookId)).value ?? const [];
  final entity = entities.where((e) => e.id == entityId).firstOrNull;
  if (entity == null) return null;
  if (spoilers && entity.firstHeardMs > furthestMs) return null;
  final chapters = ref.watch(chaptersOfProvider(bookId)).value ?? const [];
  return unlockEntity(entity,
      chapters: chapters,
      furthestMs: furthestMs,
      spoilerProtection: spoilers);
}

/// What hearing from [fromMs] to [toMs] for the first time opens, as toasts.
@riverpod
List<String> unlocksBetween(Ref ref, String bookId, int fromMs, int toMs) {
  final chapters = ref.watch(chaptersOfProvider(bookId)).value ?? const [];
  final entities = ref.watch(dbEntitiesProvider(bookId)).value ?? const [];
  int revealed(int ms) =>
      revealedChapterIdx(chapters, furthestMs: ms, spoilerProtection: true);
  final before = revealed(fromMs), after = revealed(toMs);
  return [
    for (final c in chapters)
      if (c.idx > before && c.idx <= after && c.summary.isNotEmpty)
        'Picture and summary unlocked: ${c.title}',
    for (final e in entities)
      if (e.firstHeardMs > fromMs && e.firstHeardMs <= toMs)
        e.kind == EntityKind.character
            ? 'New character: ${e.name}'
            : 'New place: ${e.name}',
  ];
}

@riverpod
List<UnlockedEntity> inScene(Ref ref, String bookId) {
  final progress = ref.watch(bookProgressProvider(bookId));
  final (furthestMs, spoilers) = _gateInputs(ref, bookId);
  if (mockSignedIn) {
    return ref.watch(companionRepositoryProvider).inScene(
          bookId,
          positionMs: progress.currentMs,
          furthestMs: furthestMs,
          spoilerProtection: spoilers,
        );
  }
  final chapters = ref.watch(chaptersOfProvider(bookId)).value ?? const [];
  if (chapters.isEmpty) return const [];
  final chIdx = chapterIdxAt(chapters, progress.currentMs);
  final entities = ref.watch(dbEntitiesProvider(bookId)).value ?? const [];
  return entities
      .where((e) =>
          e.kind == EntityKind.character &&
          e.chapterIdxs.contains(chIdx) &&
          (!spoilers || e.firstHeardMs <= furthestMs))
      .map((e) => unlockEntity(e,
          chapters: chapters,
          furthestMs: furthestMs,
          spoilerProtection: spoilers))
      .toList(growable: false);
}

/// Chapter containing the current position — mock and real books alike.
@riverpod
Chapter? chapterAtPosition(Ref ref, String bookId) {
  final progress = ref.watch(bookProgressProvider(bookId));
  final chapters = ref.watch(chaptersOfProvider(bookId)).value;
  if (chapters == null || chapters.isEmpty) return null;
  for (final c in chapters) {
    if (progress.currentMs >= c.startMs && progress.currentMs < c.endMs) {
      return c;
    }
  }
  return chapters.last;
}
