// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What is playing and where. Owns the rules around the engine: sleep timer,
/// recording what was heard, unlocks, and recovering a lost stream.

@ProviderFor(PlayerController)
final playerControllerProvider = PlayerControllerProvider._();

/// What is playing and where. Owns the rules around the engine: sleep timer,
/// recording what was heard, unlocks, and recovering a lost stream.
final class PlayerControllerProvider
    extends $NotifierProvider<PlayerController, PlayerState> {
  /// What is playing and where. Owns the rules around the engine: sleep timer,
  /// recording what was heard, unlocks, and recovering a lost stream.
  PlayerControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playerControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playerControllerHash();

  @$internal
  @override
  PlayerController create() => PlayerController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlayerState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlayerState>(value),
    );
  }
}

String _$playerControllerHash() => r'98834f17a46dbfab5f216a84873dac9469d1baf6';

/// What is playing and where. Owns the rules around the engine: sleep timer,
/// recording what was heard, unlocks, and recovering a lost stream.

abstract class _$PlayerController extends $Notifier<PlayerState> {
  PlayerState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PlayerState, PlayerState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PlayerState, PlayerState>,
              PlayerState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
