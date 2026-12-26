import 'package:freezed_annotation/freezed_annotation.dart';

import '../../library/domain/book.dart';

part 'story_entity.freezed.dart';

enum EntityKind { character, place }

/// A description snapshot valid as of a chapter — bios evolve with the story
/// and the UI only ever shows the newest version the listener has reached.
@freezed
abstract class EntityVersion with _$EntityVersion {
  const factory EntityVersion({
    required int asOfChapter,
    required String descriptor,
    required String description,
  }) = _EntityVersion;
}

@freezed
abstract class StoryEntity with _$StoryEntity {
  const factory StoryEntity({
    required String id,
    required String bookId,
    required EntityKind kind,
    required String name,
    required String role,
    required int firstHeardMs,
    required int firstChapterIdx,
    required List<int> chapterIdxs,
    required List<EntityVersion> versions,
  }) = _StoryEntity;

  const StoryEntity._();

  /// Newest version the listener is allowed to see.
  EntityVersion? versionAsOf(int chapterIdx) {
    EntityVersion? best;
    for (final v in versions) {
      if (v.asOfChapter <= chapterIdx &&
          (best == null || v.asOfChapter > best.asOfChapter)) {
        best = v;
      }
    }
    return best;
  }
}

/// Spoiler-gated views. Sealed entries structurally cannot leak names or
/// descriptions — the type system enforces the spoiler invariant.
sealed class GatedEntity {
  const GatedEntity();
}

class UnlockedEntity extends GatedEntity {
  const UnlockedEntity({
    required this.entity,
    required this.visibleVersion,
    required this.unlockedChapterIdxs,
    required this.sealedAppearancesRemain,
  });

  final StoryEntity entity;
  final EntityVersion? visibleVersion;
  final List<int> unlockedChapterIdxs;
  final bool sealedAppearancesRemain;

  /// A description exists, but its chapter isn't finished yet.
  bool get descriptionSealed =>
      visibleVersion == null && entity.versions.isNotEmpty;
}

class SealedEntity extends GatedEntity {
  const SealedEntity({required this.kind, required this.firstChapterIdx});

  final EntityKind kind;

  /// The only fact a sealed card may show: "Meet in Ch. n."
  final int firstChapterIdx;
}

sealed class GatedChapter {
  const GatedChapter();
}

class UnlockedChapter extends GatedChapter {
  const UnlockedChapter({
    required this.chapter,
    required this.badge,
    this.summarySealed = false,
  });

  /// Its summary is blank while [summarySealed].
  final Chapter chapter;
  final ChapterBadge badge;

  /// A summary exists, but the chapter isn't finished yet.
  final bool summarySealed;
}

class SealedChapter extends GatedChapter {
  const SealedChapter({required this.idx, required this.unlocksAtMs});

  final int idx;
  final int unlocksAtMs;
}

enum ChapterBadge { now, finished, none }
