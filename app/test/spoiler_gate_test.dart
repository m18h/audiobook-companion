import 'package:flutter_test/flutter_test.dart';

import 'package:diorama/features/entities/data/mock_companion_repository.dart';
import 'package:diorama/features/entities/domain/story_entity.dart';
import 'package:diorama/features/library/data/mock_library.dart';

void main() {
  final repo = MockCompanionRepository();
  const bookId = MockLibrary.saltCartographerId;
  const chMs = MockLibrary.chapterMs;

  group('spoiler gate', () {
    test('entities first heard after furthest position are sealed', () {
      final gated = repo.entities(
        bookId,
        kind: EntityKind.character,
        furthestMs: 0,
        spoilerProtection: true,
      );
      // Only Ines (first heard 30 s in... > 0) — at position 0 everyone is sealed.
      expect(gated.whereType<UnlockedEntity>(), isEmpty);
      // Sealed cards expose only the first-chapter index, never a name.
      expect(gated.whereType<SealedEntity>().length, gated.length);
    });

    test('crossing a first-heard timestamp unlocks the entity', () {
      final gated = repo.entities(
        bookId,
        kind: EntityKind.character,
        furthestMs: 31 * 1000, // past Ines's 30 s mark, before everyone else
        spoilerProtection: true,
      );
      final unlocked = gated.whereType<UnlockedEntity>().toList();
      expect(unlocked.length, 1);
      expect(unlocked.single.entity.name, 'Ines Varga');
    });

    test('spoiler protection off reveals everything', () {
      final gated = repo.entities(
        bookId,
        kind: EntityKind.character,
        furthestMs: 0,
        spoilerProtection: false,
      );
      expect(gated.whereType<SealedEntity>(), isEmpty);
    });

    test('sealed chapters expose only index and unlock time', () {
      final gated = repo.chapters(
        bookId,
        furthestMs: chMs + 1, // inside chapter 1
        currentMs: chMs + 1,
        spoilerProtection: true,
      );
      expect(gated.whereType<UnlockedChapter>().length, 2); // ch 0 and 1
      final sealed = gated.whereType<SealedChapter>().toList();
      expect(sealed.length, 22);
      expect(sealed.first.unlocksAtMs, 2 * chMs);
    });

    test('entityDetail returns null for sealed entities (deep-link safe)', () {
      expect(
        repo.entityDetail(bookId, 'ch-lorn',
            furthestMs: 0, spoilerProtection: true),
        isNull,
      );
      expect(
        repo.entityDetail(bookId, 'ch-ines',
            furthestMs: chMs, spoilerProtection: true),
        isNotNull,
      );
    });

    test('versioned descriptions never run ahead of the listener', () {
      // Ines has versions at chapters 0, 5, 11.
      final atCh2 = repo.entityDetail(bookId, 'ch-ines',
          furthestMs: 2 * chMs + 1, spoilerProtection: true);
      expect(atCh2!.visibleVersion!.asOfChapter, 0);

      final atCh6 = repo.entityDetail(bookId, 'ch-ines',
          furthestMs: 6 * chMs + 1, spoilerProtection: true);
      expect(atCh6!.visibleVersion!.asOfChapter, 5);

      final atCh12 = repo.entityDetail(bookId, 'ch-ines',
          furthestMs: 12 * chMs + 1, spoilerProtection: true);
      expect(atCh12!.visibleVersion!.asOfChapter, 11);
    });

    test('appears-in chips hide future chapters but flag that more exist', () {
      final detail = repo.entityDetail(bookId, 'ch-wren',
          furthestMs: 8 * chMs + 1, spoilerProtection: true);
      // Wren appears in [1,2,7,8,9,13,14]; listener is in chapter 8.
      expect(detail!.unlockedChapterIdxs, [1, 2, 7, 8]);
      expect(detail.sealedAppearancesRemain, isTrue);
    });

    test('unlock events fire exactly for the crossed window', () {
      final events =
          repo.unlockEventsBetween(bookId, chMs * 1 + 400 * 1000, chMs * 2);
      // Window covers Wren (ch1 + 412 s) and the chapter-2 boundary.
      expect(events, contains('New character: Wren Halloway'));
      expect(events, contains('Chapter unlocked: The Merganser Sails'));
      expect(events.any((e) => e.contains('Brack')), isFalse);
    });

    test('in-scene cast only includes unlocked characters of the chapter', () {
      // Chapter 8 (Lanternfall) cast includes the Gull King, first heard at
      // 1340 s into the chapter. Just before that he must not appear.
      final before = repo.inScene(bookId,
          positionMs: 8 * chMs + 1000,
          furthestMs: 8 * chMs + 1000,
          spoilerProtection: true);
      expect(before.any((u) => u.entity.id == 'ch-gull-king'), isFalse);

      final after = repo.inScene(bookId,
          positionMs: 8 * chMs + 1341 * 1000,
          furthestMs: 8 * chMs + 1341 * 1000,
          spoilerProtection: true);
      expect(after.any((u) => u.entity.id == 'ch-gull-king'), isTrue);
    });
  });
}
