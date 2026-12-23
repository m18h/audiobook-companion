import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/mock_flags.dart';
import '../../library/data/mock_library.dart';
import '../domain/pipeline_state.dart';

part 'pipeline_controller.g.dart';

/// Simulated processing queue, ticking like the prototype (+0.08 %/s).
/// Replaced by the real job scheduler when the pipeline lands.
@Riverpod(keepAlive: true)
class PipelineController extends _$PipelineController {
  Timer? _timer;
  double _progress = 62;
  bool _paused = false;

  @override
  PipelineQueueState build() {
    // Real mode: nothing is processing until the actual pipeline lands —
    // the simulation only runs against the mock dataset.
    if (!mockSignedIn) return const PipelineQueueState();
    ref.onDispose(() => _timer?.cancel());
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    return _compose();
  }

  void _tick() {
    if (_paused || _progress >= 100) return;
    _progress = (_progress + 0.08).clamp(0, 100);
    state = _compose();
  }

  void togglePause() {
    _paused = !_paused;
    state = _compose();
  }

  PipelineQueueState _compose() {
    final isPaused = _paused;
    final drawn = (_progress / 100 * 24).floor();
    final portraitsActive = drawn >= 20;
    return PipelineQueueState(
      paused: isPaused,
      current: BookPipeline(
        bookId: MockLibrary.saltCartographerId,
        progress: _progress,
        statusLine: isPaused
            ? 'Paused'
            : portraitsActive
                ? 'Drawing portraits · chapters done'
                : 'Drawing chapter ${(drawn + 1).clamp(1, 24)} of 24',
        stages: [
          const PipelineStage(
              label: 'Download audio', state: StageState.done, note: '612 MB'),
          const PipelineStage(
              label: 'Transcribe', state: StageState.done, note: '14h 20m'),
          const PipelineStage(
              label: 'Find characters & places',
              state: StageState.done,
              note: '8 · 6'),
          PipelineStage(
            label: 'Draw chapters',
            state: drawn >= 24 ? StageState.done : StageState.active,
            note: '$drawn of 24',
          ),
          PipelineStage(
            label: 'Draw portraits',
            state: portraitsActive ? StageState.active : StageState.waiting,
            note: portraitsActive ? '3 of 8' : 'waiting',
          ),
        ],
      ),
      upNextBookIds: const [
        'bk-under-ninety-bridges',
        'bk-a-quiet-orbit',
        'bk-harbourlight',
      ],
    );
  }
}
