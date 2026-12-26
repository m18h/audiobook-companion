import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../core/db/app_database.dart';
import '../../core/db/db_provider.dart';
import 'gemini_api.dart';

part 'extraction_service.g.dart';

@Riverpod(keepAlive: true)
ExtractionService extractionService(Ref ref) => ExtractionService(
      ref.watch(appDatabaseProvider),
      ref.watch(geminiApiProvider),
    );

/// Caps the transcript sent per chapter: about 3.5 hours of narration
/// (~50k tokens). Text past it is not analysed.
const kMaxTranscriptChars = 200000;

/// One Gemini call per chapter: transcript + compact rolling registry in,
/// chapter summary + entity mentions out. Spoiler-safe by construction —
/// the model never sees text beyond the chapter being processed.
class ExtractionService {
  ExtractionService(this._db, this._gemini);

  final AppDatabase _db;
  final GeminiApi _gemini;

  static const _schema = {
    'type': 'OBJECT',
    'properties': {
      'chapter_summary': {'type': 'STRING'},
      'mentions': {
        'type': 'ARRAY',
        'items': {
          'type': 'OBJECT',
          'properties': {
            'registry_id': {'type': 'STRING'},
            'surface_name': {'type': 'STRING'},
            'is_new': {'type': 'BOOLEAN'},
            'kind': {
              'type': 'STRING',
              'enum': ['character', 'place']
            },
            'role': {'type': 'STRING'},
            'first_mention_quote': {'type': 'STRING'},
            'descriptor': {'type': 'STRING'},
            'description_as_of_now': {'type': 'STRING'},
          },
          // Everything: the model leaves optional fields out.
          'required': [
            'registry_id',
            'surface_name',
            'is_new',
            'kind',
            'role',
            'first_mention_quote',
            'descriptor',
            'description_as_of_now'
          ],
        },
      },
    },
    'required': ['chapter_summary', 'mentions'],
  };

  /// Same wording as the server's (`internal/extract`).
  String _prompt({
    required String title,
    required String author,
    required String registryJson,
    required int chapterNumber,
    required String transcript,
  }) =>
      '''
You are analyzing an audiobook transcript, one chapter at a time, to build a
spoiler-safe companion. You are given chapter $chapterNumber ONLY.

BOOK: "$title" by "$author". If you know this book, use that ONLY to spell names
correctly. Everything else must come from the transcript below: never state
or hint at anything that is not in it.

The transcript is automatic speech recognition. Names are often misspelled,
and the same name can be spelled differently from line to line and from
chapter to chapter ("Siobhan", "Shivon", "Chevonne").

Some of it may not be the story: credits, publisher announcements, adverts,
and trailers or excerpts for OTHER books. Leave all of that out of both the
summary and the mentions. If nothing here belongs to this book's story, return
an empty chapter_summary and no mentions.

KNOWN ENTITIES so far (registry; may be empty):
$registryJson

TASK:
1. Write chapter_summary: ONE sentence summarizing this chapter, revealing
   nothing beyond it.
2. List mentions: every named character and significant place that appears or
   is talked about in THIS chapter. Include the narrator when they are a
   character, and every registry entity that returns. One entry per entity.
   - First compare with the registry. A name that sounds alike, a nickname, a
     surname or a title can all mean a known entity: weigh who they are and
     who they are with. On a match set registry_id to that id and
     is_new=false.
   - Only when no known entity fits: is_new=true and registry_id="".
   - surface_name: the name, correctly spelled.
   - role: 2-4 words introducing them as at their first appearance (e.g.
     "knight of Charlemagne", "capital city"). Never something that is only
     revealed later in the chapter.
   - first_mention_quote: a snippet of ≤12 consecutive words from the
     transcript where the entity is first mentioned in this chapter, copied
     EXACTLY as transcribed, misspellings included.
   - descriptor: one line (≤12 words) describing the entity as of now.
   - description_as_of_now: 2-3 sentences describing the entity using ONLY
     what a listener knows by the END of this chapter.

TRANSCRIPT OF CHAPTER $chapterNumber:
$transcript
''';

  /// Process one chapter. Throws GeminiException on failure (scheduler
  /// handles retry/waiting states).
  Future<void> extractChapter(String bookId, int chapterIdx) async {
    final segments = await _db.segmentsOfChapter(bookId, chapterIdx);
    if (segments.isEmpty) return;

    final buffer = StringBuffer();
    for (final s in segments) {
      if (buffer.length > kMaxTranscriptChars) break;
      buffer.writeln(s.content);
    }

    final registry = await _db.entitiesOf(bookId);
    // Newest one-line descriptor of each entity from before this chapter.
    final latest = <String, EntityVersionRow>{};
    for (final v in await _db.versionsForBook(bookId)) {
      final prev = latest[v.entityId];
      if (v.asOfChapter < chapterIdx &&
          (prev == null || v.asOfChapter > prev.asOfChapter)) {
        latest[v.entityId] = v;
      }
    }
    final book = await _db.libraryBookById(bookId);
    final registryJson = jsonEncode([
      for (final e in registry)
        {
          'id': e.id,
          'name': e.name,
          'kind': e.kind,
          'aliases': jsonDecode(e.aliasesJson),
          'descriptor': switch (latest[e.id]?.descriptor) {
            final d? when d.isNotEmpty => d,
            _ => e.role,
          },
        }
    ]);

    final result = await _generateWithRetry(
      prompt: _prompt(
        title: book?.title ?? '',
        author: book?.author ?? '',
        registryJson: registryJson,
        chapterNumber: chapterIdx + 1,
        transcript: buffer.toString(),
      ),
    );

    final summary = result['chapter_summary'] as String? ?? '';
    if (summary.isNotEmpty) {
      await _db.setChapterSummary(bookId, chapterIdx, summary);
    }

    final mentions = result['mentions'] as List? ?? const [];
    final byId = {for (final e in registry) e.id: e};
    for (final raw in mentions) {
      final m = raw as Map<String, dynamic>;
      await _applyMention(
        bookId: bookId,
        chapterIdx: chapterIdx,
        segments: segments,
        mention: m,
        registryById: byId,
      );
    }
  }

  Future<void> _applyMention({
    required String bookId,
    required int chapterIdx,
    required List<TranscriptSegment> segments,
    required Map<String, dynamic> mention,
    required Map<String, EntityRow> registryById,
  }) async {
    final registryId = mention['registry_id'] as String?;
    final isNew = mention['is_new'] as bool? ?? true;
    final surface = (mention['surface_name'] as String? ?? '').trim();
    if (surface.isEmpty) return;
    final kind = mention['kind'] == 'place' ? 'place' : 'character';
    final role = (mention['role'] as String? ?? '').trim();
    final quote = (mention['first_mention_quote'] as String? ?? '').trim();
    final descriptor = (mention['descriptor'] as String? ?? '').trim();
    final description =
        (mention['description_as_of_now'] as String? ?? '').trim();

    // Conservative merge: only trust an id that actually exists.
    final existing = (!isNew && registryId != null)
        ? registryById[registryId]
        : null;

    if (existing != null) {
      final aliases =
          (jsonDecode(existing.aliasesJson) as List).cast<String>().toSet();
      if (surface != existing.name) aliases.add(surface);
      final chapterIdxs =
          (jsonDecode(existing.chapterIdxsJson) as List).cast<int>().toSet()
            ..add(chapterIdx);
      await _db.upsertEntity(EntityRowsCompanion(
        id: Value(existing.id),
        bookId: Value(existing.bookId),
        kind: Value(existing.kind),
        name: Value(existing.name),
        // The role is shown as soon as the entity is met, so it stays the
        // introduction; later developments live in the gated versions.
        role: Value(existing.role.isEmpty ? role : existing.role),
        firstHeardMs: Value(existing.firstHeardMs),
        firstChapterIdx: Value(existing.firstChapterIdx),
        aliasesJson: Value(jsonEncode(aliases.toList())),
        chapterIdxsJson: Value(jsonEncode(chapterIdxs.toList()..sort())),
        updatedAt: Value(AppDatabase.now()),
      ));
      await _db.upsertVersion(EntityVersionRowsCompanion(
        entityId: Value(existing.id),
        asOfChapter: Value(chapterIdx),
        descriptor: Value(descriptor),
        description: Value(description),
      ));
      return;
    }

    // New entity (or unverifiable id → treat as new; dedupe by exact name).
    final byName = registryById.values
        .where((e) =>
            e.kind == kind &&
            e.name.toLowerCase() == surface.toLowerCase())
        .firstOrNull;
    if (byName != null) {
      registryById[byName.id] = byName;
      await _applyMention(
        bookId: bookId,
        chapterIdx: chapterIdx,
        segments: segments,
        mention: {...mention, 'registry_id': byName.id, 'is_new': false},
        registryById: registryById,
      );
      return;
    }

    final mentionMs = firstHeardMs(segments, quote, surface);
    final id = const Uuid().v4();
    await _db.upsertEntity(EntityRowsCompanion(
      id: Value(id),
      bookId: Value(bookId),
      kind: Value(kind),
      name: Value(surface),
      role: Value(role),
      firstHeardMs: Value(mentionMs),
      firstChapterIdx: Value(chapterIdx),
      aliasesJson: const Value('[]'),
      chapterIdxsJson: Value(jsonEncode([chapterIdx])),
      updatedAt: Value(AppDatabase.now()),
    ));
    await _db.upsertVersion(EntityVersionRowsCompanion(
      entityId: Value(id),
      asOfChapter: Value(chapterIdx),
      descriptor: Value(descriptor),
      description: Value(description),
    ));
    registryById[id] = EntityRow(
      id: id,
      bookId: bookId,
      kind: kind,
      name: surface,
      role: role,
      firstHeardMs: mentionMs,
      firstChapterIdx: chapterIdx,
      aliasesJson: '[]',
      chapterIdxsJson: jsonEncode([chapterIdx]),
      updatedAt: AppDatabase.now(),
    );
  }

  /// Rate-limit/overload (429/503) waits and retries in-service instead of
  /// burning the job's limited pipeline attempts on a transient spike.
  Future<Map<String, dynamic>> _generateWithRetry(
      {required String prompt}) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await _gemini.generateJson(
          prompt: prompt,
          schema: _schema,
          model: kGeminiExtractModel,
          thinkingLevel: kGeminiExtractThinking,
        );
      } on GeminiException catch (e) {
        if (!e.isRate || attempt >= 3) rethrow;
        await Future<void>.delayed(const Duration(seconds: 30));
      }
    }
  }
}

/// When an entity is first mentioned (never a model-generated time): where
/// its quote is, else where its name is first spoken, else the chapter's
/// last segment. Too late is safe, too early is a spoiler.
int firstHeardMs(List<TranscriptSegment> segments, String quote, String name) {
  final at = anchorQuote(segments, quote);
  if (at != null) return at;
  // Case-sensitive: many names are also ordinary words.
  final re = RegExp('\\b${RegExp.escape(name)}\\b');
  for (final s in segments) {
    if (re.hasMatch(s.content)) return s.startMs;
  }
  return segments.last.startMs;
}

/// Locate a verbatim quote in the chapter's segments → global-timeline ms.
/// Whisper text and model quotes differ in case/punctuation, so matching is
/// normalized; the match position maps back to the segment it STARTS in
/// (quotes may span segment boundaries). Returns null when not found.
int? anchorQuote(List<TranscriptSegment> segments, String quote) {
  if (quote.isEmpty || segments.isEmpty) return null;
  String norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  final q = norm(quote);
  if (q.length < 8) return null;

  // Concatenate normalized segments, recording where each starts.
  final full = StringBuffer();
  final segStartAt = <int>[]; // normalized char offset → segment index
  for (final s in segments) {
    segStartAt.add(full.length);
    full.write(norm(s.content));
    full.write(' ');
  }
  final text = full.toString();

  int? segmentForOffset(int offset) {
    for (var i = segStartAt.length - 1; i >= 0; i--) {
      if (offset >= segStartAt[i]) return i;
    }
    return null;
  }

  var at = text.indexOf(q);
  if (at < 0) {
    // Fallback: first half of the quote.
    final half = q.substring(0, q.length ~/ 2).trim();
    if (half.length < 8) return null;
    at = text.indexOf(half);
    if (at < 0) return null;
  }
  final idx = segmentForOffset(at);
  return idx == null ? null : segments[idx].startMs;
}
