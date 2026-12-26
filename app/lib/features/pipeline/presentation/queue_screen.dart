import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/toast.dart';
import '../../../core/design_system/neo_tokens.dart';
import '../../../core/design_system/widgets/halftone.dart';
import '../../../core/design_system/widgets/neo_widgets.dart';
import '../../../core/utils/formats.dart';
import '../../../core/utils/mock_flags.dart';
import '../../library/application/library_providers.dart';
import '../../library/domain/book.dart';
import '../../library/presentation/widgets/cover_art.dart';
import '../application/pipeline_controller.dart';
import '../application/pipeline_providers.dart';
import '../application/pipeline_service.dart';
import '../application/server_sync.dart';
import '../domain/pipeline_state.dart';

class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pad = wide ? 32.0 : 16.0;
    // Server books process off-device: no keep-awake / iOS caveats.
    final onServer = !mockSignedIn &&
        ref.watch(realQueueViewProvider.select((v) => v.currentOnServer));
    final isIos = !kIsWeb && Platform.isIOS && !onServer;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(pad, 16, pad, 140),
          children: [
            Text('Queue', style: neo.display(26, weight: FontWeight.w700)),
            const SizedBox(height: 14),
            // Where processing runs + how transcription is accelerated.
            Row(children: [
              _ContextChip(
                  label: onServer ? 'On your Companion server' : 'On this device'),
              const SizedBox(width: 8),
              const _GpuChip(),
            ]),
            const SizedBox(height: 14),
            if (!onServer) ...[
              const _KeepAwakeRow(),
              const SizedBox(height: 16),
            ],
            if (mockSignedIn)
              const _MockQueueBody()
            else
              const _RealQueueBody(),
            if (isIos) ...[
              const SizedBox(height: 18),
              NeoCard(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'iOS processes while you listen or while the app is open. '
                  'Plug in and leave this screen open for fastest results.',
                  style: neo.body(12, color: neo.muted, height: 1.4),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// --- Real pipeline -------------------------------------------------------------

class _RealQueueBody extends ConsumerWidget {
  const _RealQueueBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final view = ref.watch(realQueueViewProvider);
    final server = ref.watch(serverSyncProvider);
    final onServer = view.currentOnServer;
    final paused =
        onServer ? server.paused : ref.watch(pipelinePausedProvider);
    final activity = onServer
        ? (server.reachable == false
            ? 'Server unreachable — retrying'
            : server.activity)
        : ref.watch(pipelineActivityProvider);
    final currentId = view.currentBookId;
    final book = currentId == null
        ? null
        : ref.watch(bookByIdProvider(currentId)).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (view.waitingForKey) ...[
          NeoCard(
            background: neo.ph,
            padding: const EdgeInsets.all(14),
            child: Text(
              onServer
                  ? 'Characters & places are waiting for a Gemini API key — '
                      'set COMPANION_GEMINI_API_KEY on your Companion server.'
                  : 'Characters & places are waiting for your Gemini API '
                      'key — add it in Settings.',
              style: neo.body(12, height: 1.4),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (currentId == null)
          NeoCard(
            child: Text(
              'Nothing processing. Open a book and tap Process.',
              style: neo.body(13, color: neo.muted),
            ),
          )
        else ...[
          NeoCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.push('/library/book/$currentId'),
                      child: SizedBox(
                        width: 56,
                        height: 72,
                        child: CoverArt(coverUrl: book?.coverUrl),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => context.push('/library/book/$currentId'),
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              book?.title ?? '…',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: neo.display(17, weight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              paused
                                  ? 'Paused'
                                  : activity ?? 'Waiting to start…',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: neo.body(
                                12,
                                color: paused ? neo.danger : neo.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Text(
                      '${(view.progress * 100).floor()}%',
                      style: neo.display(
                        26,
                        weight: FontWeight.w700,
                        color: neo.accentText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                NeoProgressBar(value: view.progress, height: 12),
                const SizedBox(height: 12),
                Row(
                  children: [
                    NeoButton(
                      label: paused ? 'Resume' : 'Pause',
                      style: NeoButtonStyle.outline,
                      onTap: onServer
                          ? () async {
                              try {
                                await ref
                                    .read(serverSyncProvider.notifier)
                                    .setPaused(!paused);
                              } catch (_) {
                                ref
                                    .read(toastControllerProvider.notifier)
                                    .show('Couldn’t reach the server');
                              }
                            }
                          : () => ref
                              .read(pipelinePausedProvider.notifier)
                              .toggle(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          NeoCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (final (type, label) in const [
                  (kJobDownload, 'Download audio'),
                  (kJobTranscribe, 'Transcribe'),
                  (kJobExtract, 'Find characters & places'),
                ])
                  Builder(
                    builder: (context) {
                      final (done, active, failed, total) =
                          view.stages[type] ?? (0, 0, 0, 0);
                      final state = total > 0 && done + failed == total
                          ? 'done'
                          : active > 0
                          ? 'active'
                          : 'waiting';
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: [
                            StatusDot(state: state),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                label,
                                style: neo.display(
                                  14,
                                  weight: FontWeight.w500,
                                  color: state == 'waiting'
                                      ? neo.muted
                                      : neo.ink,
                                ),
                              ),
                            ),
                            if (failed > 0) ...[
                              GestureDetector(
                                onTap: () => _showFailedErrors(
                                  context,
                                  label,
                                  view.failedJobs
                                      .where((j) => j.type == type)
                                      .toList(),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: neo.danger,
                                      width: 1.2,
                                    ),
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: Text(
                                    '$failed failed',
                                    style: neo.mono(10, color: neo.danger),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Text('$done of $total', style: neo.mono(10)),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
        if (view.upNextBookIds.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text('UP NEXT', style: neo.mono(10)),
          const SizedBox(height: 10),
          for (final id in view.upNextBookIds) _RealUpNextRow(bookId: id),
        ],
        if (view.failedBookIds.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text('FAILED', style: neo.mono(10)),
          const SizedBox(height: 10),
          for (final id in view.failedBookIds) _RealUpNextRow(bookId: id),
        ],
      ],
    );
  }
}

class _RealUpNextRow extends ConsumerWidget {
  const _RealUpNextRow({required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final book = ref.watch(bookByIdProvider(bookId)).value;
    final status = ref.watch(companionStatusProvider(bookId));
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: NeoCard(
        padding: const EdgeInsets.all(10),
        onTap: () => context.push('/library/book/$bookId'),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              height: 52,
              child: CoverArt(coverUrl: book?.coverUrl, borderRadius: 6),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book?.title ?? '…',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: neo.display(14, weight: FontWeight.w600),
                  ),
                  Text(
                    switch (status) {
                      CompanionStatus.failed =>
                        'Failed — retry from the book page',
                      _ => 'Queued',
                    },
                    style: neo.body(
                      11,
                      color: status == CompanionStatus.failed
                          ? neo.danger
                          : neo.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Error-detail popup: one row per failed chapter with its stored error.
void _showFailedErrors(BuildContext context, String stage, List<JobInfo> jobs) {
  final neo = context.neo;
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: neo.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: neo.ink, width: 1.5),
      ),
      title: Text(
        '$stage — failures',
        style: neo.display(17, weight: FontWeight.w600),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 420),
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: jobs.length,
            separatorBuilder: (_, _) =>
                Divider(color: neo.tickoff, height: 16, thickness: 1.2),
            itemBuilder: (_, i) {
              final j = jobs[i];
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 52,
                    child: Text(
                      'CH. ${j.chapterIdx + 1}',
                      style: neo.mono(10, color: neo.danger),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      j.error ?? 'Unknown error',
                      style: neo.body(12, height: 1.35),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text('Close', style: neo.body(14, weight: FontWeight.w600)),
        ),
      ],
    ),
  );
}

// --- Mock simulation (demo mode) -----------------------------------------------

class _MockQueueBody extends ConsumerWidget {
  const _MockQueueBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final queue = ref.watch(pipelineControllerProvider);
    final current = queue.current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (current != null) ...[
          _MockCurrentCard(queue: queue),
          const SizedBox(height: 16),
          NeoCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (final stage in current.stages)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        StatusDot(
                          state: switch (stage.state) {
                            StageState.done => 'done',
                            StageState.active => 'active',
                            StageState.waiting => 'waiting',
                          },
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            stage.label,
                            style: neo.display(
                              14,
                              weight: FontWeight.w500,
                              color: stage.state == StageState.waiting
                                  ? neo.muted
                                  : neo.ink,
                            ),
                          ),
                        ),
                        Text(stage.note, style: neo.mono(10)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ] else
          NeoCard(
            child: Text(
              'Nothing processing. Add a book from its detail page.',
              style: neo.body(13, color: neo.muted),
            ),
          ),
        const SizedBox(height: 22),
        Text('UP NEXT', style: neo.mono(10)),
        const SizedBox(height: 10),
        for (final id in queue.upNextBookIds) _MockUpNextRow(bookId: id),
      ],
    );
  }
}

class _MockCurrentCard extends ConsumerWidget {
  const _MockCurrentCard({required this.queue});

  final PipelineQueueState queue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final current = queue.current!;
    final book = ref.watch(bookByIdProvider(current.bookId)).value;
    return NeoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 56,
                height: 72,
                child: HalftonePanel(pitch: 8, borderRadius: 8),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book?.title ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: neo.display(17, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      current.statusLine,
                      style: neo.body(
                        12,
                        color: queue.paused ? neo.danger : neo.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${current.progress.floor()}%',
                style: neo.display(
                  26,
                  weight: FontWeight.w700,
                  color: neo.accentText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          NeoProgressBar(value: current.progress / 100, height: 12),
          const SizedBox(height: 12),
          Row(
            children: [
              NeoButton(
                label: queue.paused ? 'Resume' : 'Pause',
                style: NeoButtonStyle.outline,
                onTap: () =>
                    ref.read(pipelineControllerProvider.notifier).togglePause(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MockUpNextRow extends ConsumerWidget {
  const _MockUpNextRow({required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final book = ref.watch(bookByIdProvider(bookId)).value;
    if (book == null) return const SizedBox.shrink();
    final status = switch (book.companionStatus) {
      CompanionStatus.paused => 'Paused · transcribed 18%',
      CompanionStatus.queued => 'Queued · ${fmtDuration(book.durationMs)}',
      _ => '',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: NeoCard(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            const SizedBox(
              width: 40,
              height: 52,
              child: HalftonePanel(pitch: 8, borderRadius: 6),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: neo.display(14, weight: FontWeight.w600),
                  ),
                  Text(status, style: neo.body(11, color: neo.muted)),
                ],
              ),
            ),
            Icon(Icons.drag_handle, size: 18, color: neo.muted),
          ],
        ),
      ),
    );
  }
}

/// Keep the screen awake while watching the queue — locking the screen
/// suspends the app on iOS, which freezes an in-flight transcription.
class _KeepAwakeRow extends ConsumerWidget {
  const _KeepAwakeRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final awake = ref.watch(screenAwakeProvider);
    return NeoCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Keep screen awake',
                  style: neo.display(14, weight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  'A locked screen pauses processing on iPhone.',
                  style: neo.body(11, color: neo.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          NeoToggle(
            value: awake,
            onChanged: (_) => ref.read(screenAwakeProvider.notifier).toggle(),
          ),
        ],
      ),
    );
  }
}

/// Shows whether whisper runs GPU-accelerated on this device. On Android
/// the verdict comes from the one-time Vulkan probe (untested → GPU/CPU).
class _GpuChip extends ConsumerWidget {
  const _GpuChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final support = ref.watch(gpuSupportProvider).value;
    if (support == null) return const SizedBox.shrink();
    final label = switch (support) {
      GpuSupport.server => 'Server · whisper.cpp',
      GpuSupport.serverCloud => 'Server · Gemini',
      GpuSupport.metal => 'Fast · Metal GPU',
      GpuSupport.vulkan => 'Fast · Vulkan GPU',
      GpuSupport.cloud => 'Cloud · Gemini',
      GpuSupport.cpuOnly => 'CPU only',
      GpuSupport.untested => 'GPU untested',
    };
    return _ContextChip(label: label);
  }
}

class _ContextChip extends StatelessWidget {
  const _ContextChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: neo.card,
        borderRadius: BorderRadius.circular(8),
        border: neo.border(1.2),
      ),
      child: Text(label, style: neo.mono(10, color: neo.ink)),
    );
  }
}
