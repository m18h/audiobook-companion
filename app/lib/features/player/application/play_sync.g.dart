// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'play_sync.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether listening on this device still has to reach Audiobookshelf.

@ProviderFor(unsyncedListening)
final unsyncedListeningProvider = UnsyncedListeningProvider._();

/// Whether listening on this device still has to reach Audiobookshelf.

final class UnsyncedListeningProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Whether listening on this device still has to reach Audiobookshelf.
  UnsyncedListeningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unsyncedListeningProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unsyncedListeningHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return unsyncedListening(ref);
  }
}

String _$unsyncedListeningHash() => r'890b325d5e7b2680f8b5197bd708306c836ef9b6';

/// Offline-first listening sync. Everything is written to this device first
/// and handed to ABS when it can be reached; ABS keeps whichever listening
/// happened last, and so does [ProgressController.mergeServer].

@ProviderFor(PlaySync)
final playSyncProvider = PlaySyncProvider._();

/// Offline-first listening sync. Everything is written to this device first
/// and handed to ABS when it can be reached; ABS keeps whichever listening
/// happened last, and so does [ProgressController.mergeServer].
final class PlaySyncProvider extends $NotifierProvider<PlaySync, void> {
  /// Offline-first listening sync. Everything is written to this device first
  /// and handed to ABS when it can be reached; ABS keeps whichever listening
  /// happened last, and so does [ProgressController.mergeServer].
  PlaySyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playSyncHash();

  @$internal
  @override
  PlaySync create() => PlaySync();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$playSyncHash() => r'969651d8173c39daccdebfabc0c1918ff19a2266';

/// Offline-first listening sync. Everything is written to this device first
/// and handed to ABS when it can be reached; ABS keeps whichever listening
/// happened last, and so does [ProgressController.mergeServer].

abstract class _$PlaySync extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
