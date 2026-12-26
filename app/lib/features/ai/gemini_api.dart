import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/abs/abs_http.dart' show plainDio;
import '../../core/abs/token_controller.dart' show secureStoreProvider;

part 'gemini_api.g.dart';

/// Single const so a model deprecation is a one-line fix.
/// (gemini-2.5-flash is deprecated; flash-lite is the cheap extraction tier.)
const kGeminiModel = 'gemini-3.5-flash-lite';

/// Finds characters and places: one call per chapter, where recognising a
/// returning character under another spelling needs more than the lite tier.
const kGeminiExtractModel = 'gemini-helium';
const kGeminiExtractThinking = 'low';

/// Image generation. Minefield of dead ids: the PRD's gemini-2.5-flash-image
/// is deprecated, every `-preview` id shut down 2026-06-25, and
/// gemini-3.1-flash-image was deprecated 2026-10-06. nano-banana-2.1 is the
/// current stable. No fallback chain on purpose — the alternatives are
/// either dead or 4x the price, so a failure here should be loud.
///
/// Switch to `gemini-3-pro-image` if cover-as-style-reference quality
/// disappoints: it is the only model that formally documents style
/// references (max 3), at ~$0.134/image vs ~$0.034.
const kGeminiImageModel = 'gemini-nano-banana-2.1';

/// 1K (1024²) ≈ $0.034/image — the quality/cost knob for the whole feature.
const kGeminiImageSize = '1K';

/// Bump when the extraction prompt changes (part of cache keys later).
const kPromptVersion = 3;

class GeminiException implements Exception {
  const GeminiException(
    this.message, {
    this.isAuth = false,
    this.isRate = false,
    this.isSafety = false,
    this.isNotFound = false,
    this.isBilling = false,
  });

  final String message;
  final bool isAuth;
  final bool isRate;

  /// Content policy refusal — retrying the same prompt won't help.
  final bool isSafety;

  /// Unknown model id.
  final bool isNotFound;

  /// The key works but has no allocation for this model (image models have
  /// no free tier) — retrying never succeeds.
  final bool isBilling;

  /// Retrying this is pointless or actively harmful.
  bool get isTerminal => isSafety || isBilling;

  @override
  String toString() => 'GeminiException($message)';
}

@Riverpod(keepAlive: true)
GeminiApi geminiApi(Ref ref) => GeminiApi(ref);

class GeminiApi {
  GeminiApi(this._ref);

  final Ref _ref;
  static const _base = 'https://generativelanguage.googleapis.com/v1beta';

  Future<String> _requireKey() async {
    final key = await _ref.read(secureStoreProvider).readGeminiKey();
    if (key == null || key.isEmpty) {
      throw const GeminiException('No Gemini API key', isAuth: true);
    }
    return key;
  }

  /// Cheap ping proving the key works.
  Future<bool> validateKey(String key) async {
    try {
      await _generate(
        key: key,
        prompt: 'Reply with the single word: ok',
        schema: null,
        maxOutputTokens: 8,
      );
      return true;
    } on GeminiException catch (e) {
      if (e.isAuth) return false;
      rethrow;
    }
  }

  /// Structured JSON generation; returns the decoded object.
  Future<Map<String, dynamic>> generateJson({
    required String prompt,
    required Map<String, dynamic> schema,
    String model = kGeminiModel,
    String? thinkingLevel,
  }) async {
    final key = await _requireKey();
    final text = await _generate(
      key: key,
      prompt: prompt,
      schema: schema,
      model: model,
      thinkingLevel: thinkingLevel,
    );
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } on FormatException {
      throw const GeminiException('Model returned invalid JSON');
    }
  }

  /// Structured JSON generation over an audio clip (cloud transcription).
  /// The clip is sent inline, base64-encoded — callers keep clips small
  /// (~10 min, low bitrate) to stay under the inline request limit.
  Future<Map<String, dynamic>> generateJsonWithAudio({
    required String prompt,
    required List<int> audioBytes,
    required String mimeType,
    required Map<String, dynamic> schema,
  }) async {
    final key = await _requireKey();
    final text = await _generate(
      key: key,
      prompt: prompt,
      schema: schema,
      extraParts: [
        {
          'inline_data': {
            'mime_type': mimeType,
            'data': base64Encode(audioBytes),
          }
        }
      ],
    );
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } on FormatException {
      throw const GeminiException('Model returned invalid JSON');
    }
  }

  /// Generates one image from [prompt] plus style-reference images.
  /// Returns the raw bytes and the mime type the model actually produced.
  Future<({List<int> bytes, String mimeType})> generateImage({
    required String prompt,
    required List<({List<int> bytes, String mimeType})> referenceImages,
    required String aspectRatio,
  }) async {
    final key = await _requireKey();
    return _generateImage(
      key: key,
      model: kGeminiImageModel,
      prompt: prompt,
      referenceImages: referenceImages,
      aspectRatio: aspectRatio,
    );
  }

  Future<({List<int> bytes, String mimeType})> _generateImage({
    required String key,
    required String model,
    required String prompt,
    required List<({List<int> bytes, String mimeType})> referenceImages,
    required String aspectRatio,
  }) async {
    try {
      final res = await plainDio().post<Map<String, dynamic>>(
        '$_base/models/$model:generateContent',
        options: Options(
          headers: {
            'x-goog-api-key': key,
            'Content-Type': 'application/json',
          },
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 4),
        ),
        data: {
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': prompt},
                for (final r in referenceImages)
                  {
                    'inline_data': {
                      'mime_type': r.mimeType,
                      'data': base64Encode(r.bytes),
                    }
                  },
              ],
            }
          ],
          'generationConfig': {
            // TEXT alongside IMAGE: the model often narrates, and omitting
            // TEXT makes some refusals come back as an empty candidate
            // instead of an explainable message.
            'responseModalities': ['IMAGE', 'TEXT'],
            'imageConfig': {
              'aspectRatio': aspectRatio,
              'imageSize': kGeminiImageSize,
            },
          },
        },
      );
      final candidates = res.data?['candidates'] as List? ?? const [];
      if (candidates.isEmpty) {
        final block = ((res.data?['promptFeedback']
                as Map<String, dynamic>?)?['blockReason'] as String?) ??
            'unknown';
        throw GeminiException('Image request blocked ($block)',
            isSafety: true);
      }
      final candidate = candidates.first as Map<String, dynamic>;
      final parts =
          (candidate['content'] as Map<String, dynamic>?)?['parts'] as List? ??
              const [];
      // Reasoning image models emit up to two INTERIM draft images flagged
      // `thought: true` before the real one — persisting a draft would be a
      // silent quality bug. Skip them and take the last real image.
      Map<String, dynamic>? chosen;
      for (final p in parts) {
        final part = p as Map<String, dynamic>;
        if (part['thought'] == true) continue;
        final inline = (part['inlineData'] ?? part['inline_data'])
            as Map<String, dynamic>?;
        if ((inline?['data'] as String?)?.isNotEmpty ?? false) chosen = inline;
      }
      if (chosen != null) {
        return (
          bytes: base64Decode(chosen['data'] as String),
          // PNG by default, but read it — never hardcode the extension.
          mimeType: chosen['mimeType'] as String? ?? 'image/png',
        );
      }
      // No image part: either a safety stop or the model replied in text.
      final finish = candidate['finishReason'] as String? ?? '';
      final text = parts
          .map((p) => (p as Map<String, dynamic>)['text'] as String? ?? '')
          .join(' ')
          .trim();
      throw GeminiException(
        'No image returned'
        '${finish.isEmpty ? '' : ' ($finish)'}'
        '${text.isEmpty ? '' : ': ${text.length > 160 ? text.substring(0, 160) : text}'}',
        // STOP + a text-only reply is a soft refusal; RECITATION means the
        // reference covers tripped copyright. Both are terminal — retrying
        // (or auto-rewriting) risks the user's own account under the PUP.
        isSafety: finish.contains('SAFETY') ||
            finish.contains('PROHIBITED') ||
            finish.contains('RECITATION') ||
            (finish == 'STOP' && text.isNotEmpty),
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<String> _generate({
    required String key,
    required String prompt,
    Map<String, dynamic>? schema,
    int? maxOutputTokens,
    List<Map<String, dynamic>>? extraParts,
    String model = kGeminiModel,
    String? thinkingLevel,
  }) async {
    try {
      final res = await plainDio().post<Map<String, dynamic>>(
        '$_base/models/$model:generateContent',
        options: Options(
          headers: {
            'x-goog-api-key': key,
            'Content-Type': 'application/json',
          },
          // Transcribing a 10-min audio clip can far exceed plainDio's
          // 30s default; big extraction prompts get headroom too.
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 4),
        ),
        data: {
          'contents': [
            {
              'parts': [
                {'text': prompt},
                ...?extraParts,
              ]
            }
          ],
          'generationConfig': {
            if (schema != null) 'responseMimeType': 'application/json',
            'responseSchema': ?schema,
            'maxOutputTokens': ?maxOutputTokens,
            if (thinkingLevel != null)
              'thinkingConfig': {'thinkingLevel': thinkingLevel},
          },
        },
      );
      final candidates = res.data?['candidates'] as List? ?? const [];
      if (candidates.isEmpty) {
        throw const GeminiException('Empty response');
      }
      final parts = ((candidates.first as Map<String, dynamic>)['content']
              as Map<String, dynamic>?)?['parts'] as List? ??
          const [];
      final text = parts
          .map((p) => (p as Map<String, dynamic>)['text'] as String? ?? '')
          .join();
      if (text.isEmpty) throw const GeminiException('Empty response text');
      return text;
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @visibleForTesting
  static GeminiException mapDioError(DioException e) {
    final code = e.response?.statusCode;
    // Surface the API's own message — essential for diagnosis.
    String detail = '';
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      detail =
          (data['error'] as Map<String, dynamic>?)?['message'] as String? ?? '';
    } else if (data is String) {
      detail = data;
    }
    // Checked on the whole message: Google's quota text only gets to the
    // limit after several hundred characters.
    final noAllocation = detail.contains('limit: 0');
    if (detail.length > 300) detail = detail.substring(0, 300);
    if (code == 401 ||
        code == 403 ||
        (code == 400 && detail.contains('API key'))) {
      return GeminiException('Key rejected ($code): $detail', isAuth: true);
    }
    // 503 = model overloaded ("high demand") — transient like a rate
    // limit, so callers should back off and retry, not fail the job.
    if (code == 429 || code == 503) {
      // `limit: 0` means the key has no allocation at all for this model
      // (image models have NO free tier) — retrying never succeeds.
      if (noAllocation) {
        return const GeminiException(
            'Image generation needs a Gemini key with billing enabled — '
            'image models have no free tier.',
            isBilling: true);
      }
      return GeminiException('Rate limited: $detail', isRate: true);
    }
    if (code == 404) {
      return GeminiException('Model not found: $detail', isNotFound: true);
    }
    return GeminiException(
        'HTTP $code: ${detail.isEmpty ? e.message : detail}');
  }
}
