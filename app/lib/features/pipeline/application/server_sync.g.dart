// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'server_sync.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Mirrors the Companion server into Drift so every existing reactive query
/// (queue, badges, entities, art) works unchanged: server books land as
/// `processor = server` companion rows with their jobs replaced wholesale,
/// and companion content arrives as rev-based deltas.
///
/// Content is book-level and NOT spoiler-gated on the wire — the gate stays
/// in this app's repository layer, exactly as for on-device processing.
///
/// Polls `/companion/status` every [_activeEvery] while server work is in flight,
/// [_idleEvery] otherwise; stops while the app is backgrounded.

@ProviderFor(ServerSync)
final serverSyncProvider = ServerSyncProvider._();

/// Mirrors the Companion server into Drift so every existing reactive query
/// (queue, badges, entities, art) works unchanged: server books land as
/// `processor = server` companion rows with their jobs replaced wholesale,
/// and companion content arrives as rev-based deltas.
///
/// Content is book-level and NOT spoiler-gated on the wire — the gate stays
/// in this app's repository layer, exactly as for on-device processing.
///
/// Polls `/companion/status` every [_activeEvery] while server work is in flight,
/// [_idleEvery] otherwise; stops while the app is backgrounded.
final class ServerSyncProvider
    extends $NotifierProvider<ServerSync, ServerQueueState> {
  /// Mirrors the Companion server into Drift so every existing reactive query
  /// (queue, badges, entities, art) works unchanged: server books land as
  /// `processor = server` companion rows with their jobs replaced wholesale,
  /// and companion content arrives as rev-based deltas.
  ///
  /// Content is book-level and NOT spoiler-gated on the wire — the gate stays
  /// in this app's repository layer, exactly as for on-device processing.
  ///
  /// Polls `/companion/status` every [_activeEvery] while server work is in flight,
  /// [_idleEvery] otherwise; stops while the app is backgrounded.
  ServerSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serverSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serverSyncHash();

  @$internal
  @override
  ServerSync create() => ServerSync();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ServerQueueState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ServerQueueState>(value),
    );
  }
}

String _$serverSyncHash() => r'a5c0c8b093fec83193061af5a8dba659ed05bf02';

/// Mirrors the Companion server into Drift so every existing reactive query
/// (queue, badges, entities, art) works unchanged: server books land as
/// `processor = server` companion rows with their jobs replaced wholesale,
/// and companion content arrives as rev-based deltas.
///
/// Content is book-level and NOT spoiler-gated on the wire — the gate stays
/// in this app's repository layer, exactly as for on-device processing.
///
/// Polls `/companion/status` every [_activeEvery] while server work is in flight,
/// [_idleEvery] otherwise; stops while the app is backgrounded.

abstract class _$ServerSync extends $Notifier<ServerQueueState> {
  ServerQueueState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ServerQueueState, ServerQueueState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ServerQueueState, ServerQueueState>,
              ServerQueueState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
