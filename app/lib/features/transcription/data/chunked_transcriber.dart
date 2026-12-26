import 'dart:io';

import 'package:ffmpeg_kit_flutter_new_min/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/return_code.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/transcription_engine.dart';

/// Local-engine chunk length. A chapter must NEVER reach whisper as one
/// buffer: a 16h single-chapter book is ~1.8 GB of PCM and ~3.7 GB as
/// floats — iOS jetsam-kills the app long before that. 20 minutes is
/// ~77 MB of floats and keeps whisper's own buffers small too.
const kLocalChunkSeconds = 1200;

/// Splits [audio] into 16 kHz mono PCM16 WAV chunks and feeds them to
/// [transcribeChunk] one at a time (each chunk is deleted as soon as it's
/// done, capping disk usage). Chunk-relative timestamps are shifted onto
/// the clip timeline; [onProgress] gets the overall 0–100.
Future<List<EngineSegment>> transcribeChunked({
  required AudioClip audio,
  required Future<List<EngineSegment>> Function(
          String wavPath, void Function(int percent) onChunkPercent)
      transcribeChunk,
  void Function(int percent)? onProgress,
}) async {
  final tmp = await getTemporaryDirectory();
  final dir =
      Directory('${tmp.path}/tc_${DateTime.now().millisecondsSinceEpoch}');
  await dir.create(recursive: true);
  try {
    final session = await FFmpegKit.execute(
        '-y ${audio.ffmpegInput} -vn -ar 16000 -ac 1 -c:a pcm_s16le '
        '-f segment -segment_time $kLocalChunkSeconds '
        '"${dir.path}/chunk_%04d.wav"');
    if (!ReturnCode.isSuccess(await session.getReturnCode())) {
      throw Exception('ffmpeg chunk split failed');
    }
    final chunks = (await dir.list().toList())
        .whereType<File>()
        .where((f) => f.path.endsWith('.wav'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    if (chunks.isEmpty) throw Exception('ffmpeg produced no chunks');
    await dropEmptyTail(chunks, minBytes: 8000);

    final out = <EngineSegment>[];
    for (var i = 0; i < chunks.length; i++) {
      final offsetMs = i * kLocalChunkSeconds * 1000;
      final chunkSegments = await transcribeChunk(
        chunks[i].path,
        (p) => onProgress?.call(
            (((i * 100) + p.clamp(0, 100)) / chunks.length).round()),
      );
      out.addAll([
        for (final s in chunkSegments)
          EngineSegment(
            startMs: offsetMs + s.startMs,
            endMs: offsetMs + s.endMs,
            text: s.text,
          ),
      ]);
      try {
        await chunks[i].delete();
      } catch (_) {
        // Temp cleanup is best-effort.
      }
      onProgress?.call(((i + 1) * 100 / chunks.length).round());
    }
    return out;
  } finally {
    try {
      await dir.delete(recursive: true);
    } catch (_) {
      // Temp cleanup is best-effort.
    }
  }
}

/// Audio ending on a chunk boundary leaves a last chunk of a few empty
/// frames, which transcribers reject as malformed. [minBytes] is about a
/// quarter second in the chunks' encoding.
Future<void> dropEmptyTail(List<File> chunks, {required int minBytes}) async {
  if (chunks.length > 1 && await chunks.last.length() < minBytes) {
    chunks.removeLast();
  }
}

/// Parse the wm_* shim's JSON (`{"segments":[{"t0":cs,"t1":cs,"text":…}]}`,
/// centisecond timestamps) into chunk-relative engine segments.
List<EngineSegment> engineSegmentsFromShimJson(Map<String, dynamic> decoded) {
  return [
    for (final s in (decoded['segments'] as List? ?? const []))
      if (((s as Map<String, dynamic>)['text'] as String? ?? '')
          .trim()
          .isNotEmpty)
        EngineSegment(
          startMs: ((s['t0'] as num?)?.toInt() ?? 0) * 10,
          endMs: ((s['t1'] as num?)?.toInt() ?? 0) * 10,
          text: (s['text'] as String).trim(),
        ),
  ];
}
