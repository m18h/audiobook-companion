import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart' show Options, ResponseType;
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../core/abs/abs_http.dart';
import '../../core/db/app_database.dart';
import '../../core/db/db_provider.dart';
import '../../core/utils/mock_flags.dart';
import '../settings/application/settings_controller.dart';
import '../settings/domain/app_settings.dart';
import 'gemini_api.dart';
import 'image_prompts.dart';
import 'style_reference.dart';

part 'image_generation_service.g.dart';

/// Set `--dart-define=IMAGE_DRY_RUN=true` to log prompts and skip the paid
/// API call — for reviewing prompt wording without spending.
const kImageDryRun = bool.fromEnvironment('IMAGE_DRY_RUN');

/// Subjects drawn per chapter, on top of the chapter's own art. Extraction
/// is generous (a dedication page alone yielded 24 entities in testing) and
/// every image is paid, so this caps the blast radius: earliest-heard
/// subjects win, the rest keep their halftone placeholder.
const kMaxSubjectImagesPerChapter = 4;

@Riverpod(keepAlive: true)
ImageGenerationService imageGenerationService(Ref ref) =>
    ImageGenerationService(ref);

class ImageGenerationService {
  ImageGenerationService(this._ref);

  final Ref _ref;

  AppDatabase get _db => _ref.read(appDatabaseProvider);

  /// Generates the art that becomes visible when [chapterIdx] unlocks:
  /// the chapter's key-scene illustration, plus a portrait or place image
  /// for every entity first heard in that chapter.
  ///
  /// Spoiler-safe by construction — each prompt carries only this chapter's
  /// summary and the subject's description as of this chapter.
  Future<void> generateForChapter(
    String bookId,
    int chapterIdx, {
    void Function(String line)? onActivity,
  }) async {
    final style = _ref.read(settingsControllerProvider).artStyle;
    final book = await _db.libraryBookById(bookId);
    final chapters = await _db.chaptersOf(bookId);
    final chapter = chapters.where((c) => c.idx == chapterIdx).firstOrNull;
    if (chapter == null) return;

    final refs = await computeStyleReferenceCovers(
      db: _db,
      serverUrl: _ref.read(settingsControllerProvider).serverUrl,
      bookId: bookId,
    );
    final refBytes = await _fetchReferences(refs);

    // 1. Chapter art. No summary means no speech (credits, music): nothing
    // to draw, so nothing to pay for.
    if (chapter.summary.isNotEmpty) {
      onActivity?.call('Drawing Ch. ${chapterIdx + 1}');
      await _generate(
        bookId: bookId,
        kind: ImageKind.chapterArt,
        targetId: 'ch$chapterIdx',
        chapterIdx: chapterIdx,
        refs: refs,
        refBytes: refBytes,
        prompt: buildImagePrompt(
          kind: ImageKind.chapterArt,
          style: style,
          bookTitle: book?.title ?? 'this book',
          author: book?.author,
          chapterNumber: chapterIdx + 1,
          chapterTitle: chapter.title,
          chapterSummary: chapter.summary,
        ),
      );
    }

    // 2. Subjects introduced in this chapter.
    final entities = await _db.entitiesOf(bookId);
    final versions = await _db.versionsForBook(bookId);
    final subjects = entities
        .where((e) => e.firstChapterIdx == chapterIdx)
        .toList()
      ..sort((a, b) => a.firstHeardMs.compareTo(b.firstHeardMs));
    for (final e in subjects.take(kMaxSubjectImagesPerChapter)) {
      // The description as of the chapter they appear in — never the latest
      // (a later version can describe things the listener hasn't reached).
      final asOf = versions
          .where((v) => v.entityId == e.id && v.asOfChapter <= chapterIdx)
          .fold<EntityVersionRow?>(
              null,
              (best, v) =>
                  best == null || v.asOfChapter > best.asOfChapter ? v : best);
      final isPlace = e.kind == 'place';
      onActivity?.call('Drawing ${e.name}');
      await _generate(
        bookId: bookId,
        kind: isPlace ? ImageKind.placeArt : ImageKind.portrait,
        targetId: e.id,
        chapterIdx: chapterIdx,
        refs: refs,
        refBytes: refBytes,
        prompt: buildImagePrompt(
          kind: isPlace ? ImageKind.placeArt : ImageKind.portrait,
          style: style,
          bookTitle: book?.title ?? 'this book',
          author: book?.author,
          entityName: e.name,
          entityRole: asOf?.descriptor.isNotEmpty == true
              ? asOf!.descriptor
              : e.role,
          entityDescription: asOf?.description,
        ),
      );
    }
  }

  /// One image: cache-key check → prompt log → Gemini → file → DB row.
  Future<void> _generate({
    required String bookId,
    required ImageKind kind,
    required String targetId,
    required int chapterIdx,
    required List<String> refs,
    required List<({List<int> bytes, String mimeType})> refBytes,
    required String prompt,
    int variantIndex = 0,
  }) async {
    final cacheKey = imageCacheKey(
      prompt: prompt,
      artStyle: _ref.read(settingsControllerProvider).artStyle,
      referenceUrls: refs,
      model: kGeminiImageModel,
    );
    final existing =
        await _db.imageAsset(bookId, kind.name, targetId, variantIndex);
    if (existing != null && existing.cacheKey == cacheKey) {
      if (await File(existing.filePath).exists()) return; // no-op
    }

    // Logged in full so prompt wording is reviewable from device logs.
    debugPrint('[image] ${kind.name}/$targetId · ${refs.length} refs · '
        'key=${cacheKey.substring(0, 12)}\n--- prompt ---\n$prompt\n'
        '--- end prompt ---');
    if (kImageDryRun) {
      debugPrint('[image] DRY RUN — skipping generation');
      return;
    }

    final image = await _ref.read(geminiApiProvider).generateImage(
          prompt: prompt,
          referenceImages: refBytes,
          aspectRatio: kind.aspectRatio,
        );

    final ext = image.mimeType.contains('jpeg') ? 'jpg' : 'png';
    final file = await _imageFile(bookId, '${kind.slug}_$targetId'
        '${variantIndex > 0 ? '_$variantIndex' : ''}.$ext');
    await file.writeAsBytes(image.bytes);

    await _db.upsertImageAsset(ImageAssetsCompanion.insert(
      id: existing?.id ?? const Uuid().v4(),
      bookId: bookId,
      kind: kind.name,
      targetId: targetId,
      chapterIdx: chapterIdx,
      variantIndex: Value(variantIndex),
      filePath: file.path,
      cacheKey: cacheKey,
      createdAt: AppDatabase.now(),
    ));
    debugPrint(
        '[image] wrote ${file.path} (${image.bytes.length ~/ 1024} KB)');
  }

  /// Cover bytes for the style reference set (authenticated ABS URLs).
  /// A cover that fails to load is skipped rather than failing the job.
  Future<List<({List<int> bytes, String mimeType})>> _fetchReferences(
      List<String> urls) async {
    final dio = _ref.read(absDioProvider);
    final out = <({List<int> bytes, String mimeType})>[];
    for (final url in urls) {
      try {
        final res = await dio.get<List<int>>(url,
            options: Options(responseType: ResponseType.bytes));
        final bytes = res.data;
        if (bytes == null || bytes.isEmpty) continue;
        out.add((
          bytes: bytes,
          mimeType: res.headers.value('content-type')?.split(';').first ??
              'image/jpeg',
        ));
      } catch (e) {
        debugPrint('[image] reference cover failed ($url): $e');
      }
    }
    return out;
  }

  Future<File> _imageFile(String bookId, String name) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/books/$bookId/images');
    await dir.create(recursive: true);
    return File('${dir.path}/$name');
  }
}

/// Stable content hash: prompt + style + the WHOLE reference set + model.
/// Adding a series sibling changes the key, so art regenerates with the
/// richer reference set instead of serving stale-styled images.
String imageCacheKey({
  required String prompt,
  required ArtStyle artStyle,
  required List<String> referenceUrls,
  required String model,
}) {
  final payload = jsonEncode({
    'p': prompt,
    's': artStyle.name,
    'r': referenceUrls,
    'm': model,
    'v': kImagePromptVersion,
  });
  return sha256.convert(utf8.encode(payload)).toString();
}

/// Deletes a book's generated art from disk (DB rows go with `wipeBook`).
Future<void> deleteBookImages(String bookId) async {
  if (mockSignedIn) return;
  try {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/books/$bookId/images');
    if (await dir.exists()) await dir.delete(recursive: true);
  } catch (e) {
    debugPrint('[image] cleanup failed: $e');
  }
}
