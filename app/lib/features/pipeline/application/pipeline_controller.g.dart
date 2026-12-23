// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pipeline_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Simulated processing queue, ticking like the prototype (+0.08 %/s).
/// Replaced by the real job scheduler when the pipeline lands.

@ProviderFor(PipelineController)
final pipelineControllerProvider = PipelineControllerProvider._();

/// Simulated processing queue, ticking like the prototype (+0.08 %/s).
/// Replaced by the real job scheduler when the pipeline lands.
final class PipelineControllerProvider
    extends $NotifierProvider<PipelineController, PipelineQueueState> {
  /// Simulated processing queue, ticking like the prototype (+0.08 %/s).
  /// Replaced by the real job scheduler when the pipeline lands.
  PipelineControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pipelineControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pipelineControllerHash();

  @$internal
  @override
  PipelineController create() => PipelineController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PipelineQueueState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PipelineQueueState>(value),
    );
  }
}

String _$pipelineControllerHash() =>
    r'67baf14c758d0133ced5d1cdf6b901dac250cda7';

/// Simulated processing queue, ticking like the prototype (+0.08 %/s).
/// Replaced by the real job scheduler when the pipeline lands.

abstract class _$PipelineController extends $Notifier<PipelineQueueState> {
  PipelineQueueState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PipelineQueueState, PipelineQueueState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PipelineQueueState, PipelineQueueState>,
              PipelineQueueState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
