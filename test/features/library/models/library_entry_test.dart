import 'package:flutter_test/flutter_test.dart';
import 'package:readtrack/features/catalogue/models/book.dart';
import 'package:readtrack/features/library/models/library_book_details.dart';
import 'package:readtrack/features/library/models/library_entry.dart';

LibraryEntry sampleEntry({
  String title = 'Example',
  String id = '1',
  ReadingStatus status = ReadingStatus.reading,
  int? total = 100,
  int read = 25,
}) => LibraryEntry(
  id: id,
  bookId: 'OL1W',
  title: title,
  status: status,
  pagesRead: read,
  totalPages: total,
  createdAt: DateTime(2025),
  userId: 'demo-reader',
);

void main() {
  test('library JSON round-trips and computes reading progress', () {
    final entry = sampleEntry();
    final restored = LibraryEntry.fromJson({
      ...entry.toJson(),
      'pagesRead': 25.0,
    });
    expect(restored.toJson(), entry.toJson());
    expect(restored.readingProgress, .25);
    expect(restored.percentageCompleted, 25);
    expect(restored.remainingPages, 75);
    expect(sampleEntry(total: null).readingProgress, isNull);
  });

  test('rejects invalid page counts, rating, and dates', () {
    final json = sampleEntry().toJson();
    for (final (field, value) in [
      ('pagesRead', -1),
      ('totalPages', 0),
      ('pagesRead', 101),
      ('rating', 6),
      ('createdAt', 'yesterday'),
    ]) {
      expect(
        () => LibraryEntry.fromJson({...json, field: value}),
        throwsFormatException,
      );
    }
  });

  test('joins live catalogue metadata and tracked progress by book id', () {
    final book = Book(
      id: 'OL1W',
      title: 'Catalogue title',
      description: 'From the catalogue',
    );
    final entry = sampleEntry(title: 'My title');
    final joined = LibraryBookDetails.join(book, [entry]);
    expect(joined.book.description, 'From the catalogue');
    expect(joined.entry?.title, 'My title');
    expect(joined.entry?.percentageCompleted, 25);
    expect(
      LibraryBookDetails.join(Book(id: 'OL2W', title: 'Other'), [entry]).entry,
      isNull,
    );
  });
}
