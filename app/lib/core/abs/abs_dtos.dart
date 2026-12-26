/// DTOs for the Audiobookshelf API (verified against server v2.37.x).
/// All media times are Float seconds on the wire → converted to ms ints here;
/// wall-clock timestamps are already ms ints. IDs are opaque strings.
library;

int secToMs(num? seconds) => ((seconds ?? 0) * 1000).round();

class AbsLoginResult {
  const AbsLoginResult({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.username,
    required this.mediaProgress,
    required this.defaultLibraryId,
  });

  final String accessToken;
  final String? refreshToken;
  final String userId;
  final String username;
  final List<AbsMediaProgress> mediaProgress;
  final String? defaultLibraryId;

  factory AbsLoginResult.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>? ?? const {};
    // New servers: user.accessToken (+refreshToken with x-return-tokens).
    // Legacy fallback: user.token (non-expiring).
    final access = (user['accessToken'] ?? user['token']) as String?;
    if (access == null || access.isEmpty) {
      throw const FormatException('login response contained no token');
    }
    return AbsLoginResult(
      accessToken: access,
      refreshToken: user['refreshToken'] as String?,
      userId: user['id'] as String? ?? '',
      username: user['username'] as String? ?? '',
      defaultLibraryId: json['userDefaultLibraryId'] as String?,
      mediaProgress: AbsMediaProgress.listOf(user),
    );
  }
}

/// Listening done on this device, in the shape ABS takes offline sessions
/// (`POST /api/session/local-all`).
class AbsLocalSession {
  const AbsLocalSession({
    required this.id,
    required this.libraryItemId,
    required this.startMs,
    required this.currentMs,
    required this.listenedMs,
    required this.startedAt,
    required this.updatedAt,
  });

  final String id;
  final String libraryItemId;

  /// Book positions where the session began and is now.
  final int startMs;
  final int currentMs;

  /// Real time spent listening.
  final int listenedMs;

  /// ms since epoch.
  final int startedAt;
  final int updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'libraryItemId': libraryItemId,
        'mediaType': 'book',
        'playMethod': 3, // LOCAL
        'mediaPlayer': 'just_audio',
        'startTime': startMs / 1000,
        'currentTime': currentMs / 1000,
        'timeListening': listenedMs / 1000,
        'startedAt': startedAt,
        'updatedAt': updatedAt,
      };
}

class AbsMediaProgress {
  /// Everything in an ABS user object.
  static List<AbsMediaProgress> listOf(Map<String, dynamic> user) => [
        for (final p in (user['mediaProgress'] as List? ?? const []))
          AbsMediaProgress.fromJson(p as Map<String, dynamic>),
      ];

  const AbsMediaProgress({
    required this.libraryItemId,
    required this.currentTimeMs,
    required this.durationMs,
    required this.isFinished,
    required this.lastUpdate,
  });

  final String libraryItemId;
  final int currentTimeMs;
  final int durationMs;
  final bool isFinished;

  /// ms since epoch.
  final int lastUpdate;

  factory AbsMediaProgress.fromJson(Map<String, dynamic> json) =>
      AbsMediaProgress(
        libraryItemId: json['libraryItemId'] as String? ?? '',
        currentTimeMs: secToMs(json['currentTime'] as num?),
        durationMs: secToMs(json['duration'] as num?),
        isFinished: json['isFinished'] as bool? ?? false,
        lastUpdate: (json['lastUpdate'] as num?)?.toInt() ?? 0,
      );
}

class AbsLibrary {
  const AbsLibrary({required this.id, required this.name, required this.mediaType});

  final String id;
  final String name;

  /// 'book' | 'podcast'
  final String mediaType;

  bool get isBookLibrary => mediaType == 'book';

  factory AbsLibrary.fromJson(Map<String, dynamic> json) => AbsLibrary(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        mediaType: json['mediaType'] as String? ?? 'book',
      );
}

/// Minified library item (from the items list).
class AbsItemSummary {
  const AbsItemSummary({
    required this.id,
    required this.title,
    required this.authorName,
    required this.seriesName,
    required this.durationMs,
    required this.updatedAt,
    this.seriesNum,
  });

  final String id;
  final String title;
  final String authorName;
  final String? seriesName;
  final int? seriesNum;
  final int durationMs;
  final int updatedAt;

  /// ABS flattens series as `"Name #sequence"` (multi-series joined by
  /// `", "`). Split it so grouping works and the badge gets its number.
  static (String?, int?) parseSeriesName(String? raw) {
    if (raw == null || raw.isEmpty) return (null, null);
    final first = raw.split(', ').first.trim();
    final m = RegExp(r'^(.*?)(?:\s+#([\d.]+))?$').firstMatch(first);
    final name = m?.group(1)?.trim();
    if (name == null || name.isEmpty) return (null, null);
    final seq = m?.group(2);
    return (name, seq == null ? null : double.tryParse(seq)?.round());
  }

  factory AbsItemSummary.fromJson(Map<String, dynamic> json) {
    final media = json['media'] as Map<String, dynamic>? ?? const {};
    final meta = media['metadata'] as Map<String, dynamic>? ?? const {};
    final (seriesName, seriesNum) =
        parseSeriesName(meta['seriesName'] as String?);
    return AbsItemSummary(
      id: json['id'] as String,
      title: meta['title'] as String? ?? 'Untitled',
      authorName: meta['authorName'] as String? ?? '',
      seriesName: seriesName,
      seriesNum: seriesNum,
      durationMs: secToMs(media['duration'] as num?),
      updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
    );
  }
}

class AbsChapter {
  const AbsChapter({
    required this.idx,
    required this.title,
    required this.startMs,
    required this.endMs,
  });

  final int idx;
  final String title;
  final int startMs;
  final int endMs;

  factory AbsChapter.fromJson(Map<String, dynamic> json, int fallbackIdx) =>
      AbsChapter(
        idx: (json['id'] as num?)?.toInt() ?? fallbackIdx,
        title: json['title'] as String? ?? 'Chapter ${fallbackIdx + 1}',
        startMs: secToMs(json['start'] as num?),
        endMs: secToMs(json['end'] as num?),
      );
}

class AbsAudioFile {
  const AbsAudioFile({
    required this.ino,
    required this.index,
    required this.durationMs,
    this.ext = '',
    this.sizeBytes = 0,
  });

  /// Inode id — the path segment for /api/items/{id}/file/{ino}.
  final String ino;

  /// 1-based track index.
  final int index;
  final int durationMs;

  /// File extension with its dot (`.m4b`); iOS needs it to play a local file.
  final String ext;
  final int sizeBytes;

  factory AbsAudioFile.fromJson(Map<String, dynamic> json) {
    final file = json['metadata'] as Map<String, dynamic>? ?? const {};
    return AbsAudioFile(
      ino: '${json['ino']}',
      index: (json['index'] as num?)?.toInt() ?? 0,
      durationMs: secToMs(json['duration'] as num?),
      ext: file['ext'] as String? ?? '',
      sizeBytes: (file['size'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Expanded single item.
class AbsItemDetail {
  const AbsItemDetail({
    required this.summary,
    required this.chapters,
    required this.description,
    required this.seriesSequence,
    this.audioFiles = const [],
  });

  final AbsItemSummary summary;
  final List<AbsChapter> chapters;
  final String? description;

  /// From media.metadata.series[0].sequence (String on the wire).
  final int? seriesSequence;

  /// Sorted by track index.
  final List<AbsAudioFile> audioFiles;

  factory AbsItemDetail.fromJson(Map<String, dynamic> json) {
    final media = json['media'] as Map<String, dynamic>? ?? const {};
    final meta = media['metadata'] as Map<String, dynamic>? ?? const {};
    final seriesList = meta['series'] as List? ?? const [];
    int? sequence;
    String? seriesName;
    if (seriesList.isNotEmpty) {
      final s = seriesList.first as Map<String, dynamic>;
      seriesName = s['name'] as String?;
      sequence = int.tryParse('${s['sequence'] ?? ''}'.split('.').first);
    }
    final chaptersJson = media['chapters'] as List? ?? const [];
    final audioFiles = [
      for (final f in (media['audioFiles'] as List? ?? const [])
          .cast<Map<String, dynamic>>())
        // Files excluded in ABS are not part of the book's timeline.
        if (f['exclude'] != true) AbsAudioFile.fromJson(f),
    ]..sort((a, b) => a.index.compareTo(b.index));
    final (fallbackName, fallbackNum) =
        AbsItemSummary.parseSeriesName(meta['seriesName'] as String?);
    return AbsItemDetail(
      summary: AbsItemSummary(
        id: json['id'] as String,
        title: meta['title'] as String? ?? 'Untitled',
        authorName: _authorName(meta),
        seriesName: seriesName ?? fallbackName,
        seriesNum: sequence ?? fallbackNum,
        durationMs: secToMs(media['duration'] as num?),
        updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
      ),
      chapters: [
        for (var i = 0; i < chaptersJson.length; i++)
          AbsChapter.fromJson(chaptersJson[i] as Map<String, dynamic>, i),
      ],
      description: meta['description'] as String?,
      seriesSequence: sequence,
      audioFiles: audioFiles,
    );
  }

  static String _authorName(Map<String, dynamic> meta) {
    final flat = meta['authorName'] as String?;
    if (flat != null && flat.isNotEmpty) return flat;
    final authors = meta['authors'] as List? ?? const [];
    return authors
        .map((a) => (a as Map<String, dynamic>)['name'] as String? ?? '')
        .where((n) => n.isNotEmpty)
        .join(', ');
  }
}
