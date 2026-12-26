import 'dart:io';

import 'package:audiobook_companion/features/transcription/data/chunked_transcriber.dart';
import 'package:audiobook_companion/features/transcription/data/gemini_transcription_engine.dart';
import 'package:audiobook_companion/features/transcription/domain/transcription_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseClipTimestamp', () {
    test('parses M:SS and MM:SS', () {
      expect(parseClipTimestamp('0:00'), 0);
      expect(parseClipTimestamp('1:05'), 65000);
      expect(parseClipTimestamp('12:34'), 754000);
    });

    test('parses H:MM:SS and fractional seconds', () {
      expect(parseClipTimestamp('1:02:03'), 3723000);
      expect(parseClipTimestamp('0:01.5'), 1500);
    });

    test('parses bare seconds', () {
      expect(parseClipTimestamp('42'), 42000);
    });

    test('rejects garbage', () {
      expect(parseClipTimestamp(''), null);
      expect(parseClipTimestamp('abc'), null);
      expect(parseClipTimestamp('1:2:3:4'), null);
      expect(parseClipTimestamp('-1:00'), null);
    });
  });

  test('dropEmptyTail drops only an empty last chunk', () async {
    final dir = await Directory.systemTemp.createTemp('tail');
    addTearDown(() => dir.delete(recursive: true));
    File chunk(String name, int bytes) =>
        File('${dir.path}/$name')..writeAsBytesSync(List.filled(bytes, 0));
    final full = chunk('a', 3000), empty = chunk('b', 100);
    for (final (chunks, want) in [
      ([full, empty], [full]),
      ([full, full], [full, full]),
      ([empty], [empty]), // the only chunk is all there is
    ]) {
      await dropEmptyTail(chunks, minBytes: 2000);
      expect(chunks, want);
    }
  });

  test('clipPrompt adds only what is known about the book', () {
    final bare = clipPrompt(const TranscriptionHints());
    expect(bare, isNot(contains('The book is')));
    expect(bare, isNot(contains('Names that may')));
    final full = clipPrompt(const TranscriptionHints(
        title: 'Salt', author: 'Ann', names: ['Wren', 'Ines']));
    expect(full, startsWith(bare));
    expect(full, contains('The book is "Salt" by "Ann"'));
    expect(full, contains('Wren, Ines'));
  });

  group('segmentsFromClipJson', () {
    test('offsets onto the chapter timeline and keeps order', () {
      final segs = segmentsFromClipJson({
        'segments': [
          {'start': '0:01', 'end': '0:04', 'text': 'Hello there.'},
          {'start': '0:05', 'end': '0:09', 'text': 'General Kenobi.'},
        ],
      }, 600000);
      expect(segs, hasLength(2));
      expect(segs.first.startMs, 601000);
      expect(segs.first.endMs, 604000);
      expect(segs.last.text, 'General Kenobi.');
      expect(segs.last.startMs, 605000);
    });

    test('drops empty text and bad timestamps, clamps end >= start', () {
      final segs = segmentsFromClipJson({
        'segments': [
          {'start': '0:01', 'end': '0:04', 'text': '   '},
          {'start': 'nope', 'end': '0:04', 'text': 'bad start'},
          {'start': '0:10', 'end': '0:02', 'text': 'end before start'},
          {'start': '0:20', 'text': 'missing end'},
        ],
      }, 0);
      expect(segs, hasLength(2));
      expect(segs.first.startMs, 10000);
      expect(segs.first.endMs, 10000); // clamped
      expect(segs.last.startMs, 20000);
      expect(segs.last.endMs, 20000); // end defaults to start
    });

    test('tolerates missing segments array', () {
      expect(segmentsFromClipJson(const {}, 0), isEmpty);
    });
  });
}
