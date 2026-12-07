import 'package:flutter_test/flutter_test.dart';
import 'package:readtrack/features/catalogue/models/book.dart';

void main() {
  test('search records normalize work keys and tolerate missing fields', () {
    final book = Book.fromSearch({
      'key': '/works/OL123W',
      'first_publish_year': 2001.0,
    });
    expect(book.id, 'OL123W');
    expect(book.title, 'Untitled');
    expect(book.year, 2001);
    expect(book.totalPages, isNull);
    expect(book.coverUrl, isNull);
  });

  test('nested work author and description preserve catalogue metadata', () {
    final summary = Book.fromSearch({
      'key': 'OL123W',
      'title': 'Example',
      'author_key': ['OL1A'],
      'author_name': ['An Author'],
      'number_of_pages_median': 125,
    });
    final book = Book.fromWork({
      'key': '/works/OL123W',
      'description': {'type': '/type/text', 'value': 'A story'},
      'authors': [
        {
          'author': {'key': '/authors/OL1A'},
          'type': {'key': '/type/author_role'},
        },
      ],
      'subjects': ['Fiction'],
    }, summary);
    expect(book.authors.single.id, 'OL1A');
    expect(book.authorNames, 'An Author');
    expect(book.description, 'A story');
    expect(book.totalPages, 125);
    expect(Book.fromJson(book.toJson()).toJson(), book.toJson());
    expect(() => book.subjects.add('Edited'), throwsUnsupportedError);
  });

  test('unexpected JSON types identify the field', () {
    expect(
      () => Book.fromSearch({'key': 'OL1W', 'cover_i': 'not a number'}),
      throwsA(
        isA<FormatException>().having((e) => e.message, 'field', 'cover_i'),
      ),
    );
  });
}
