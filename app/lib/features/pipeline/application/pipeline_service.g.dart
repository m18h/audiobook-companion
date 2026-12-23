// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pipeline_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(transcriptionEngine)
final transcriptionEngineProvider = TranscriptionEngineProvider._();

final class TranscriptionEngineProvider
    extends
        $FunctionalProvider<
          TranscriptionEngine,
          TranscriptionEngine,
          TranscriptionEngine
        >
    with $Provider<TranscriptionEngine> {
  TranscriptionEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'transcriptionEngineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transcriptionEngineHash();

  @$internal
  @override
  $ProviderElement<TranscriptionEngine> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TranscriptionEngine create(Ref ref) {
    return transcriptionEngine(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TranscriptionEngine value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TranscriptionEngine>(value),
    );
  }
}

String _$transcriptionEngineHash() =>
    r'ee665576ce0bfde2aac87f10c3cc39f228dda547';

/// Live, human-readable line about what the pipeline is doing right now
/// ("Transcribing Ch. 1 · 43%"). Drives the queue screen hero.

@ProviderFor(PipelineActivity)
final pipelineActivityProvider = PipelineActivityProvider._();

/// Live, human-readable line about what the pipeline is doing right now
/// ("Transcribing Ch. 1 · 43%"). Drives the queue screen hero.
final class PipelineActivityProvider
    extends $NotifierProvider<PipelineActivity, String?> {
  /// Live, human-readable line about what the pipeline is doing right now
  /// ("Transcribing Ch. 1 · 43%"). Drives the queue screen hero.
  PipelineActivityProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pipelineActivityProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pipelineActivityHash();

  @$internal
  @override
  PipelineActivity create() => PipelineActivity();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$pipelineActivityHash() => r'cc3e7e51ff0a1c6a456fba6c7eb699e90769f12f';

/// Live, human-readable line about what the pipeline is doing right now
/// ("Transcribing Ch. 1 · 43%"). Drives the queue screen hero.

abstract class _$PipelineActivity extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// User-facing "keep screen awake" hold (Queue screen toggle) — prevents
/// the screen locking, which on iOS suspends the app and freezes whisper.

@ProviderFor(ScreenAwake)
final screenAwakeProvider = ScreenAwakeProvider._();

/// User-facing "keep screen awake" hold (Queue screen toggle) — prevents
/// the screen locking, which on iOS suspends the app and freezes whisper.
final class ScreenAwakeProvider extends $NotifierProvider<ScreenAwake, bool> {
  /// User-facing "keep screen awake" hold (Queue screen toggle) — prevents
  /// the screen locking, which on iOS suspends the app and freezes whisper.
  ScreenAwakeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'screenAwakeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$screenAwakeHash();

  @$internal
  @override
  ScreenAwake create() => ScreenAwake();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$screenAwakeHash() => r'1ce92ebbb9df49ba663b179b24cc4de1dc7fda79';

/// User-facing "keep screen awake" hold (Queue screen toggle) — prevents
/// the screen locking, which on iOS suspends the app and freezes whisper.

abstract class _$ScreenAwake extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(PipelinePaused)
final pipelinePausedProvider = PipelinePausedProvider._();

final class PipelinePausedProvider
    extends $NotifierProvider<PipelinePaused, bool> {
  PipelinePausedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pipelinePausedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pipelinePausedHash();

  @$internal
  @override
  PipelinePaused create() => PipelinePaused();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$pipelinePausedHash() => r'0a0447827fb6c117cec57e5368783680e84cee37';

abstract class _$PipelinePaused extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(pipelineService)
final pipelineServiceProvider = PipelineServiceProvider._();

final class PipelineServiceProvider
    extends
        $FunctionalProvider<PipelineService, PipelineService, PipelineService>
    with $Provider<PipelineService> {
  PipelineServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pipelineServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pipelineServiceHash();

  @$internal
  @override
  $ProviderElement<PipelineService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PipelineService create(Ref ref) {
    return pipelineService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PipelineService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PipelineService>(value),
    );
  }
}

String _$pipelineServiceHash() => r'04d218acf9a2ba28084c7cb2e86df23e450d0b61';
