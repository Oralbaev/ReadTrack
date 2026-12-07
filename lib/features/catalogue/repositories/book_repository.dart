import '../models/book.dart';
import '../models/book_page.dart';

abstract interface class BookRepository {
  Future<BookPage> search(
    String query, {
    required int page,
    required int limit,
  });
  Future<Book> getDetails(Book summary);
}
