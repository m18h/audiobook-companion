import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/db_provider.dart';
import '../../../core/utils/mock_flags.dart';
import '../../entities/application/companion_providers.dart';
import '../../player/application/player_controller.dart';
import '../../player/application/progress_controller.dart';
import '../../settings/application/settings_controller.dart';
import '../data/mock_transcript_repository.dart';
import '../domain/transcript_repository.dart';
import '../domain/transcript_segment.dart';

part 'transcript_providers.g.dart';

@Riverpod(keepAlive: true)
TranscriptRepository transcriptRepository(Ref ref) =>
    MockTranscriptRepository();

@riverpod
Future<List<TranscriptSegment>> chapterSegments(
    Ref ref, String bookId, int chapterIdx) async {
  final rows = await ref
      .watch(appDatabaseProvider)
      .segmentsOfChapter(bookId, chapterIdx);
  return [
    for (final r in rows)
      TranscriptSegment(
        bookId: bookId,
        chapterIdx: chapterIdx,
        startMs: r.startMs,
        endMs: r.endMs,
        text: r.content.trim(),
      ),
  ];
}

/// [lines] transcript lines around what is playing, the current one
/// included. With spoiler protection on, lines not heard yet stay out.
@riverpod
List<TranscriptSegment> liveTranscript(Ref ref, String bookId, int lines) {
  final position =
      ref.watch(playerControllerProvider.select((s) => s.positionMs));
  final before = lines >= 8 ? 2 : lines > 1 ? 1 : 0;
  if (mockSignedIn) {
    return ref.watch(transcriptRepositoryProvider).around(bookId, position,
        before: before, after: lines - before - 1);
  }
  final chapter = ref.watch(chapterAtPositionProvider(bookId));
  if (chapter == null) return const [];
  final segments =
      ref.watch(chapterSegmentsProvider(bookId, chapter.idx)).value ??
          const [];
  final limit =
      ref.watch(settingsControllerProvider.select((s) => s.spoilerProtection))
          ? ref.watch(bookProgressProvider(bookId)).furthestMs
          : chapter.endMs;
  final known = segments.takeWhile((s) => s.startMs <= limit).length;
  final current =
      segments.lastIndexWhere((s) => s.startMs <= position, known - 1);
  final end = (current < 0 ? lines : current - before + lines).clamp(0, known);
  return segments.sublist((end - lines).clamp(0, end), end);
}

/// The line being spoken.
@riverpod
TranscriptSegment? currentLine(Ref ref, String bookId) {
  final position =
      ref.watch(playerControllerProvider.select((s) => s.positionMs));
  if (mockSignedIn) {
    return ref.watch(transcriptRepositoryProvider).at(bookId, position);
  }
  final line = ref
      .watch(liveTranscriptProvider(bookId, 1))
      .lastOrNull;
  return line != null && position < line.endMs ? line : null;
}
