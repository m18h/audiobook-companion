import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:just_audio/just_audio.dart';

import '../domain/playback_engine.dart';

/// Real playback: just_audio for sound, audio_service for background life
/// and the system's media controls.
class JustAudioEngine implements PlaybackEngine {
  JustAudioEngine._(this._controls) {
    _player.playerStateStream.listen((_) => _publishState());
    _player.playbackEventStream.listen((_) => _publishState(),
        onError: (Object _) {}); // reported by errorStream
  }

  /// Call once, before the app runs.
  static Future<JustAudioEngine> create({required int skipSeconds}) async {
    final skip = Duration(seconds: skipSeconds);
    final controls = await AudioService.init(
      builder: _SystemControls.new,
      config: AudioServiceConfig(
        androidNotificationChannelId: 'companion_playback',
        androidNotificationChannelName: 'Playback',
        androidNotificationIcon: 'drawable/ic_launcher_monochrome',
        androidStopForegroundOnPause: true,
        rewindInterval: skip,
        fastForwardInterval: skip,
      ),
    );
    final session = await AudioSession.instance;
    // Speech: pause (not duck) when a notification or navigation talks.
    await session.configure(const AudioSessionConfiguration.speech());
    return JustAudioEngine._(controls);
  }

  // Headers go straight to the platform player: the alternative is a
  // cleartext proxy on localhost.
  final _player = AudioPlayer(useProxyForRequestHeaders: false);
  final _SystemControls _controls;
  List<EngineTrack> _tracks = const [];
  String? _shownBook;

  int get _positionMs {
    var start = 0;
    final index = _player.currentIndex ?? 0;
    for (var i = 0; i < index && i < _tracks.length; i++) {
      start += _tracks[i].durationMs;
    }
    return start + _player.position.inMilliseconds;
  }

  @override
  late final Stream<int> positions = _player
      .createPositionStream(
        minPeriod: const Duration(milliseconds: 500),
        maxPeriod: const Duration(milliseconds: 500),
      )
      .map((_) => _positionMs)
      .asBroadcastStream();

  @override
  late final Stream<({bool playing, EnginePhase phase})> states =
      // The state as it is now: events can arrive after a newer play/pause.
      _player.playerStateStream
          .map((_) => (
                playing: _player.playing,
                phase: _phase(_player.processingState),
              ))
          .asBroadcastStream();

  @override
  Stream<Object> get errors => _player.errorStream;

  @override
  Stream<RemoteCommand> get commands => _controls.commands.stream;

  static EnginePhase _phase(ProcessingState s) => switch (s) {
        ProcessingState.idle => EnginePhase.idle,
        ProcessingState.loading ||
        ProcessingState.buffering =>
          EnginePhase.loading,
        ProcessingState.ready => EnginePhase.ready,
        ProcessingState.completed => EnginePhase.completed,
      };

  @override
  Future<void> load(List<EngineTrack> tracks, int positionMs) async {
    _tracks = tracks;
    final (index, offset) = locateInTracks(tracks, positionMs);
    await _player.setAudioSources(
      [for (final t in tracks) AudioSource.uri(t.uri, headers: t.headers)],
      initialIndex: index,
      initialPosition: Duration(milliseconds: offset),
    );
  }

  @override
  Future<void> play() async {
    // The player's future ends with playback, not with its start.
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(int positionMs) {
    final (index, offset) = locateInTracks(_tracks, positionMs);
    return _player.seek(Duration(milliseconds: offset), index: index);
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    _tracks = const [];
    _shownBook = null;
    _controls.mediaItem.add(null);
    await _controls.end();
  }

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  void show(NowPlaying item) {
    final art = _shownBook == item.bookId
        ? _controls.mediaItem.value?.artUri
        : null;
    _shownBook = item.bookId;
    final media = MediaItem(
      id: item.bookId,
      title: item.title,
      album: item.book,
      artist: item.author,
      duration: Duration(milliseconds: item.durationMs),
      artUri: art,
    );
    _controls.mediaItem.add(media);
    final url = item.coverUrl;
    if (art != null || url == null) return;
    // As a local file: a media item is visible to other apps, so it must not
    // carry the token the cover needs.
    unawaited(DefaultCacheManager()
        .getSingleFile(url, headers: item.coverHeaders ?? const {})
        .then((file) {
      final now = _controls.mediaItem.value;
      if (now?.id == item.bookId) {
        _controls.mediaItem.add(now!.copyWith(artUri: file.uri));
      }
    }, onError: (Object _) {})); // no cover offline: controls still work
  }

  void _publishState() {
    if (_tracks.isEmpty) return;
    final playing = _player.playing;
    _controls.playbackState.add(PlaybackState(
      controls: [
        MediaControl.rewind,
        playing ? MediaControl.pause : MediaControl.play,
        MediaControl.fastForward,
      ],
      androidCompactActionIndices: const [0, 1, 2],
      processingState: switch (_player.processingState) {
        ProcessingState.idle => AudioProcessingState.idle,
        ProcessingState.loading => AudioProcessingState.loading,
        ProcessingState.buffering => AudioProcessingState.buffering,
        ProcessingState.ready => AudioProcessingState.ready,
        ProcessingState.completed => AudioProcessingState.completed,
      },
      playing: playing,
      updatePosition: Duration(milliseconds: _positionMs),
      speed: _player.speed,
    ));
  }
}

class _SystemControls extends BaseAudioHandler {
  final commands = StreamController<RemoteCommand>.broadcast();

  @override
  Future<void> play() async => commands.add(RemoteCommand.play);
  @override
  Future<void> pause() async => commands.add(RemoteCommand.pause);
  @override
  Future<void> stop() async => commands.add(RemoteCommand.pause);
  @override
  Future<void> rewind() async => commands.add(RemoteCommand.back);
  @override
  Future<void> fastForward() async => commands.add(RemoteCommand.forward);

  // Headset double/triple press: a short skip. A chapter jump would unseal
  // everything in between.
  @override
  Future<void> skipToNext() async => commands.add(RemoteCommand.forward);
  @override
  Future<void> skipToPrevious() async => commands.add(RemoteCommand.back);

  Future<void> end() => super.stop();
}
