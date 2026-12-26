import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:audiobook_companion/core/db/app_database.dart';
import 'package:audiobook_companion/features/ai/extraction_service.dart';
import 'package:audiobook_companion/features/ai/gemini_api.dart';

class _FakeGemini implements GeminiApi {
  _FakeGemini(this.responses);

  final List<Map<String, dynamic>> responses;
  int calls = 0;
  final prompts = <String>[];

  @override
  Future<bool> validateKey(String key) async => true;

  @override
  Future<Map<String, dynamic>> generateJson({
    required String prompt,
    required Map<String, dynamic> schema,
    String model = kGeminiModel,
    String? thinkingLevel,
  }) async {
    prompts.add(prompt);
    return responses[calls++];
  }

  @override
  Future<Map<String, dynamic>> generateJsonWithAudio({
    required String prompt,
    required List<int> audioBytes,
    required String mimeType,
    required Map<String, dynamic> schema,
  }) async =>
      throw UnimplementedError();

  @override
  Future<({List<int> bytes, String mimeType})> generateImage({
    required String prompt,
    required List<({List<int> bytes, String mimeType})> referenceImages,
    required String aspectRatio,
  }) async =>
      throw UnimplementedError();
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<void> seedChapter(int idx, int startMs, List<String> lines) async {
    await db.insertChapters([
      BookChaptersCompanion(
        bookId: const Value('b1'),
        idx: Value(idx),
        title: Value('Part ${idx + 1}'),
        startMs: Value(startMs),
        endMs: Value(startMs + lines.length * 10000),
      ),
    ]);
    await db.insertSegments([
      for (var i = 0; i < lines.length; i++)
        TranscriptSegmentsCompanion(
          bookId: const Value('b1'),
          chapterIdx: Value(idx),
          startMs: Value(startMs + i * 10000),
          endMs: Value(startMs + (i + 1) * 10000),
          content: Value(lines[i]),
        ),
    ]);
  }

  group('anchorQuote', () {
    test('finds a quote and returns the segment start', () async {
      await seedChapter(0, 0, [
        'In the court of Charlemagne there was a great feast.',
        'The knight Orlando sat at the high table.',
        'Wine was poured for every guest.',
      ]);
      final segments = await db.segmentsOfChapter('b1', 0);
      expect(anchorQuote(segments, 'the knight Orlando sat'), 10000);
      // Case/punctuation insensitive.
      expect(anchorQuote(segments, 'The Knight, Orlando — sat!'), 10000);
      // Not found → null.
      expect(anchorQuote(segments, 'completely absent words here'), isNull);
    });

    test('an entity without a usable quote is never placed too early',
        () async {
      await seedChapter(0, 5000, [
        'He was a fine dancer, they said.',
        'That was when Dancer’s men came in.',
        'Everyone left.',
      ]);
      final segments = await db.segmentsOfChapter('b1', 0);
      // A quote that matches wins.
      expect(firstHeardMs(segments, 'everyone left', 'Dancer'), 25000);
      // Otherwise the name: whole, and not the ordinary word.
      expect(firstHeardMs(segments, '', 'Dancer'), 15000);
      expect(firstHeardMs(segments, 'not in there', 'Dancer'), 15000);
      expect(firstHeardMs(segments, '', 'Dan'), 25000);
      // Unplaceable: end of the chapter, never its start.
      expect(firstHeardMs(segments, 'not in there', 'Octavia'), 25000);
    });
  });

  group('ExtractionService', () {
    test('new entities are created with anchored timestamps + summary',
        () async {
      await seedChapter(0, 0, [
        'In the court of Charlemagne there was a great feast.',
        'The knight Orlando sat at the high table.',
        'Angelica arrived from distant Cathay.',
      ]);
      final gemini = _FakeGemini([
        {
          'chapter_summary': 'A feast is held at court.',
          'mentions': [
            {
              'is_new': true,
              'surface_name': 'Orlando',
              'kind': 'character',
              'role': 'knight of Charlemagne',
              'first_mention_quote': 'The knight Orlando sat at the high table',
              'descriptor': 'A famed knight',
              'description_as_of_now': 'Orlando is a knight at the feast.',
            },
            {
              'is_new': true,
              'surface_name': 'Cathay',
              'kind': 'place',
              'role': 'distant kingdom',
              'first_mention_quote': 'arrived from distant Cathay',
              'descriptor': 'A far-off land',
              'description_as_of_now': 'Angelica’s homeland.',
            },
          ],
        }
      ]);
      await ExtractionService(db, gemini).extractChapter('b1', 0);

      final entities = await db.entitiesOf('b1');
      expect(entities.length, 2);
      final orlando = entities.firstWhere((e) => e.name == 'Orlando');
      expect(orlando.kind, 'character');
      expect(orlando.firstHeardMs, 10000); // anchored to segment 2
      expect(orlando.firstChapterIdx, 0);
      final cathay = entities.firstWhere((e) => e.name == 'Cathay');
      expect(cathay.kind, 'place');
      expect(cathay.firstHeardMs, 20000);

      final chapters = await db.chaptersOf('b1');
      expect(chapters.first.summary, 'A feast is held at court.');
      expect((await db.versionsOf(orlando.id)).single.asOfChapter, 0);
    });

    test('registry merge adds aliases/chapters and versions, keeps anchor',
        () async {
      await seedChapter(0, 0, ['The knight Orlando sat at the table.']);
      await seedChapter(1, 100000, ['Count Orlando rode out at dawn.']);
      final gemini = _FakeGemini([
        {
          'chapter_summary': 's1',
          'mentions': [
            {
              'is_new': true,
              'surface_name': 'Orlando',
              'kind': 'character',
              'role': 'knight',
              'first_mention_quote': 'The knight Orlando sat',
              'descriptor': 'd',
              'description_as_of_now': 'v0',
            }
          ],
        },
        {
          'chapter_summary': 's2',
          'mentions': [
            {
              'is_new': false,
              'registry_id': 'WILL_BE_SET',
              'surface_name': 'Count Orlando',
              'kind': 'character',
              'role': 'count and knight',
              'first_mention_quote': 'Count Orlando rode out',
              'descriptor': 'd2',
              'description_as_of_now': 'v1',
            }
          ],
        },
      ]);
      final service = ExtractionService(db, gemini);
      await service.extractChapter('b1', 0);
      final id = (await db.entitiesOf('b1')).single.id;
      gemini.responses[1]['mentions'][0]['registry_id'] = id;
      await service.extractChapter('b1', 1);

      final entity = (await db.entitiesOf('b1')).single;
      expect(entity.name, 'Orlando'); // canonical name kept
      expect(jsonDecode(entity.aliasesJson), ['Count Orlando']);
      expect(jsonDecode(entity.chapterIdxsJson), [0, 1]);
      expect(entity.firstHeardMs, 0); // first anchor preserved
      expect(entity.role, 'knight'); // shown ungated: stays the introduction
      final versions = await db.versionsOf(entity.id);
      expect(versions.map((v) => v.asOfChapter).toSet(), {0, 1});
      // The second call's registry prompt contained the known entity.
      expect(gemini.prompts[1], contains('Orlando'));
    });

    test('unknown registry_id falls back to name-dedupe, not duplication',
        () async {
      await seedChapter(0, 0, ['Orlando appears.']);
      final gemini = _FakeGemini([
        {
          'chapter_summary': 's',
          'mentions': [
            {
              'is_new': true,
              'surface_name': 'Orlando',
              'kind': 'character',
              'role': 'knight',
              'first_mention_quote': 'Orlando appears',
              'descriptor': 'd',
              'description_as_of_now': 'v',
            },
            {
              'is_new': false,
              'registry_id': 'bogus-id',
              'surface_name': 'orlando',
              'kind': 'character',
              'role': 'knight',
              'first_mention_quote': 'Orlando appears',
              'descriptor': 'd',
              'description_as_of_now': 'v2',
            },
          ],
        }
      ]);
      await ExtractionService(db, gemini).extractChapter('b1', 0);
      expect((await db.entitiesOf('b1')).length, 1);
    });
  });

  test('wipeBook removes everything for re-processing', () async {
    await seedChapter(0, 0, ['Orlando appears.']);
    await db.upsertCompanionStatus('b1', 'ready');
    final gemini = _FakeGemini([
      {
        'chapter_summary': 's',
        'mentions': [
          {
            'is_new': true,
            'surface_name': 'Orlando',
            'kind': 'character',
            'role': 'r',
            'first_mention_quote': 'Orlando appears',
            'descriptor': 'd',
            'description_as_of_now': 'v',
          }
        ],
      }
    ]);
    await ExtractionService(db, gemini).extractChapter('b1', 0);
    await db.wipeBook('b1');
    expect(await db.entitiesOf('b1'), isEmpty);
    expect(await db.chaptersOf('b1'), isEmpty);
    expect(await db.segmentsOfChapter('b1', 0), isEmpty);
    expect(await db.watchCompanionBook('b1').first, isNull);
  });
}
