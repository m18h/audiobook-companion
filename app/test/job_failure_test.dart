import 'package:diorama/core/db/app_database.dart';
import 'package:diorama/features/pipeline/application/pipeline_service.dart';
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
