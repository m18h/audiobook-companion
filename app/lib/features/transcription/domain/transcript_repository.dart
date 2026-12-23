import 'transcript_segment.dart';

abstract class TranscriptRepository {
  /// The segment containing [positionMs], or null when none exists.
  TranscriptSegment? at(String bookId, int positionMs);

  /// A window of segments around [positionMs]: [before] past lines and
  /// [after] future lines plus the current one.
  List<TranscriptSegment> around(
    String bookId,
    int positionMs, {
    int before = 1,
    int after = 3,
  });

  /// Opening excerpt lines of a chapter (for the chapter page).
  List<TranscriptSegment> excerpt(String bookId, int chapterIdx, {int count = 3});
}
