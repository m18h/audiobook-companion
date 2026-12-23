import 'book.dart';

abstract class BookRepository {
  Future<List<Book>> allBooks();
  Future<Book?> byId(String id);

  /// Chapter metadata for a book (ABS: fetched with the expanded item and
  /// cached; mock: the Salt Cartographer dataset).
  Future<List<Chapter>> chaptersOf(String bookId);

  /// Drop caches so the next read refetches (pull-to-refresh / retry).
  void invalidate() {}
}
