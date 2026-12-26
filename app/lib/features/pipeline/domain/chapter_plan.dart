import 'dart:convert';
import 'dart:math' as math;

import '../../../core/abs/abs_dtos.dart';

/// A stretch of one ABS audio file belonging to a chapter.
class AudioPiece {
  const AudioPiece({
    required this.ino,
    required this.atMs,
    this.startMs = 0,
    this.endMs = 0,
  });

  factory AudioPiece.fromJson(Map<String, dynamic> json) => AudioPiece(
        ino: json['ino'] as String,
        atMs: json['atMs'] as int,
        startMs: json['startMs'] as int? ?? 0,
        endMs: json['endMs'] as int? ?? 0,
      );

  /// ABS audio file.
  final String ino;

  /// Where the piece starts on the book timeline.
  final int atMs;

  /// Range within the file; [endMs] 0 means up to its end.
  final int startMs;
  final int endMs;

  Map<String, dynamic> toJson() =>
      {'ino': ino, 'atMs': atMs, 'startMs': startMs, 'endMs': endMs};
}

String encodeAudioPieces(List<AudioPiece> pieces) => jsonEncode(pieces);

List<AudioPiece> decodeAudioPieces(String json) => [
      for (final p in jsonDecode(json) as List)
        AudioPiece.fromJson(p as Map<String, dynamic>),
    ];

class PlannedChapter {
  const PlannedChapter({
    required this.title,
    required this.startMs,
    required this.endMs,
    required this.audio,
  });

  final String title;
  final int startMs;
  final int endMs;
  final List<AudioPiece> audio;
}

/// Chapter marks and file boundaries closer than this are the same boundary.
/// Metadata rounding must not cut slivers off a neighbouring file.
const _edgeMs = 1000;

/// The book's chapters, each with the audio it covers: several chapters can
/// share one file (M4B) and a chapter can span files. Without usable ABS
/// chapters every file is one chapter. Same rules as the server's
/// ChaptersFromItem.
List<PlannedChapter> planChapters(
  List<AbsChapter> chapters,
  List<AbsAudioFile> files,
) {
  final total = files.fold(0, (sum, f) => sum + f.durationMs);
  final planned = [
    for (final (i, c) in chapters.indexed)
      PlannedChapter(
        title: c.title,
        startMs: c.startMs,
        endMs: c.endMs,
        // Audio runs up to the next chapter's start, so gaps between
        // chapter marks are transcribed too.
        audio: _audioPieces(
          files,
          i == 0 ? 0 : c.startMs,
          i + 1 < chapters.length ? chapters[i + 1].startMs : total,
        ),
      ),
  ];
  if (planned.any((c) => c.audio.isNotEmpty)) return planned;

  final out = <PlannedChapter>[];
  var offset = 0;
  for (final (i, f) in files.indexed) {
    out.add(PlannedChapter(
      title: 'Part ${i + 1}',
      startMs: offset,
      endMs: offset + f.durationMs,
      audio: [AudioPiece(ino: f.ino, atMs: offset)],
    ));
    offset += f.durationMs;
  }
  return out;
}

/// Cuts [start, end) of the book timeline out of its files.
List<AudioPiece> _audioPieces(List<AbsAudioFile> files, int start, int end) {
  final out = <AudioPiece>[];
  var fileStart = 0;
  for (final f in files) {
    final fileEnd = fileStart + f.durationMs;
    final from = math.max(start, fileStart);
    final to = math.min(end, fileEnd);
    if (to - from >= _edgeMs || (to > from && to - from == end - start)) {
      final cutStart = from - fileStart >= _edgeMs;
      out.add(AudioPiece(
        ino: f.ino,
        atMs: cutStart ? from : fileStart,
        startMs: cutStart ? from - fileStart : 0,
        endMs: fileEnd - to >= _edgeMs ? to - fileStart : 0,
      ));
    }
    fileStart = fileEnd;
  }
  return out;
}
