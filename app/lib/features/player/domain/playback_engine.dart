/// One audio file of a book, on this device or streamed.
class EngineTrack {
  const EngineTrack({
    required this.uri,
    required this.durationMs,
    this.headers,
  });

  final Uri uri;
  final int durationMs;

  /// Auth for streamed files; null for local ones.
  final Map<String, String>? headers;
}

/// What the lock screen, notification and headset display show. Always the
/// book's own cover: chapter art would spoil.
class NowPlaying {
  const NowPlaying({
    required this.bookId,
    required this.title,
    required this.book,
    required this.author,
    required this.durationMs,
    this.coverUrl,
    this.coverHeaders,
  });

  final String bookId;
  final String title;
  final String book;
  final String author;
  final int durationMs;
  final String? coverUrl;
  final Map<String, String>? coverHeaders;
}

/// Controls outside the app (lock screen, notification, headset).
enum RemoteCommand { play, pause, back, forward }

enum EnginePhase { idle, loading, ready, completed }

/// Plays a book's files as one timeline. Positions are book positions.
abstract class PlaybackEngine {
  /// About twice a second while playing.
  Stream<int> get positions;

  /// Changes the engine makes itself too: a phone call pauses it.
  Stream<({bool playing, EnginePhase phase})> get states;

  /// The audio stopped arriving or can't be decoded.
  Stream<Object> get errors;

  Stream<RemoteCommand> get commands;

  Future<void> load(List<EngineTrack> tracks, int positionMs);
  Future<void> play();
  Future<void> pause();
  Future<void> seek(int positionMs);

  /// Unload and take the lock-screen controls down.
  Future<void> stop();
  Future<void> setSpeed(double speed);
  Future<void> setVolume(double volume);
  void show(NowPlaying item);
}

/// Splits a book position into (file, position in that file).
(int, int) locateInTracks(List<EngineTrack> tracks, int positionMs) {
  var start = 0;
  for (var i = 0; i < tracks.length; i++) {
    final end = start + tracks[i].durationMs;
    if (positionMs < end || i == tracks.length - 1) {
      return (i, positionMs - start < 0 ? 0 : positionMs - start);
    }
    start = end;
  }
  return (0, 0);
}
