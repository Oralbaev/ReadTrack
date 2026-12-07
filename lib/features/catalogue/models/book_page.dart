import '../../../core/api/json_fields.dart';
import 'book.dart';

class BookPage {
  BookPage(Iterable<Book> books, {required this.hasMore, this.cachedAt})
    : books = List.unmodifiable(books);

  final List<Book> books;
  final bool hasMore;
  final DateTime? cachedAt;

  factory BookPage.fromCache(Json json) => BookPage(
    array<Json>(json, 'books').map(Book.fromJson),
    hasMore: requiredField<bool>(json, 'hasMore'),
    cachedAt: date(json, 'savedAt'),
  );

  Json toCache(DateTime now) => {
    'books': books.map((book) => book.toJson()).toList(),
    'hasMore': hasMore,
    'savedAt': now.toIso8601String(),
  };
}
