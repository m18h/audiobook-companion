import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/db/app_database.dart' show kProcessorServer;
import '../../../core/db/db_provider.dart';
import '../../../core/utils/mock_flags.dart';
import '../../library/application/library_providers.dart';
import '../../library/domain/book.dart';
import '../../player/application/progress_controller.dart';
import '../../settings/application/settings_controller.dart';
import '../../transcription/data/whisper_metal_engine.dart';
import '../../transcription/data/whisper_vulkan_engine.dart';
import 'pipeline_service.dart';
import 'server_sync.dart';

part 'pipeline_providers.g.dart';

CompanionStatus statusFromString(String? s) => switch (s) {
      'queued' => CompanionStatus.queued,
      'processing' => CompanionStatus.processing,
      'paused' => CompanionStatus.paused,
      'ready' => CompanionStatus.ready,
      'failed' => CompanionStatus.failed,
      _ => CompanionStatus.none,
    };

/// Pipeline status per book — DB-backed for real books, mock dataset flag
/// in demo mode.
@riverpod
CompanionStatus companionStatus(Ref ref, String bookId) {
  if (mockSignedIn) {
    return ref.watch(bookByIdProvider(bookId)).value?.companionStatus ??
        CompanionStatus.none;
  }
  final status = ref.watch(_companionRowProvider(bookId)).value;
  return statusFromString(status);
}

@riverpod
Stream<String?> _companionRow(Ref ref, String bookId) => ref
    .watch(appDatabaseProvider)
    .watchCompanionBook(bookId)
    .map((row) => row?.status);

/// Light projections so Drift row types stay out of provider signatures
/// (riverpod_generator can't encode them).
class JobInfo {
  const JobInfo(this.bookId, this.chapterIdx, this.type, this.state,
      [this.attempt = 0, this.error]);

  final String bookId;
  final int chapterIdx;
  final String type;
  final String state;
  final int attempt;
  final String? error;

  /// Mid-retry backoff counts as active — the stage dot shouldn't flicker
  /// off between attempts.
  bool get isActive => state == 'running' || (state == 'pending' && attempt > 0);
}

class CompanionInfo {
  const CompanionInfo(this.bookId, this.status, this.updatedAt, this.onServer);

  final String bookId;
  final String status;
  final int updatedAt;

  /// Processed by the Companion server (this row is a mirror).
  final bool onServer;
}

@riverpod
Stream<List<JobInfo>> _bookJobs(Ref ref, String bookId) =>
    ref.watch(appDatabaseProvider).watchJobs(bookId).map((rows) =>
        [for (final j in rows) JobInfo(j.bookId, j.chapterIdx, j.type, j.state, j.attempt, j.error)]);

class JobProgress {
  const JobProgress(this.done, this.total);

  final int done;
  final int total;
}

/// done/total jobs — 0/0 when nothing enqueued.
@riverpod
JobProgress bookJobProgress(Ref ref, String bookId) {
  final jobs = ref.watch(_bookJobsProvider(bookId)).value ?? const [];
  return JobProgress(
      jobs.where((j) => j.state == 'done').length, jobs.length);
}

/// Assembled queue view for the real pipeline.
class RealQueueView {
  const RealQueueView({
    required this.currentBookId,
    required this.progress,
    required this.stages,
    required this.upNextBookIds,
    required this.waitingForKey,
    required this.failedBookIds,
    this.currentOnServer = false,
    this.failedJobs = const [],
  });

  /// The current book runs on the Companion server — pause/activity/key
  /// state come from the server, not this device.
  final bool currentOnServer;

  /// Failed jobs of the current book, for the error-detail popup.
  final List<JobInfo> failedJobs;

  final String? currentBookId;

  /// 0..1 across the current book's jobs.
  final double progress;

  /// type → (done, active, failed, total) per stage of the current book.
  final Map<String, (int, int, int, int)> stages;
  final List<String> upNextBookIds;

  /// Jobs of the CURRENT book's processor wait for a Gemini key (this
  /// device's key, or the server's when [currentOnServer]).
  final bool waitingForKey;
  final List<String> failedBookIds;
}

@riverpod
Stream<List<CompanionInfo>> _allCompanionRows(Ref ref) => ref
    .watch(appDatabaseProvider)
    .watchAllCompanionBooks()
    .map((rows) => [
          for (final r in rows)
            CompanionInfo(r.bookId, r.status, r.updatedAt,
                r.processor == kProcessorServer),
        ]);

@riverpod
Stream<List<JobInfo>> _allJobs(Ref ref) =>
    ref.watch(appDatabaseProvider).watchAllJobs().map((rows) =>
        [for (final j in rows) JobInfo(j.bookId, j.chapterIdx, j.type, j.state, j.attempt, j.error)]);

@riverpod
RealQueueView realQueueView(Ref ref) {
  final rows = ref.watch(_allCompanionRowsProvider).value ?? const [];
  final jobs = ref.watch(_allJobsProvider).value ?? const [];

  // Stable order: processing before queued, then by book id (updatedAt
  // changes on every status write and made the "current" card jump).
  final active = rows
      .where((r) => r.status == 'processing' || r.status == 'queued')
      .toList()
    ..sort((a, b) {
      final s = (a.status == 'processing' ? 0 : 1)
          .compareTo(b.status == 'processing' ? 0 : 1);
      return s != 0 ? s : a.bookId.compareTo(b.bookId);
    });
  final current = active.firstOrNull;
  final currentJobs =
      jobs.where((j) => j.bookId == current?.bookId).toList();

  final stages = <String, (int, int, int, int)>{};
  for (final type in kJobOrder) {
    final ofType = currentJobs.where((j) => j.type == type);
    stages[type] = (
      ofType.where((j) => j.state == 'done').length,
      ofType.where((j) => j.isActive).length,
      ofType.where((j) => j.state == 'failed').length,
      ofType.length,
    );
  }

  // Weight the overall bar by how long each stage actually takes, so cheap
  // downloads can't inflate it (49 downloads ≠ 49 transcriptions).
  const weights = {kJobDownload: 1.0, kJobTranscribe: 8.0, kJobExtract: 2.0};
  var weightDone = 0.0, weightTotal = 0.0;
  for (final j in currentJobs) {
    final w = weights[j.type] ?? 1.0;
    weightTotal += w;
    if (j.state == 'done') weightDone += w;
  }

  // Nothing running: where the next book would go.
  final bool onServer = current?.onServer ??
      ref.watch(settingsControllerProvider.select((s) => s.viaCompanion));
  final sameProcessor = {
    for (final r in rows)
      if (r.onServer == onServer) r.bookId,
  };
  return RealQueueView(
    currentBookId: current?.bookId,
    currentOnServer: onServer,
    progress: weightTotal == 0 ? 0 : weightDone / weightTotal,
    stages: stages,
    upNextBookIds: active.skip(1).map((r) => r.bookId).toList(),
    waitingForKey: jobs.any(
        (j) => j.state == 'waitingKey' && sameProcessor.contains(j.bookId)),
    failedBookIds:
        rows.where((r) => r.status == 'failed').map((r) => r.bookId).toList(),
    failedJobs: currentJobs.where((j) => j.state == 'failed').toList()
      ..sort((a, b) => a.chapterIdx.compareTo(b.chapterIdx)),
  );
}

/// How transcription runs for the current queue — for the queue-screen chip.
enum GpuSupport { server, serverCloud, metal, vulkan, cloud, cpuOnly, untested }

@riverpod
Future<GpuSupport> gpuSupport(Ref ref) async {
  if (ref.watch(realQueueViewProvider.select((v) => v.currentOnServer))) {
    final transcriber =
        ref.watch(serverSyncProvider.select((s) => s.transcriber));
    return transcriber == 'gemini'
        ? GpuSupport.serverCloud
        : GpuSupport.server;
  }
  final engine = ref.watch(transcriptionEngineProvider);
  if (!kIsWeb && Platform.isIOS) {
    return engine is WhisperMetalEngine ? GpuSupport.metal : GpuSupport.cpuOnly;
  }
  if (!kIsWeb && Platform.isAndroid) {
    // The verdict settles during the first transcription's probe — watching
    // the activity line re-reads it as the pipeline moves.
    ref.watch(pipelineActivityProvider);
    final settings = ref.watch(settingsControllerProvider);
    final prefs = await SharedPreferences.getInstance();
    final verdict = prefs.getString(WhisperVulkanEngine.kVerdictPref);
    if (verdict == 'cpu' &&
        settings.cloudTranscription &&
        settings.geminiKeySet) {
      return GpuSupport.cloud;
    }
    return switch (verdict) {
      'gpu' => GpuSupport.vulkan,
      'cpu' => GpuSupport.cpuOnly,
      _ => GpuSupport.untested,
    };
  }
  return GpuSupport.cpuOnly;
}

/// Chapter transcript excerpt (chapter page) — DB for real books, the mock
/// repository's synthesized lines in demo mode.
class ExcerptLine {
  const ExcerptLine(this.startMs, this.text);

  final int startMs;
  final String text;
}

@riverpod
Future<List<ExcerptLine>> _excerptLines(
    Ref ref, String bookId, int chapterIdx) async {
  final segments = await ref
      .watch(appDatabaseProvider)
      .segmentsOfChapter(bookId, chapterIdx);
  // A few lines from early in the chapter, spread out a little; short
  // chapters just show their first lines.
  final picks = <ExcerptLine>[];
  for (var i = 2; i < segments.length && picks.length < 3; i += 6) {
    picks.add(ExcerptLine(segments[i].startMs, segments[i].content));
  }
  if (picks.isEmpty) {
    picks.addAll(segments
        .take(3)
        .map((s) => ExcerptLine(s.startMs, s.content)));
  }
  return picks;
}

/// The lines of [_excerptLines] that were heard already.
@riverpod
List<ExcerptLine> chapterExcerpt(Ref ref, String bookId, int chapterIdx) {
  if (mockSignedIn) return const [];
  final lines =
      ref.watch(_excerptLinesProvider(bookId, chapterIdx)).value ?? const [];
  final gated =
      ref.watch(settingsControllerProvider.select((s) => s.spoilerProtection));
  final heard = ref.watch(bookProgressProvider(bookId).select(
      (p) => lines.where((l) => !gated || l.startMs <= p.furthestMs).length));
  return lines.sublist(0, heard);
}
