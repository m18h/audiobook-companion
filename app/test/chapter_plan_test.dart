import 'dart:async';
import 'dart:io';

import 'package:audiobook_companion/core/abs/abs_api.dart';
import 'package:audiobook_companion/core/abs/abs_dtos.dart';
import 'package:audiobook_companion/core/abs/abs_http.dart';
import 'package:audiobook_companion/core/abs/token_controller.dart';
import 'package:audiobook_companion/core/db/app_database.dart';
import 'package:audiobook_companion/core/db/db_provider.dart';
import 'package:audiobook_companion/core/companion/companion_api.dart';
import 'package:audiobook_companion/core/storage/secure_store.dart';
import 'package:audiobook_companion/features/pipeline/application/pipeline_service.dart';
import 'package:audiobook_companion/features/pipeline/domain/chapter_plan.dart';
import 'package:audiobook_companion/features/settings/application/settings_controller.dart';
import 'package:audiobook_companion/features/settings/domain/app_settings.dart';
import 'package:audiobook_companion/features/transcription/domain/transcription_engine.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<AbsChapter> _chapters(List<(String, int, int)> marks) => [
      for (final (i, (title, start, end)) in marks.indexed)
        AbsChapter(idx: i, title: title, startMs: start, endMs: end),
    ];

List<AbsAudioFile> _files(Map<String, int> durations) => [
      for (final (i, MapEntry(:key, :value)) in durations.entries.indexed)
        AbsAudioFile(ino: key, index: i + 1, durationMs: value),
    ];

/// "ino@at[start-end]" per piece.
List<String> _audio(List<PlannedChapter> plan) => [
      for (final c in plan)
        c.audio
            .map((p) => '${p.ino}@${p.atMs}[${p.startMs}-${p.endMs}]')
            .join(' '),
    ];

class _KeylessStore extends SecureStore {
  @override
  Future<String?> readGeminiKey() async => null;
}

class _FakeAbs implements AbsApi {
  _FakeAbs(this.detail);

  final AbsItemDetail detail;
  final downloads = <String>[];

  @override
  Future<AbsItemDetail> item(String itemId) async => detail;

  @override
  Future<void> downloadFile(
    String itemId,
    String ino,
    String savePath, {
    void Function(int received, int total)? onProgress,
  }) async {
    downloads.add(ino);
    await File(savePath).writeAsString('audio');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// One line per clip, 100 ms in; nothing for the clip named [silent].
class _FakeEngine implements TranscriptionEngine {
  _FakeEngine(this.silent);

  final String silent;
  final clips = <String>[];

  @override
  Future<bool> isModelInstalled(SpeechModelTier tier) async => true;

  @override
  Future<void> downloadModel(SpeechModelTier tier) async {}

  @override
  Future<List<EngineSegment>> transcribeFile(
    AudioClip audio, {
    required SpeechModelTier tier,
    TranscriptionHints hints = const TranscriptionHints(),
    void Function(int percent)? onProgress,
  }) async {
    final file = audio.path.split('/').last.replaceAll('.audio', '');
    final name = '$file[${audio.startMs}-${audio.endMs}]';
    clips.add(name);
    if (name == silent) return const [];
    return [EngineSegment(startMs: 100, endMs: 200, text: name)];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('planChapters', () {
    test('cuts every ABS chapter out of a shared file', () {
      final plan = planChapters(
        _chapters([
          ('Opening Credits', 0, 16924),
          ('Part 1', 16924, 4398161),
          ('Part 2', 4398161, 9000000),
        ]),
        _files({'m4b': 9000000}),
      );
      expect(plan.map((c) => c.title), ['Opening Credits', 'Part 1', 'Part 2']);
      expect((plan[1].startMs, plan[1].endMs), (16924, 4398161));
      expect(_audio(plan), [
        'm4b@0[0-16924]',
        'm4b@16924[16924-4398161]',
        'm4b@4398161[4398161-0]',
      ]);
    });

    test('one file per chapter uses whole files despite rounding', () {
      final plan = planChapters(
        _chapters([('One', 0, 60010), ('Two', 60010, 120000)]),
        _files({'a': 60000, 'b': 60000}),
      );
      expect(_audio(plan), ['a@0[0-0]', 'b@60000[0-0]']);
    });

    test('spans files and keeps audio outside the chapter marks', () {
      final plan = planChapters(
        _chapters([('One', 5000, 80000), ('Two', 90000, 110000)]),
        _files({'a': 60000, 'b': 60000}),
      );
      expect(_audio(plan), [
        'a@0[0-0] b@60000[0-30000]',
        'b@90000[30000-0]',
      ]);
    });

    test('one chapter per file without usable chapters', () {
      final plan = planChapters(const [], _files({'a': 1000, 'b': 2000}));
      expect(plan.map((c) => c.title), ['Part 1', 'Part 2']);
      expect((plan[1].startMs, plan[1].endMs), (1000, 3000));
      expect(_audio(plan), ['a@0[0-0]', 'b@1000[0-0]']);
      // Files without durations can't be cut by time.
      expect(
        _audio(planChapters(
          _chapters([('One', 0, 5000), ('Two', 5000, 9000)]),
          _files({'a': 0}),
        )),
        ['a@0[0-0]'],
      );
    });
  });

  test('ffmpeg input seeks only when the clip is a range', () {
    expect(const AudioClip('/x.audio').ffmpegInput, '-i "/x.audio"');
    expect(
      const AudioClip('/x.audio', startMs: 16924, endMs: 4398161).ffmpegInput,
      '-ss 16.924 -t 4381.237 -i "/x.audio"',
    );
  });

  group('on-device pipeline', () {
    Future<(AppDatabase, _FakeAbs, _FakeEngine)> run(
      List<AbsChapter> chapters,
      List<AbsAudioFile> files, {
      required String silent,
      required bool Function(List<Job>) until,
    }) async {
      final docs = await Directory.systemTemp.createTemp('companion_test');
      addTearDown(() => docs.delete(recursive: true));
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => docs.path,
      );
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase(NativeDatabase.memory());
      final abs = _FakeAbs(AbsItemDetail(
        summary: const AbsItemSummary(
          id: 'b',
          title: 'Book',
          authorName: 'A',
          seriesName: null,
          seriesNum: null,
          durationMs: 0,
          updatedAt: 0,
        ),
        chapters: chapters,
        description: null,
        seriesSequence: null,
        audioFiles: files,
      ));
      final engine = _FakeEngine(silent);
      final c = ProviderContainer(overrides: [
        sharedPreferencesProvider
            .overrideWithValue(await SharedPreferences.getInstance()),
        initialSettingsProvider.overrideWithValue(const AppSettings()),
        secureStoreProvider.overrideWithValue(_KeylessStore()),
        appDatabaseProvider.overrideWithValue(db),
        absApiProvider.overrideWithValue(abs),
        companionApiProvider.overrideWithValue(null),
        transcriptionEngineProvider.overrideWithValue(engine),
      ]);
      addTearDown(() async {
        c.dispose();
        await db.close();
      });
      final idle = Completer<void>();
      c.listen(pipelineActivityProvider, (_, line) {
        if (line == null && !idle.isCompleted) idle.complete();
      });
      await c.read(pipelineServiceProvider).enqueueBook('b');
      await db.watchJobs('b').firstWhere(until);
      // Let the loop stop before the container goes away.
      c.read(pipelinePausedProvider.notifier).toggle();
      await idle.future;
      return (db, abs, engine);
    }

    test('transcribes a shared-file book chapter by chapter', () async {
      final (db, abs, engine) = await run(
        _chapters([
          ('Credits', 0, 17000),
          ('One', 17000, 60000),
          ('Two', 60000, 130000),
        ]),
        _files({'x': 90000, 'y': 40000}),
        silent: 'x[0-17000]',
        until: (jobs) => jobs
            .where((j) => j.type == kJobTranscribe)
            .every((j) => j.state == 'done'),
      );
      expect(abs.downloads, ['x', 'y']);
      expect(engine.clips,
          ['x[0-17000]', 'x[17000-60000]', 'x[60000-0]', 'y[0-0]']);
      final starts = [
        for (var i = 0; i < 3; i++)
          for (final s in await db.segmentsOfChapter('b', i)) s.startMs,
      ];
      expect(starts, [17100, 60100, 90100]);
    });

    test('a long chapter without any text is an error', () async {
      final (db, _, _) = await run(
        const [],
        _files({'x': kMaxSilentMs + 1}),
        silent: 'x[0-0]',
        until: (jobs) => jobs.any((j) => j.error != null),
      );
      final failed = (await db.watchJobs('b').first)
          .singleWhere((j) => j.type == kJobTranscribe);
      expect(failed.error, contains('produced no text'));
    });
  });
}
