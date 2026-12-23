import 'package:diorama/features/transcription/data/gemini_transcription_engine.dart';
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
