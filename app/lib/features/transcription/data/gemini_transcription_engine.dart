import 'dart:io';

import 'package:ffmpeg_kit_flutter_new_min/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/return_code.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:path_provider/path_provider.dart';

import '../../ai/gemini_api.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/transcription_engine.dart';
import 'chunked_transcriber.dart';

/// Bump when the transcription prompt changes (cache-key component later).
const kTranscribePromptVersion = 2;

/// Clip length sent per Gemini call. Short enough that model timestamp
/// drift stays bounded and the base64 inline payload stays well under the
/// request limit; long enough that per-call overhead doesn't dominate.
const kCloudClipSeconds = 600;

const _rules = '''
Transcribe this audio clip of an audiobook verbatim.

Return JSON: {"segments":[{"start":"M:SS","end":"M:SS","text":"…"},…]}
Rules:
- Timestamps are relative to the START OF THIS CLIP, format M:SS or H:MM:SS.
- Split segments at sentence boundaries, roughly 5–25 words each.
- Transcribe exactly what is spoken. No commentary, no summaries, no
  speaker labels, no sound descriptions.
''';

/// Same wording as the server's (`internal/transcribe/gemini.go`).
String clipPrompt(TranscriptionHints hints) {
  final title = hints.title ?? '';
  final author = hints.author ?? '';
  return [
    _rules,
    if (title.isNotEmpty)
      '- The book is "$title"${author.isEmpty ? '' : ' by "$author"'}. '
          'Use that ONLY to spell names correctly.\n',
    if (hints.names.isNotEmpty)
      '- Names that may come up, spelled correctly: '
          '${hints.names.take(60).join(', ')}. Write one only\n'
          '  where you hear it.\n',
  ].join();
}

const _schema = {
  'type': 'object',
  'properties': {
    'segments': {
      'type': 'array',
      'items': {
        'type': 'object',
        'properties': {
          'start': {'type': 'string'},
          'end': {'type': 'string'},
          'text': {'type': 'string'},
        },
        'required': ['start', 'end', 'text'],
      },
    },
  },
  'required': ['segments'],
};

/// "M:SS", "MM:SS", "H:MM:SS", optionally fractional seconds → ms.
/// Returns null when unparseable (the segment is then dropped).
int? parseClipTimestamp(String raw) {
  final parts = raw.trim().split(':');
  if (parts.isEmpty || parts.length > 3) return null;
  var ms = 0.0;
  for (final p in parts) {
    final v = double.tryParse(p.trim());
    if (v == null || v < 0) return null;
    ms = ms * 60 + v;
  }
  return (ms * 1000).round();
}

/// Schema-validated clip JSON → engine segments shifted by [clipOffsetMs].
/// Unparseable or empty rows are dropped rather than failing the chapter.
List<EngineSegment> segmentsFromClipJson(
    Map<String, dynamic> json, int clipOffsetMs) {
  final out = <EngineSegment>[];
  for (final raw in (json['segments'] as List? ?? const [])) {
    if (raw is! Map<String, dynamic>) continue;
    final text = (raw['text'] as String? ?? '').trim();
    if (text.isEmpty) continue;
    final start = parseClipTimestamp(raw['start'] as String? ?? '');
    if (start == null) continue;
    final end = parseClipTimestamp(raw['end'] as String? ?? '') ?? start;
    out.add(EngineSegment(
      startMs: clipOffsetMs + start,
      endMs: clipOffsetMs + (end < start ? start : end),
      text: text,
    ));
  }
  return out;
}

/// Cloud transcription through the user's own Gemini key, for devices whose
/// GPU probe settled on CPU. The chapter is transcoded to low-bitrate AAC,
/// split into ~10-minute clips, and each clip returns timestamped JSON
/// segments that are offset onto the chapter timeline.
///
/// Privacy: this uploads AUDIO to Google — strictly opt-in via the
/// `cloudTranscription` setting; the router never picks this engine
/// otherwise.
class GeminiTranscriptionEngine implements TranscriptionEngine {
  GeminiTranscriptionEngine(this._gemini);

  final GeminiApi _gemini;

  // No local model involved.
  @override
  Future<bool> isModelInstalled(SpeechModelTier tier) async => true;

  @override
  Future<void> downloadModel(SpeechModelTier tier) async {}

  @override
  Future<List<EngineSegment>> transcribeFile(
    AudioClip audio, {
    required SpeechModelTier tier,
    TranscriptionHints hints = const TranscriptionHints(),
    void Function(int percent)? onProgress,
  }) async {
    final prompt = clipPrompt(hints);
    final tmp = await getTemporaryDirectory();
    final dir = Directory(
        '${tmp.path}/gt_${DateTime.now().millisecondsSinceEpoch}');
    await dir.create(recursive: true);
    try {
      // 16 kHz mono 32 kbps AAC ≈ 2.4 MB per 10-min clip (~3.2 MB base64).
      // The min ffmpeg build has no mp3 encoder; its native AAC one is fine.
      final session = await FFmpegKit.execute(
          '-y ${audio.ffmpegInput} -vn -ar 16000 -ac 1 -c:a aac -b:a 32k '
          '-f segment -segment_time $kCloudClipSeconds '
          '"${dir.path}/clip_%03d.aac"');
      if (!ReturnCode.isSuccess(await session.getReturnCode())) {
        throw Exception('ffmpeg clip split failed');
      }
      final clips = (await dir.list().toList())
          .whereType<File>()
          .where((f) => f.path.endsWith('.aac'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
      if (clips.isEmpty) throw Exception('ffmpeg produced no clips');
      await dropEmptyTail(clips, minBytes: 1000);

      final segments = <EngineSegment>[];
      for (var i = 0; i < clips.length; i++) {
        final bytes = await clips[i].readAsBytes();
        final json = await _generateWithRetry(prompt, bytes);
        segments.addAll(
            segmentsFromClipJson(json, i * kCloudClipSeconds * 1000));
        onProgress?.call(((i + 1) * 100 / clips.length).round());
      }
      debugPrint('[gemini-transcribe] ${clips.length} clips → '
          '${segments.length} segments');
      return segments;
    } finally {
      try {
        await dir.delete(recursive: true);
      } catch (_) {
        // Temp cleanup is best-effort.
      }
    }
  }

  /// One clip, with in-engine retries so a transient failure doesn't throw
  /// away the chapter's already-transcribed clips (pipeline retries redo
  /// the whole chapter — and re-spend tokens).
  Future<Map<String, dynamic>> _generateWithRetry(
      String prompt, List<int> bytes) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await _gemini.generateJsonWithAudio(
          prompt: prompt,
          audioBytes: bytes,
          mimeType: 'audio/aac',
          schema: _schema,
        );
      } on GeminiException catch (e) {
        if (e.isAuth || attempt >= 2) rethrow;
        // Rate limits get a longer breather than flakes.
        await Future<void>.delayed(
            Duration(seconds: e.isRate ? 30 : 5));
      }
    }
  }
}
