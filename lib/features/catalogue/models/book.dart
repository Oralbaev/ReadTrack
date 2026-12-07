import '../../../core/api/json_fields.dart';
import 'author.dart';

class Book {
  Book({
    required this.id,
    required this.title,
    Iterable<Author> authors = const [],
    this.description,
    this.year,
    this.totalPages,
    this.coverUrl,
    Iterable<String> subjects = const [],
  }) : authors = List.unmodifiable(authors),
       subjects = List.unmodifiable(subjects);

  final String id;
  final String title;
  final List<Author> authors;
  final String? description;
  final int? year;
  final int? totalPages;
  final String? coverUrl;
  final List<String> subjects;

  String get authorNames {
    final names = authors.map((author) => author.name).whereType<String>();
    return names.isEmpty ? 'Unknown author' : names.join(', ');
  }

  factory Book.fromJson(Json json) => Book(
    id: requiredField<String>(json, 'id'),
    title: requiredField<String>(json, 'title'),
    authors: array<Json>(json, 'authors').map(Author.fromJson),
    description: field<String>(json, 'description'),
    year: integer(json, 'year'),
    totalPages: integer(json, 'totalPages'),
    coverUrl: field<String>(json, 'coverUrl'),
    subjects: array<String>(json, 'subjects'),
  );

  factory Book.fromSearch(Json json) {
    final keys = array<String>(json, 'author_key');
    final names = array<String>(json, 'author_name');
    return Book(
      id: requiredField<String>(json, 'key').split('/').last,
      title: field<String>(json, 'title') ?? 'Untitled',
      authors: List.generate(
        names.length > keys.length ? names.length : keys.length,
        (i) => Author(
          i < keys.length ? keys[i] : '',
          i < names.length ? names[i] : null,
        ),
      ),
      year: integer(json, 'first_publish_year'),
      totalPages: _positive(integer(json, 'number_of_pages_median')),
      coverUrl: _cover(integer(json, 'cover_i')),
    );
  }

  factory Book.fromWork(Json json, Book summary) {
    final rawDescription = json['description'];
    final description = switch (rawDescription) {
      null => null,
      String value => value,
      Json value => field<String>(value, 'value'),
      _ => throw const FormatException('description'),
    };
    final authors = array<Json>(json, 'authors').map(Author.fromWork).toList();
    final names = {
      for (final author in summary.authors) author.id: author.name,
    };
    final covers = array<num>(json, 'covers');
    final publication = field<String>(json, 'first_publish_date');
    final year = RegExp(r'\b\d{4}\b').firstMatch(publication ?? '')?.group(0);
    return Book(
      id: field<String>(json, 'key')?.split('/').last ?? summary.id,
      title: field<String>(json, 'title') ?? summary.title,
      authors: authors.isEmpty
          ? summary.authors
          : authors.map((author) => Author(author.id, names[author.id])),
      description: description,
      year: summary.year ?? int.tryParse(year ?? ''),
      totalPages: summary.totalPages,
      coverUrl:
          (covers.isEmpty ? null : _cover(covers.first.toInt())) ??
          summary.coverUrl,
      subjects: array<String>(json, 'subjects'),
    );
  }

  static int? _positive(int? value) =>
      value != null && value > 0 ? value : null;

  static String? _cover(int? id) => _positive(id) == null
      ? null
      : 'https://covers.openlibrary.org/b/id/$id-M.jpg?default=false';

  Json toJson() => {
    'id': id,
    'title': title,
    'authors': authors.map((a) => a.toJson()).toList(),
    'description': description,
    'year': year,
    'totalPages': totalPages,
    'coverUrl': coverUrl,
    'subjects': subjects,
  };
}
