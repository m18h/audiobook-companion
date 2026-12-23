import '../../../core/abs/abs_api.dart';
import '../../../core/abs/abs_dtos.dart';
import '../domain/book.dart';
import '../domain/book_repository.dart';

/// Real Audiobookshelf-backed books. The items list is fetched once and
/// cached in memory; chapter/series-sequence/description details are fetched
/// per item on demand and merged into the cache.
class AbsBookRepository implements BookRepository {
  AbsBookRepository(this._api, {required this.baseUrl, required this.libraryId});

  final AbsApi _api;
  final String baseUrl;
  final String? libraryId;

  List<Book>? _books;
  final Map<String, List<Chapter>> _chapters = {};
  Future<List<Book>>? _loading;

  Book _fromSummary(AbsItemSummary s) => Book(
        id: s.id,
        title: s.title,
        author: s.authorName,
        durationMs: s.durationMs,
        seriesName: s.seriesName,
        seriesNum: s.seriesNum,
        coverUrl: AbsApi.coverUrl(baseUrl, s.id, updatedAt: s.updatedAt),
      );

  @override
  Future<List<Book>> allBooks() {
    final cached = _books;
    if (cached != null) return Future.value(cached);
    final lib = libraryId;
    if (lib == null) return Future.value(const []);
    return _loading ??= _api.libraryItems(lib).then((items) {
      _books = items.map(_fromSummary).toList(growable: false);
      return _books!;
    }).whenComplete(() => _loading = null);
  }

  @override
  Future<Book?> byId(String id) async {
    final books = await allBooks();
    for (final b in books) {
      if (b.id == id) return b;
    }
    return null;
  }

  @override
  Future<List<Chapter>> chaptersOf(String bookId) async {
    final cached = _chapters[bookId];
    if (cached != null) return cached;
    final detail = await _api.item(bookId);
    final chapters = [
      for (var i = 0; i < detail.chapters.length; i++)
        Chapter(
          bookId: bookId,
          idx: i,
          title: detail.chapters[i].title,
          startMs: detail.chapters[i].startMs,
          endMs: detail.chapters[i].endMs,
          summary: '',
        ),
    ];
    _chapters[bookId] = chapters;
    // Merge detail-only fields (series sequence, description) into the cache.
    final books = _books;
    if (books != null) {
      final i = books.indexWhere((b) => b.id == bookId);
      if (i >= 0) {
        _books = [...books]..[i] = books[i].copyWith(
            seriesNum: detail.seriesSequence ?? books[i].seriesNum,
            description: detail.description ?? books[i].description,
            durationMs: detail.summary.durationMs > 0
                ? detail.summary.durationMs
                : books[i].durationMs,
          );
      }
    }
    return chapters;
  }

  @override
  void invalidate() {
    _books = null;
    _chapters.clear();
  }
}
