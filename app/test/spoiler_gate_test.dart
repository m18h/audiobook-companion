import 'package:flutter_test/flutter_test.dart';

import 'package:audiobook_companion/features/entities/data/mock_companion_repository.dart';
import 'package:audiobook_companion/features/entities/domain/companion_repository.dart';
import 'package:audiobook_companion/features/entities/domain/story_entity.dart';
import 'package:audiobook_companion/features/library/data/mock_library.dart';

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

    test('a description waits for the end of the chapter it covers', () {
      UnlockedEntity ines(int furthestMs, {bool protect = true}) =>
          repo.entityDetail(bookId, 'ch-ines',
              furthestMs: furthestMs, spoilerProtection: protect)!;
      // Met in chapter 0, still inside it: known, but not described.
      final meeting = ines(chMs ~/ 2);
      expect(meeting.visibleVersion, isNull);
      expect(meeting.descriptionSealed, isTrue);
      expect(ines(chMs).visibleVersion!.asOfChapter, 0);
      // Inside chapter 5 the earlier description stays.
      expect(ines(6 * chMs - 5000).visibleVersion!.asOfChapter, 0);
      expect(ines(6 * chMs).visibleVersion!.asOfChapter, 5);
      // Without protection the newest shows from the start.
      expect(ines(0, protect: false).visibleVersion!.asOfChapter, 11);
    });

    test('a summary waits for the end of its chapter', () {
      List<UnlockedChapter> open(int furthestMs, {bool protect = true}) => repo
          .chapters(bookId,
              furthestMs: furthestMs,
              currentMs: furthestMs,
              spoilerProtection: protect)
          .whereType<UnlockedChapter>()
          .toList();
      final inside = open(chMs + chMs ~/ 2);
      expect(inside[0].chapter.summary, isNotEmpty);
      expect(inside[0].summarySealed, isFalse);
      // The gate itself withholds the text, not the widget.
      expect(inside[1].chapter.summary, isEmpty);
      expect(inside[1].summarySealed, isTrue);
      expect(open(2 * chMs)[1].chapter.summary, isNotEmpty);
      expect(open(0, protect: false).every((c) => !c.summarySealed), isTrue);
    });

    test('the last chapter counts as finished with under a minute left', () {
      final chapters = MockLibrary.chapters;
      final last = chapters.last;
      expect(isChapterFinished(last, chapters, last.endMs - 59000), isTrue);
      expect(isChapterFinished(last, chapters, last.endMs - 61000), isFalse);
      final first = chapters.first;
      expect(isChapterFinished(first, chapters, first.endMs - 59000), isFalse);
      // A very short last chapter still has to be reached.
      final short = last.copyWith(startMs: last.endMs - 10000);
      expect(isChapterFinished(short, [first, short], short.startMs - 1),
          isFalse);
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
