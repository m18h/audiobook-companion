import 'package:freezed_annotation/freezed_annotation.dart';

part 'transcript_segment.freezed.dart';

@freezed
abstract class TranscriptSegment with _$TranscriptSegment {
  const factory TranscriptSegment({
    required String bookId,
    required int chapterIdx,
    required int startMs,
    required int endMs,
    required String text,
  }) = _TranscriptSegment;
}
