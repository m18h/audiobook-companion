import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/abs/abs_api.dart';
import '../../core/db/app_database.dart';
import '../../core/db/db_provider.dart';
import '../settings/application/settings_controller.dart';

part 'style_reference.g.dart';

/// Max covers sent to the image model as style references — the book's own
/// plus its nearest series siblings (input-image limits, and close numbers
/// share the most art direction).
const kMaxStyleReferences = 4;

/// Pure ordering: own book first, then series siblings by how close their
/// number is to the book's (ties go to the earlier book), capped.
List<T> orderStyleReferences<T>({
  required T own,
  required List<T> siblings,
  required int? ownSeriesNum,
  required int? Function(T) seriesNumOf,
  int max = kMaxStyleReferences,
}) {
  final sorted = [...siblings]..sort((a, b) {
      final an = seriesNumOf(a), bn = seriesNumOf(b);
      if (ownSeriesNum == null || an == null || bn == null) {
        return (an ?? 1 << 30).compareTo(bn ?? 1 << 30);
      }
      final d = (an - ownSeriesNum).abs().compareTo((bn - ownSeriesNum).abs());
      return d != 0 ? d : an.compareTo(bn);
    });
  return [own, ...sorted].take(max).toList();
}

/// Cover URLs to pass as style references when generating art for [bookId]:
/// the book's own cover first, then other books from the same series.
///
/// A plain function, not just a provider: the image pipeline calls it from a
/// keepAlive service, and awaiting an autoDispose provider's `.future` there
/// disposes it mid-flight ("Cannot use the Ref ... after it has been
/// disposed").
Future<List<String>> computeStyleReferenceCovers({
  required AppDatabase db,
  required String? serverUrl,
  required String bookId,
}) async {
  final own = await db.libraryBookById(bookId);
  if (own == null || serverUrl == null) return const [];
  final base = normalizeServerUrl(serverUrl);

  final series = own.seriesName;
  final siblings = series == null
      ? <LibraryBook>[]
      : (await db.libraryBooksInSeries(series))
          .where((b) => b.bookId != bookId)
          .toList();

  final ordered = orderStyleReferences(
    own: own,
    siblings: siblings,
    ownSeriesNum: own.seriesNum,
    seriesNumOf: (b) => b.seriesNum,
  );
  return [
    for (final b in ordered)
      AbsApi.coverUrl(base, b.bookId, width: 800, updatedAt: b.coverUpdatedAt),
  ];
}

/// Provider wrapper for UI use.
@riverpod
Future<List<String>> styleReferenceCovers(Ref ref, String bookId) =>
    computeStyleReferenceCovers(
      db: ref.watch(appDatabaseProvider),
      serverUrl: ref.watch(settingsControllerProvider).serverUrl,
      bookId: bookId,
    );
