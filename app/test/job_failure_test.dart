import 'package:audiobook_companion/core/db/app_database.dart';
import 'package:audiobook_companion/features/ai/gemini_api.dart';
import 'package:audiobook_companion/features/pipeline/application/pipeline_service.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> seed(Map<String, String> states) => db.insertJobs([
    for (final MapEntry(key: k, value: state) in states.entries)
      JobsCompanion.insert(
        id: k,
        bookId: 'b',
        chapterIdx: int.parse(k.split('/').first),
        type: k.split('/').last,
        state: state,
        updatedAt: 1,
      ),
  ]);

  Future<Job> jobOf(String id) async =>
      (await db.watchJobs('b').first).singleWhere((j) => j.id == id);

  Future<void> failFor(String id) async {
    final job = await jobOf(id);
    await db.failJob(
      job,
      'boom',
      attempt: 3,
      dependentTypes: kJobOrder.sublist(kJobOrder.indexOf(job.type) + 1),
      blockedError: blockedJobError(job.type),
    );
  }

  test('a terminal failure skips its chapter’s downstream jobs only', () async {
    await seed({
      '0/$kJobDownload': 'done',
      '0/$kJobTranscribe': 'running',
      '0/$kJobExtract': 'pending',
      '0/$kJobImages': 'waitingKey',
      '1/$kJobDownload': 'pending',
      '1/$kJobTranscribe': 'pending',
    });

    await failFor('0/$kJobTranscribe');

    final failed = await jobOf('0/$kJobTranscribe');
    expect((failed.state, failed.error, failed.attempt), ('failed', 'boom', 3));
    for (final id in ['0/$kJobExtract', '0/$kJobImages']) {
      final j = await jobOf(id);
      expect(
        (j.state, j.error),
        ('failed', 'Skipped: this chapter’s transcription failed'),
      );
    }
    expect((await jobOf('0/$kJobDownload')).state, 'done');
    expect((await jobOf('1/$kJobDownload')).state, 'pending');
    expect((await jobOf('1/$kJobTranscribe')).state, 'pending');
  });

  test('retrying a book re-arms its failed jobs and keeps finished ones',
      () async {
    await seed({'0/$kJobExtract': 'done', '0/$kJobImages': 'failed'});
    await db.insertJobs([
      JobsCompanion.insert(
        id: 'other',
        bookId: 'c',
        chapterIdx: 0,
        type: kJobImages,
        state: 'failed',
        updatedAt: 1,
      ),
    ]);
    for (final id in ['b', 'c']) {
      await db.upsertCompanionStatus(id, 'failed');
    }

    await db.resetFailedJobs(bookId: 'b');

    expect((await jobOf('0/$kJobExtract')).state, 'done');
    expect((await jobOf('0/$kJobImages')).state, 'pending');
    expect((await db.companionBookById('b'))!.status, 'queued');
    expect((await db.watchJobs('c').first).single.state, 'failed');
    expect((await db.companionBookById('c'))!.status, 'failed');
  });

  test('a key without image allowance is terminal, a busy model is not', () {
    GeminiException map(int code, String message) {
      final req = RequestOptions();
      return GeminiApi.mapDioError(DioException(
        requestOptions: req,
        response: Response(requestOptions: req, statusCode: code, data: {
          'error': {'message': message},
        }),
      ));
    }

    // Google names the limit only after 300+ characters.
    final e = map(429, '${'Quota text. ' * 30}limit: 0, model: x');
    expect((e.isBilling, e.isTerminal, e.isRate), (true, true, false));
    expect(map(429, 'Resource exhausted, limit: 10').isRate, isTrue);
  });

  test(
    'once every chapter is blocked, the book has no runnable work left',
    () async {
      await seed({
        for (final ch in [0, 1])
          for (final type in kJobOrder) '$ch/$type': 'pending',
      });

      await failFor('0/$kJobDownload');
      await failFor('1/$kJobDownload');

      final jobs = await db.watchJobs('b').first;
      expect(jobs.every((j) => j.state == 'failed'), isTrue);
      expect(await db.pendingJobs(), isEmpty);
    },
  );

  test('a failed final step blocks nothing', () async {
    await seed({'0/$kJobImages': 'running', '1/$kJobImages': 'pending'});
    await failFor('0/$kJobImages');
    expect((await jobOf('1/$kJobImages')).state, 'pending');
  });
}
