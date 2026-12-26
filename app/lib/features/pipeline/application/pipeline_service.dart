import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../core/abs/abs_http.dart';
import '../../../core/abs/token_controller.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/companion/companion_api.dart';
import '../../../core/platform/pipeline_notifications.dart';
import '../../../core/platform/processing_boost.dart';
import '../../../core/utils/mock_flags.dart';
import '../../ai/extraction_service.dart';
import '../../ai/gemini_api.dart';
import '../../ai/image_generation_service.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../../transcription/data/gemini_transcription_engine.dart';
import '../../transcription/data/routed_transcription_engine.dart';
import '../../transcription/data/whisper_ggml_engine.dart';
import '../../transcription/data/whisper_metal_engine.dart';
import '../../transcription/data/whisper_vulkan_engine.dart';
import '../../transcription/domain/transcription_engine.dart';
import '../domain/chapter_plan.dart';
import 'server_sync.dart';

part 'pipeline_service.g.dart';

/// Where a book's processing landed.
enum ProcessTarget {
  /// The Companion server.
  server,

  /// This device — connected straight to Audiobookshelf.
  device,
}

const kJobDownload = 'downloadFile';
const kJobTranscribe = 'transcribeChapter';
const kJobExtract = 'extractEntities';
const kJobImages = 'generateImages';

/// Error recorded on a job that never ran because [failedType] failed
/// earlier in its chapter. Same wording as the Companion server's.
String blockedJobError(String failedType) {
  final step = switch (failedType) {
    kJobDownload => 'download',
    kJobTranscribe => 'transcription',
    kJobExtract => 'extraction',
    _ => failedType,
  };
  return 'Skipped: this chapter’s $step failed';
}

const kJobOrder = [kJobDownload, kJobTranscribe, kJobExtract, kJobImages];

/// A chapter up to this long may have no speech at all (music, credits). A
/// longer one without text means transcription went wrong.
const kMaxSilentMs = 5 * 60 * 1000;

/// Notify only when a book moves from an active status into a terminal one
/// — the dedupe for repeated settles (top-level for testing).
bool shouldNotifySettle(String? previous, String next) {
  final wasTerminal = previous == 'ready' || previous == 'failed';
  final isTerminal = next == 'ready' || next == 'failed';
  return isTerminal && !wasTerminal;
}

@Riverpod(keepAlive: true)
TranscriptionEngine transcriptionEngine(Ref ref) {
  // iOS gets Metal-accelerated whisper (vendored framework), Android gets
  // Vulkan (vendored libcompanion_whisper.so, probe-gated per device);
  // everything else (and any load failure) falls back to the CPU engine.
  if (!kIsWeb && Platform.isIOS) {
    try {
      return WhisperMetalEngine();
    } catch (_) {
      // Framework missing (tests, odd build) — CPU fallback.
    }
  }
  if (!kIsWeb && Platform.isAndroid) {
    TranscriptionEngine local;
    try {
      local = WhisperVulkanEngine();
    } catch (_) {
      // Lib missing (tests, other ABIs) — CPU fallback.
      local = WhisperGgmlEngine();
    }
    // Cloud transcription (user's Gemini key) kicks in per call for
    // CPU-verdict devices once the user opts in.
    return RoutedTranscriptionEngine(
      local: local,
      cloud: GeminiTranscriptionEngine(ref.read(geminiApiProvider)),
      cloudWanted: () async {
        final s = ref.read(settingsControllerProvider);
        if (!s.cloudTranscription || !s.geminiKeySet) return false;
        final prefs = await SharedPreferences.getInstance();
        return prefs.getString(WhisperVulkanEngine.kVerdictPref) == 'cpu';
      },
    );
  }
  return WhisperGgmlEngine();
}

/// Live, human-readable line about what the pipeline is doing right now
/// ("Transcribing Ch. 1 · 43%"). Drives the queue screen hero.
@Riverpod(keepAlive: true)
class PipelineActivity extends _$PipelineActivity {
  @override
  String? build() => null;

  void set(String? line) => state = line;
}

/// User-facing "keep screen awake" hold (Queue screen toggle) — prevents
/// the screen locking, which on iOS suspends the app and freezes whisper.
@Riverpod(keepAlive: true)
class ScreenAwake extends _$ScreenAwake {
  @override
  bool build() => false;

  void toggle() {
    state = !state;
    state ? ProcessingBoost.start() : ProcessingBoost.stop();
  }
}

@Riverpod(keepAlive: true)
class PipelinePaused extends _$PipelinePaused {
  @override
  bool build() => false;

  void toggle() {
    state = !state;
    if (!state) ref.read(pipelineServiceProvider).pump();
  }
}

@Riverpod(keepAlive: true)
PipelineService pipelineService(Ref ref) {
  final service = PipelineService(ref);
  if (!mockSignedIn) {
    // Crash recovery + auto-resume on app start. Jobs parked in waitingKey
    // are released when a key is already stored (the settings listener only
    // catches transitions).
    Future.microtask(() async {
      await ref.read(appDatabaseProvider).resetOrphanedJobs();
      await ref.read(appDatabaseProvider).resetFailedJobs();
      final key = await ref.read(secureStoreProvider).readGeminiKey();
      if (key != null && key.isNotEmpty) {
        await service.releaseWaitingKeyJobs();
      }
      service.pump();
    });
    // When a Gemini key appears, release waiting extraction jobs.
    ref.listen(settingsControllerProvider.select((s) => s.geminiKeySet), (
      prev,
      next,
    ) {
      if (next == true) service.releaseWaitingKeyJobs();
    });
  }
  return service;
}

/// Entry point for processing. Connected through a Companion server, the
/// server runs the pipeline (results mirror in via [ServerSync]); connected
/// straight to ABS, this device's sequential job loop over the Drift queue
/// does:
/// download → transcribe → extract → images per chapter, in listening order.
class PipelineService {
  PipelineService(this._ref);

  final Ref _ref;
  bool _busy = false;

  AppDatabase get _db => _ref.read(appDatabaseProvider);

  // --- Enqueueing ------------------------------------------------------------

  /// Throws [CompanionUnreachable] when the Companion server is down. There is no
  /// on-device fallback then: the audio comes through that server too.
  Future<ProcessTarget> enqueueBook(String bookId) async {
    // User-tap entry point (guaranteed foreground) — the one contextual
    // moment to ask for notification permission.
    await PipelineNotifications.ensurePermission();
    final server = _ref.read(companionApiProvider);
    if (server != null) {
      await _onServer(bookId, server.process(bookId, artStyle: _artStyle));
      return ProcessTarget.server;
    }
    await _enqueueLocal(bookId);
    return ProcessTarget.device;
  }

  String get _artStyle => _ref.read(settingsControllerProvider).artStyle.name;

  /// Hand a book to the server: drop any on-device copy (rows + art) so
  /// the mirror starts from a clean full sync, then poll right away.
  Future<void> _onServer(String bookId, Future<ServerBook> request) async {
    final book = await request;
    if ((await _db.companionBookById(bookId))?.processor == kProcessorLocal) {
      await _db.wipeBook(bookId);
      await deleteBookImages(bookId);
    }
    await _db.mirrorServerBook(
      bookId: bookId,
      status: book.status,
      error: book.error,
      jobRows: [],
    );
    _ref.read(serverSyncProvider.notifier).kick();
  }

  Future<void> _enqueueLocal(String bookId) async {
    // A former server mirror becomes a local book: its rows would be
    // ambiguous (server ids, remote art), so start clean.
    if ((await _db.companionBookById(bookId))?.processor == kProcessorServer) {
      await _db.wipeBook(bookId);
    }
    final detail = await _ref.read(absApiProvider).item(bookId);
    final chapters = planChapters(detail.chapters, detail.audioFiles);
    await _db.insertChapters([
      for (final (i, c) in chapters.indexed)
        BookChaptersCompanion(
          bookId: Value(bookId),
          idx: Value(i),
          title: Value(c.title),
          startMs: Value(c.startMs),
          endMs: Value(c.endMs),
          audio: Value(encodeAudioPieces(c.audio)),
        ),
    ]);

    final jobRows = <JobsCompanion>[];
    for (var i = 0; i < chapters.length; i++) {
      for (final type in kJobOrder) {
        jobRows.add(
          JobsCompanion(
            id: Value(const Uuid().v4()),
            bookId: Value(bookId),
            chapterIdx: Value(i),
            type: Value(type),
            state: const Value('pending'),
            updatedAt: Value(AppDatabase.now()),
          ),
        );
      }
    }
    await _db.insertJobs(jobRows);
    // Retry of a failed book: finished steps keep their results.
    await _db.resetFailedJobs(bookId: bookId);
    await _db.upsertCompanionStatus(bookId, 'queued');
    pump();
  }

  Future<ProcessTarget> reprocessBook(String bookId) async {
    final server = _ref.read(companionApiProvider);
    if (server != null) {
      await _onServer(
        bookId,
        server.reprocess(bookId, scope: 'all', artStyle: _artStyle),
      );
      return ProcessTarget.server;
    }
    await _db.wipeBook(bookId);
    // wipeBook clears rows only — the generated art on disk is ours to drop.
    await deleteBookImages(bookId);
    await _enqueueLocal(bookId);
    return ProcessTarget.device;
  }

  /// Re-run only the art: drops generated images and re-arms the image
  /// jobs, leaving transcripts and extracted entities untouched. A server
  /// book redraws on the server (its jobs live there).
  Future<void> reprocessImages(String bookId) async {
    final row = await _db.companionBookById(bookId);
    if (row?.processor == kProcessorServer) {
      final server = _ref.read(companionApiProvider);
      if (server == null) {
        throw const CompanionApiException('Not connected to a Companion server');
      }
      await server.reprocess(bookId, scope: 'images', artStyle: _artStyle);
      _ref.read(serverSyncProvider.notifier).kick();
      return;
    }
    await _db.clearImageAssets(bookId);
    await deleteBookImages(bookId);
    await _db.resetJobsOfType(bookId, kJobImages);
    await _db.upsertCompanionStatus(bookId, 'queued');
    pump();
  }

  Future<void> releaseWaitingKeyJobs() async {
    final waiting = (await _db.pendingJobs())
        .where((j) => j.state == 'waitingKey')
        .toList();
    for (final j in waiting) {
      await _db.setJobState(j.id, 'pending');
    }
    pump();
  }

  // --- The loop --------------------------------------------------------------

  /// Kick the loop; safe to call anytime (no-op when already running).
  void pump() {
    if (mockSignedIn || _busy) return;
    _busy = true;
    unawaited(_run().whenComplete(() => _busy = false));
  }

  Future<void> _run() async {
    await ProcessingBoost.start();
    // Foreground-service keepalive: backgrounding must not freeze/kill the
    // pipeline mid-chapter (Android; no-op elsewhere).
    await PipelineNotifications.startKeepAlive();
    try {
      while (true) {
        if (_ref.read(pipelinePausedProvider)) break;
        final job = await _nextRunnableJob();
        if (job == null) break;
        await _db.upsertCompanionStatus(job.bookId, 'processing');
        await _db.setJobState(job.id, 'running');
        try {
          await _execute(job);
          await _db.setJobState(job.id, 'done');
          debugPrint('[pipeline] done ${job.type} ch${job.chapterIdx}');
          await _maybeFinishBook(job.bookId);
        } on GeminiException catch (e) {
          if (e.isAuth) {
            await _db.setJobState(job.id, 'waitingKey', error: e.message);
          } else if (e.isTerminal) {
            // Content-policy refusal (auto-rewriting to dodge a filter
            // risks the user's own Google account under the Prohibited Use
            // Policy) or a key with no billing. Neither improves on retry.
            debugPrint(
              '[pipeline] ${job.type} ch${job.chapterIdx} '
              'stopped: ${e.message}',
            );
            await _fail(job, e.message);
          } else if (e.isRate) {
            await _db.setJobState(job.id, 'pending', error: e.message);
            _activity('Gemini rate limited — retrying shortly');
            await Future<void>.delayed(const Duration(seconds: 30));
          } else {
            await _failOrRetry(job, e.message);
          }
        } catch (e) {
          await _failOrRetry(job, '$e');
        }
      }
    } finally {
      _activity(null);
      await PipelineNotifications.stopKeepAlive();
      await ProcessingBoost.stop();
    }
  }

  Future<void> _failOrRetry(Job job, String error) async {
    debugPrint(
      '[pipeline] ${job.type} ch${job.chapterIdx} attempt ${job.attempt + 1} '
      'failed: $error',
    );
    final attempt = job.attempt + 1;
    if (attempt < 3) {
      await _db.setJobState(job.id, 'pending', error: error, attempt: attempt);
      await Future<void>.delayed(Duration(seconds: 5 * attempt));
    } else {
      await _fail(job, error, attempt: attempt);
    }
  }

  /// Terminal failure: the job and its chapter's downstream jobs fail, then
  /// the book settles via _maybeFinishBook — once every job is terminal it
  /// transitions (and notifies) exactly once.
  Future<void> _fail(Job job, String error, {int? attempt}) async {
    await _db.failJob(
      job,
      error,
      attempt: attempt,
      dependentTypes: kJobOrder.sublist(kJobOrder.indexOf(job.type) + 1),
      blockedError: blockedJobError(job.type),
    );
    await _maybeFinishBook(job.bookId, lastError: error);
  }

  /// Next runnable job. Cheap extraction runs before starting another long
  /// transcription (results surface chapter-by-chapter instead of starving
  /// behind hours of whisper), then downloads, then transcriptions — each
  /// in listening order.
  Future<Job?> _nextRunnableJob() async {
    final pending = await _db.pendingJobs();
    if (pending.isEmpty) return null;
    // Text companions first (cheap, the core value), art last (paid per
    // image) — a paused/abandoned book has spent as little as possible.
    const typePriority = {
      kJobExtract: 0,
      kJobDownload: 1,
      kJobTranscribe: 2,
      kJobImages: 3,
    };
    pending.sort((a, b) {
      final t = (typePriority[a.type] ?? 3).compareTo(
        typePriority[b.type] ?? 3,
      );
      if (t != 0) return t;
      final c = a.chapterIdx.compareTo(b.chapterIdx);
      if (c != 0) return c;
      return a.updatedAt.compareTo(b.updatedAt);
    });
    final hasKey = await _hasGeminiKey();
    final all = {
      for (final j in await _allJobsFor(pending.map((j) => j.bookId).toSet()))
        '${j.bookId}/${j.chapterIdx}/${j.type}': j,
    };
    for (final j in pending) {
      if (j.state == 'waitingKey') continue;
      if ((j.type == kJobExtract || j.type == kJobImages) && !hasKey) {
        await _db.setJobState(j.id, 'waitingKey');
        continue;
      }
      final predecessorType = switch (j.type) {
        kJobTranscribe => kJobDownload,
        kJobExtract => kJobTranscribe,
        // Art needs the chapter summary + entities extraction produces.
        kJobImages => kJobExtract,
        _ => null,
      };
      if (predecessorType == null) return j;
      final pred = all['${j.bookId}/${j.chapterIdx}/$predecessorType'];
      if (pred?.state == 'done') return j;
    }
    return null;
  }

  Future<List<Job>> _allJobsFor(Set<String> bookIds) async {
    final out = <Job>[];
    for (final id in bookIds) {
      out.addAll(await _db.watchJobs(id).first);
    }
    return out;
  }

  Future<bool> _hasGeminiKey() async {
    final key = await _ref.read(secureStoreProvider).readGeminiKey();
    return key != null && key.isNotEmpty;
  }

  Future<void> _maybeFinishBook(String bookId, {String? lastError}) async {
    final jobs = await _db.watchJobs(bookId).first;
    if (jobs.isEmpty) return;
    // Settle once every job has reached a terminal state — a book with a
    // few failed chapters must not sit in 'processing' forever.
    final settled = jobs.every((j) => j.state == 'done' || j.state == 'failed');
    if (!settled) return;
    final anyFailed = jobs.any((j) => j.state == 'failed');
    final next = anyFailed ? 'failed' : 'ready';
    final previous = (await _db.companionBookById(bookId))?.status;
    await _db.upsertCompanionStatus(
      bookId,
      next,
      error: anyFailed ? lastError : null,
    );
    if (shouldNotifySettle(previous, next)) {
      final title = (await _db.libraryBookById(bookId))?.title ?? 'Your book';
      await (anyFailed
          ? PipelineNotifications.showBookFailed(title)
          : PipelineNotifications.showBookReady(title));
    }
  }

  String? _lastKeepAliveLine;

  void _activity(String? line) {
    _ref.read(pipelineActivityProvider.notifier).set(line);
    // Mirror onto the foreground-service notification, but only at
    // chapter/stage granularity — not every percent tick.
    final stripped = line?.replaceAll(RegExp(r' · \d+%$'), '');
    if (stripped != null && stripped != _lastKeepAliveLine) {
      _lastKeepAliveLine = stripped;
      unawaited(PipelineNotifications.updateKeepAlive(stripped));
    }
  }

  // --- Job execution ---------------------------------------------------------

  Future<void> _execute(Job job) async {
    switch (job.type) {
      case kJobDownload:
        await _download(job);
      case kJobTranscribe:
        await _transcribe(job);
      case kJobExtract:
        _activity('Finding characters & places · Ch. ${job.chapterIdx + 1}');
        await _ref
            .read(extractionServiceProvider)
            .extractChapter(job.bookId, job.chapterIdx);
      case kJobImages:
        _activity('Drawing Ch. ${job.chapterIdx + 1}');
        await _ref
            .read(imageGenerationServiceProvider)
            .generateForChapter(
              job.bookId,
              job.chapterIdx,
              onActivity: _activity,
            );
    }
  }

  Future<File> _audioFile(String bookId, String ino) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/books/$bookId/audio');
    await dir.create(recursive: true);
    return File('${dir.path}/$ino.audio');
  }

  Future<void> _download(Job job) async {
    final chapter = (await _db.chaptersOf(job.bookId))
        .firstWhere((c) => c.idx == job.chapterIdx);
    for (final piece in decodeAudioPieces(chapter.audio)) {
      await _downloadFile(job, piece.ino);
    }
  }

  /// No-op when the file is already here (chapters can share one).
  Future<void> _downloadFile(Job job, String ino) async {
    final file = await _audioFile(job.bookId, ino);
    if (await file.exists() && (await file.length()) > 0) return;
    _activity('Downloading Ch. ${job.chapterIdx + 1}');
    await _ref
        .read(absApiProvider)
        .downloadFile(
          job.bookId,
          ino,
          file.path,
          onProgress: (received, total) {
            if (total > 0) {
              final pct = (received / total * 100).floor();
              _activity('Downloading Ch. ${job.chapterIdx + 1} · $pct%');
            }
          },
        );
  }

  Future<void> _transcribe(Job job) async {
    final chapter = (await _db.chaptersOf(job.bookId))
        .firstWhere((c) => c.idx == job.chapterIdx);
    final pieces = decodeAudioPieces(chapter.audio);

    final tier =
        _ref.read(settingsControllerProvider).speechModel ??
        SpeechModelTier.tiny;
    final engine = _ref.read(transcriptionEngineProvider);
    if (!await engine.isModelInstalled(tier)) {
      _activity('Downloading ${tier.label} speech model');
      await engine.downloadModel(tier);
    }

    // The names found in the chapters before keep one spelling across the
    // book.
    final book = await _db.libraryBookById(job.bookId);
    final hints = TranscriptionHints(
      title: book?.title,
      author: book?.author,
      names: [for (final e in await _db.entitiesOf(job.bookId)) e.name],
    );

    _activity('Transcribing Ch. ${job.chapterIdx + 1}');
    final rows = <TranscriptSegmentsCompanion>[];
    for (final (i, piece) in pieces.indexed) {
      final file = await _audioFile(job.bookId, piece.ino);
      if (!await file.exists()) throw Exception('Audio file missing');
      final segments = await engine.transcribeFile(
        AudioClip(file.path, startMs: piece.startMs, endMs: piece.endMs),
        tier: tier,
        hints: hints,
        onProgress: (pct) => _activity(
          'Transcribing Ch. ${job.chapterIdx + 1} · '
          '${(i * 100 + math.min(pct, 100)) ~/ pieces.length}%',
        ),
      );
      rows.addAll([
        for (final s in segments)
          TranscriptSegmentsCompanion(
            bookId: Value(job.bookId),
            chapterIdx: Value(job.chapterIdx),
            startMs: Value(piece.atMs + s.startMs),
            endMs: Value(piece.atMs + s.endMs),
            content: Value(s.text),
          ),
      ]);
    }
    if (rows.isEmpty && chapter.endMs - chapter.startMs > kMaxSilentMs) {
      throw Exception('Transcription produced no text');
    }
    await _db.insertSegments(rows);
  }
}
