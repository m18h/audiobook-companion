import 'dart:async';

import '../domain/playback_engine.dart';

/// Silent engine for the demo dataset, which has no audio.
class SimulatedEngine implements PlaybackEngine {
  static const _tick = Duration(milliseconds: 500);

  final _positions = StreamController<int>.broadcast();
  final _states =
      StreamController<({bool playing, EnginePhase phase})>.broadcast();
  Timer? _timer;
  int _positionMs = 0;
  int _durationMs = 0;
  double _speed = 1;

  @override
  Stream<int> get positions => _positions.stream;
  @override
  Stream<({bool playing, EnginePhase phase})> get states => _states.stream;
  @override
  Stream<Object> get errors => const Stream.empty();
  @override
  Stream<RemoteCommand> get commands => const Stream.empty();

  @override
  Future<void> load(List<EngineTrack> tracks, int positionMs) async {
    _durationMs = tracks.fold(0, (sum, t) => sum + t.durationMs);
    _positionMs = positionMs;
  }

  @override
  Future<void> play() async {
    _timer ??= Timer.periodic(_tick, (_) {
      _positionMs += (_tick.inMilliseconds * _speed).round();
      final done = _positionMs >= _durationMs;
      if (done) _positionMs = _durationMs;
      _positions.add(_positionMs);
      if (done) _states.add((playing: true, phase: EnginePhase.completed));
    });
    _states.add((playing: true, phase: EnginePhase.ready));
  }

  @override
  Future<void> pause() async {
    _timer?.cancel();
    _timer = null;
    _states.add((playing: false, phase: EnginePhase.ready));
  }

  @override
  Future<void> seek(int positionMs) async => _positionMs = positionMs;
  @override
  Future<void> stop() => pause();
  @override
  Future<void> setSpeed(double speed) async => _speed = speed;
  @override
  Future<void> setVolume(double volume) async {}
  @override
  void show(NowPlaying item) {}
}
