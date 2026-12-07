import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/json_fields.dart';
import '../models/book.dart';
import '../models/book_page.dart';
import 'book_repository.dart';
import 'catalogue_cache.dart';

class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._api, this.host, this.cache);

  final ApiClient _api;
  final String host;
  final CatalogueCache cache;

  @override
  Future<BookPage> search(
    String query, {
    required int page,
    required int limit,
  }) async {
    const path = '/search.json';
    try {
      final raw = await _api.get(
        Uri.https(host, path, {
          'q': query.isEmpty ? 'subject:fiction' : query,
          'page': '$page',
          'limit': '$limit',
          'fields': 'key,title,author_key,author_name,first_publish_year,number_of_pages_median,cover_i',
        }),
      );
      final json = requiredField<Json>({'root': raw}, 'root');
      final docs = requiredField<List<dynamic>>(json, 'docs');
      final books = docs.map(
        (item) => Book.fromSearch(requiredField<Json>({'docs': item}, 'docs')),
      );
      final count = integer(json, 'numFound') ?? integer(json, 'num_found');
      final result = BookPage(
        books,
        hasMore: count == null ? docs.length == limit : page * limit < count,
      );
      await cache.save(query, page, limit, result);
      return result;
    } on NoConnectionException {
      final saved = await cache.find(query, page, limit);
      if (saved != null) return saved;
      rethrow;
    } on FormatException catch (error) {
      throw BadResponseException(path, error.message);
    }
  }

  @override
  Future<Book> getDetails(Book summary) async {
    final path = '/works/${Uri.encodeComponent(summary.id)}.json';
    try {
      final raw = await _api.get(Uri.https(host, path));
      return Book.fromWork(requiredField<Json>({'root': raw}, 'root'), summary);
    } on FormatException catch (error) {
      throw BadResponseException(path, error.message);
    }
  }
}
