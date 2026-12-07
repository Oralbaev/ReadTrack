import '../../catalogue/models/book.dart';
import 'library_entry.dart';

class LibraryBookDetails {
  const LibraryBookDetails(this.book, this.entry);

  final Book book;
  final LibraryEntry? entry;

  factory LibraryBookDetails.join(Book book, Iterable<LibraryEntry> entries) {
    for (final entry in entries) {
      if (entry.bookId == book.id) return LibraryBookDetails(book, entry);
    }
    return LibraryBookDetails(book, null);
  }
}
