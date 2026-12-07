import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:readtrack/core/api/api_client.dart';
import 'package:readtrack/core/api/api_exception.dart';
import 'package:readtrack/core/storage/secure_store.dart';
import 'package:readtrack/features/catalogue/repositories/catalogue_cache.dart';
import 'package:readtrack/features/catalogue/repositories/fake_book_repository.dart';
import 'package:readtrack/features/catalogue/repositories/http_book_repository.dart';

void main() {
  test('demo search finds authors and pages do not overlap', () async {
    final repo = FakeBookRepository();
    final match = await repo.search('Jane Austen', page: 1, limit: 4);
    final first = await repo.search('', page: 1, limit: 4);
    final next = await repo.search('', page: 2, limit: 4);
    expect(match.books.single.title, 'Pride and Prejudice');
    expect(first.hasMore, isTrue);
    expect(next.hasMore, isFalse);
    expect(
      next.books.map((item) => item.id),
      isNot(contains(first.books.first.id)),
    );
  });

  test(
    'matching search page falls back to persisted cache on connection failure',
    () async {
      var offline = false;
      String? stored;
      final api = ApiClient(
        MockClient((request) async {
          expect(request.url.queryParameters['q'], 'Austen');
          if (offline) throw http.ClientException('offline');
          return http.Response(
            '{"numFound":1,"docs":[{"key":"OL1W","title":"Example"}]}',
            200,
          );
        }),
        InMemorySecureStore(),
      );
      addTearDown(api.close);
      HttpBookRepository repository() => HttpBookRepository(
        api,
        'openlibrary.org',
        CatalogueCache(
          read: (_) async => stored,
          write: (_, value) async => stored = value,
        ),
      );
      final live = await repository().search('Austen', page: 1, limit: 4);
      expect(live.cachedAt, isNull);
      offline = true;
      final cached = await repository().search('Austen', page: 1, limit: 4);
      expect(cached.cachedAt, isNotNull);
      expect(cached.books.single.id, 'OL1W');
      await expectLater(
        repository().search('Austen', page: 2, limit: 4),
        throwsA(isA<NoConnectionException>()),
      );
    },
  );

  test('wrong catalogue field is mapped to a typed response error', () async {
    final api = ApiClient(
      MockClient((_) async => http.Response('{"docs":[{"key":1}]}', 200)),
      InMemorySecureStore(),
    );
    addTearDown(api.close);
    final repository = HttpBookRepository(
      api,
      'openlibrary.org',
      CatalogueCache(),
    );
    await expectLater(
      repository.search('', page: 1, limit: 4),
      throwsA(
        isA<BadResponseException>().having(
          (error) => error.field,
          'field',
          'key',
        ),
      ),
    );
  });
}
