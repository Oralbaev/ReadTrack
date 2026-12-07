import '../../../core/api/api_exception.dart';
import '../models/author.dart';
import '../models/book.dart';
import '../models/book_page.dart';
import 'book_repository.dart';

class FakeBookRepository implements BookRepository {
  FakeBookRepository({this.failure});

  final ApiException? Function()? failure;

  static final _books = [
    for (final (id, title, author, year, pages, description, subject) in [
      (
        'OL66554W',
        'Pride and Prejudice',
        'Jane Austen',
        1813,
        279,
        'Elizabeth Bennet navigates family expectations, first impressions, and an unexpected romance.',
        'Classic fiction',
      ),
      (
        'OL68034W',
        'Frankenstein',
        'Mary Shelley',
        1818,
        280,
        'A young scientist creates a living being and faces the consequences of abandoning it.',
        'Gothic fiction',
      ),
      (
        'OL27448W',
        'The Lord of the Rings',
        'J. R. R. Tolkien',
        1954,
        1178,
        'A fellowship journeys across Middle-earth to destroy a powerful ring.',
        'Fantasy',
      ),
      (
        'OL151411W',
        'Jane Eyre',
        'Charlotte Brontë',
        1847,
        532,
        'A young governess seeks independence and love while confronting the secrets of Thornfield Hall.',
        'Gothic fiction',
      ),
      (
        'OL109168W',
        'The Time Machine',
        'H. G. Wells',
        1895,
        118,
        'An inventor travels to the distant future and encounters two very different societies.',
        'Science fiction',
      ),
      (
        'OL18417W',
        'The Wonderful Wizard of Oz',
        'L. Frank Baum',
        1900,
        259,
        'Dorothy and her companions follow the yellow brick road in search of the Wizard.',
        'Fantasy',
      ),
      (
        'OL138052W',
        'Little Women',
        'Louisa May Alcott',
        1868,
        449,
        'Four sisters grow up together in New England during the American Civil War.',
        'Coming of age',
      ),
      (
        'OL166894W',
        'Crime and Punishment',
        'Fyodor Dostoevsky',
        1866,
        671,
        'An impoverished former student wrestles with guilt after committing a murder.',
        'Psychological fiction',
      ),
    ])
      Book(
        id: id,
        title: title,
        authors: [Author(author, author)],
        year: year,
        totalPages: pages,
        description: description,
        subjects: [subject],
      ),
  ];

  void _check() {
    final error = failure?.call();
    if (error != null) throw error;
  }

  @override
  Future<BookPage> search(
    String query, {
    required int page,
    required int limit,
  }) async {
    _check();
    final words = query.toLowerCase().trim().split(RegExp(r'\s+'));
    final results = _books.where((book) {
      final haystack = '${book.title} ${book.authorNames}'.toLowerCase();
      return words.every(haystack.contains);
    }).toList();
    return BookPage(
      results.skip((page - 1) * limit).take(limit),
      hasMore: page * limit < results.length,
    );
  }

  @override
  Future<Book> getDetails(Book summary) async {
    _check();
    return _books.firstWhere(
      (book) => book.id == summary.id,
      orElse: () => throw const NotFoundException(),
    );
  }
}
