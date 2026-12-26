import 'package:audiobook_companion/core/db/app_database.dart';
import 'package:audiobook_companion/features/library/application/library_providers.dart';
import 'package:audiobook_companion/features/pipeline/application/pipeline_providers.dart';
import 'package:audiobook_companion/features/player/application/player_controller.dart';
import 'package:audiobook_companion/features/player/application/progress_controller.dart';
import 'package:audiobook_companion/features/settings/application/settings_controller.dart';
import 'package:audiobook_companion/features/settings/domain/app_settings.dart';
import 'package:audiobook_companion/features/transcription/application/transcript_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_abs.dart';

void main() {
  late ProviderContainer c;

  setUp(() async {
    final abs = await FakeAbs.start();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.replaceLibraryBooks([
      LibraryBooksCompanion.insert(
          bookId: 'b1',
          title: 'One',
          author: 'A',
          durationMs: FakeAbs.durationMs,
          updatedAt: 1),
    ]);
    // One line every second for the first chapter (50 s).
    await db.batch((b) => b.insertAll(db.transcriptSegments, [
          for (var i = 0; i < 50; i++)
            TranscriptSegmentsCompanion.insert(
              bookId: 'b1',
              chapterIdx: 0,
              startMs: i * 1000,
              endMs: i * 1000 + 900,
              content: ' line $i',
            ),
        ]));
    c = await signedIn(abs,
        db: db, settings: const AppSettings(lastBookId: 'b1'));
    c.listen(playerControllerProvider, (_, _) {});
    c.listen(bookByIdProvider('b1'), (_, _) {});
    c.listen(liveTranscriptProvider('b1', 5), (_, _) {});
    c.listen(currentLineProvider('b1'), (_, _) {});
    c.listen(chapterExcerptProvider('b1', 0), (_, _) {});
  });

  List<String> lines() => [
        for (final s in c.read(liveTranscriptProvider('b1', 5))) s.text,
      ];
  void seek(int ms) => c.read(playerControllerProvider.notifier).seekTo(ms);

  test('shows heard lines around the place, never the ones ahead', () async {
    seek(10500);
    await until(() => lines().isNotEmpty);
    expect(lines(), ['line 6', 'line 7', 'line 8', 'line 9', 'line 10']);
    expect(c.read(currentLineProvider('b1'))!.text, 'line 10');
    seek(4000);
    // Back in heard ground: some of what follows is known.
    expect(lines(), ['line 3', 'line 4', 'line 5', 'line 6', 'line 7']);
    seek(4950); // between two lines
    expect(c.read(currentLineProvider('b1')), isNull);
  });

  test('without spoiler protection the lines ahead show', () async {
    c.read(settingsControllerProvider.notifier).setSpoilerProtection(false);
    seek(10500);
    await until(() => lines().isNotEmpty);
    expect(lines(), ['line 9', 'line 10', 'line 11', 'line 12', 'line 13']);
  });

  test('chapter page quotes only what was heard', () async {
    List<ExcerptLine> quotes() => c.read(chapterExcerptProvider('b1', 0));
    seek(3000);
    await until(() => quotes().isNotEmpty);
    expect(quotes().map((q) => q.startMs), [2000]);
    c.read(progressControllerProvider.notifier).update('b1', 40000);
    expect(quotes().map((q) => q.startMs), [2000, 8000, 14000]);
  });
}
