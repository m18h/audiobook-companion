import 'package:freezed_annotation/freezed_annotation.dart';

part 'pipeline_state.freezed.dart';

enum StageState { done, active, waiting }

@freezed
abstract class PipelineStage with _$PipelineStage {
  const factory PipelineStage({
    required String label,
    required StageState state,
    required String note,
  }) = _PipelineStage;
}

@freezed
abstract class BookPipeline with _$BookPipeline {
  const factory BookPipeline({
    required String bookId,
    /// 0..100 overall.
    required double progress,
    required List<PipelineStage> stages,
    required String statusLine,
  }) = _BookPipeline;
}

@freezed
abstract class PipelineQueueState with _$PipelineQueueState {
  const factory PipelineQueueState({
    BookPipeline? current,
    @Default([]) List<String> upNextBookIds,
    @Default(false) bool paused,
  }) = _PipelineQueueState;
}
