import '../../library/data/mock_library.dart';
import '../domain/transcript_repository.dart';
import '../domain/transcript_segment.dart';

/// Synthesizes deterministic transcript segments from a line pool so the
/// whole 14-hour book has a "transcript" without storing thousands of rows.
class MockTranscriptRepository implements TranscriptRepository {
  static const _segMs = 11 * 1000;

  TranscriptSegment _segment(String bookId, int i) {
    final startMs = i * _segMs;
    final chapterIdx =
        (startMs ~/ MockLibrary.chapterMs).clamp(0, 23);
    final lines = MockLibrary.transcriptLines;
    // Offset by chapter so adjacent chapters don't repeat identically.
    final text = lines[(i + chapterIdx * 5) % lines.length];
    return TranscriptSegment(
      bookId: bookId,
      chapterIdx: chapterIdx,
      startMs: startMs,
      endMs: startMs + _segMs,
      text: text,
    );
  }

  int get _maxIndex => MockLibrary.totalMs ~/ _segMs - 1;

  @override
  TranscriptSegment? at(String bookId, int positionMs) {
    if (bookId != MockLibrary.saltCartographerId) return null;
    final i = (positionMs ~/ _segMs).clamp(0, _maxIndex);
    return _segment(bookId, i);
  }

  @override
  List<TranscriptSegment> around(
    String bookId,
    int positionMs, {
    int before = 1,
    int after = 3,
  }) {
    if (bookId != MockLibrary.saltCartographerId) return const [];
    final center = (positionMs ~/ _segMs).clamp(0, _maxIndex);
    final from = (center - before).clamp(0, _maxIndex);
    final to = (center + after).clamp(0, _maxIndex);
    return [for (var i = from; i <= to; i++) _segment(bookId, i)];
  }

  @override
  List<TranscriptSegment> excerpt(String bookId, int chapterIdx,
      {int count = 3}) {
    if (bookId != MockLibrary.saltCartographerId) return const [];
    final first = chapterIdx * MockLibrary.chapterMs ~/ _segMs;
    // Skip the first ~minute of the chapter for a mid-scene feel.
    return [for (var i = 0; i < count; i++) _segment(bookId, first + 6 + i * 4)];
  }
}
