import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../core/abs/abs_api.dart';
import '../../../core/abs/abs_dtos.dart';
import '../../../core/db/app_database.dart';
import '../../library/domain/book.dart';
import '../domain/playback_engine.dart';

/// `book_media.download`: `wanted` = asked for, not complete yet.
const kDownloadNone = 'none';
const kDownloadWanted = 'wanted';
const kDownloadDone = 'done';

List<AbsAudioFile> _decodeTracks(String json) => [
      for (final t in (jsonDecode(json) as List).cast<Map<String, dynamic>>())
        AbsAudioFile(
          ino: t['ino'] as String,
          index: t['index'] as int,
          durationMs: t['durationMs'] as int,
          ext: t['ext'] as String,
          sizeBytes: t['size'] as int,
        ),
    ];

int downloadBytes(String tracksJson) =>
    _decodeTracks(tracksJson).fold(0, (sum, t) => sum + t.sizeBytes);

/// Where a book's audio comes from: this device when downloaded, else the
/// server. Remembers files and chapters so a downloaded book works offline.
class MediaRepository {
  MediaRepository(
    this._db,
    this._api, {
    required this.baseUrl,
    required this.accessToken,
    Future<Directory> Function()? documents,
  }) : _documents = documents ?? getApplicationDocumentsDirectory;

  final AppDatabase _db;
  final AbsApi _api;
  final String baseUrl;
  final String? Function() accessToken;
  final Future<Directory> Function() _documents;

  /// Ready for the engine. Throws [AbsApiException] when the book isn't on
  /// this device and the server can't be reached.
  Future<List<EngineTrack>> tracksOf(String bookId) async {
    final saved = await _db.bookMediaOf(bookId);
    if (saved?.download == kDownloadDone) {
      final tracks = _decodeTracks(saved!.tracksJson);
      final files = [for (final t in tracks) await fileFor(bookId, t)];
      if (files.every((f) => f.existsSync())) {
        return [
          for (final (i, t) in tracks.indexed)
            EngineTrack(uri: files[i].uri, durationMs: t.durationMs),
        ];
      }
      // Files gone (device restore, storage cleanup): stream again.
      await _db.setDownload(bookId, kDownloadNone);
    }
    final tracks = await refresh(bookId);
    final access = accessToken();
    return [
      for (final t in tracks)
        EngineTrack(
          uri: Uri.parse(AbsApi.fileUrl(baseUrl, bookId, t.ino)),
          durationMs: t.durationMs,
          headers: access == null ? null : {'Authorization': 'Bearer $access'},
        ),
    ];
  }

  /// Read the book's files and chapters from the server and remember them.
  Future<List<AbsAudioFile>> refresh(String bookId) async {
    final item = await _api.item(bookId);
    if (item.audioFiles.isEmpty) {
      throw const AbsApiException(
          AbsFailureKind.invalid, 'This book has no audio files.');
    }
    await _db.putBookMedia(
      bookId,
      tracksJson: jsonEncode([
        for (final t in item.audioFiles)
          {
            'ino': t.ino,
            'index': t.index,
            'durationMs': t.durationMs,
            'ext': t.ext,
            'size': t.sizeBytes,
          },
      ]),
      chaptersJson: jsonEncode([
        for (final c in item.chapters) [c.title, c.startMs, c.endMs],
      ]),
    );
    return item.audioFiles;
  }

  /// Chapters as last seen on the server; empty when never seen.
  Future<List<Chapter>> savedChapters(String bookId) async {
    final saved = await _db.bookMediaOf(bookId);
    if (saved == null) return const [];
    return [
      for (final (i, c) in (jsonDecode(saved.chaptersJson) as List).indexed)
        Chapter(
          bookId: bookId,
          idx: i,
          title: (c as List)[0] as String,
          startMs: c[1] as int,
          endMs: c[2] as int,
          summary: '',
        ),
    ];
  }

  /// iOS picks the decoder by extension, so files keep theirs.
  Future<File> fileFor(String bookId, AbsAudioFile track) async {
    final dir = Directory('${(await _documents()).path}/books/$bookId/audio');
    await dir.create(recursive: true);
    final ext = RegExp(r'^\.\w+$').hasMatch(track.ext) ? track.ext : '.mp3';
    return File('${dir.path}/${track.ino}$ext');
  }

  File partFor(File file) => File('${file.path}.part');

  Future<void> deleteFiles(String bookId) async {
    final saved = await _db.bookMediaOf(bookId);
    if (saved == null) return;
    for (final t in _decodeTracks(saved.tracksJson)) {
      final file = await fileFor(bookId, t);
      for (final f in [file, partFor(file)]) {
        if (f.existsSync()) await f.delete();
      }
    }
  }
}
