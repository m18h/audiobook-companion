import '../domain/book.dart';
import '../domain/book_repository.dart';
import 'mock_library.dart';

class MockBookRepository implements BookRepository {
  @override
  Future<List<Book>> allBooks() async => MockLibrary.books;

  @override
  Future<Book?> byId(String id) async {
    for (final b in MockLibrary.books) {
      if (b.id == id) return b;
    }
    return null;
  }

  @override
  Future<List<Chapter>> chaptersOf(String bookId) async =>
      bookId == MockLibrary.saltCartographerId ? MockLibrary.chapters : const [];

  @override
  void invalidate() {}
}
