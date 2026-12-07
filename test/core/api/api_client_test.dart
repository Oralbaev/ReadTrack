import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:readtrack/core/api/api_client.dart';
import 'package:readtrack/core/api/api_exception.dart';
import 'package:readtrack/core/storage/secure_store.dart';

void main() {
  final url = Uri.https('collection.example', '/libraryEntries');

  test('GET decodes JSON and isolates authorization by origin', () async {
    final store = InMemorySecureStore();
    await store.writeToken('demo');
    final api = ApiClient(
      MockClient((request) async {
        expect(request.headers['accept'], 'application/json');
        expect(
          request.headers['authorization'],
          request.url == url ? 'Bearer demo' : isNull,
        );
        return http.Response('{"ok":true}', 200);
      }),
      store,
      protectedOrigin: url.origin,
    );
    addTearDown(api.close);
    expect(await api.get(url, authorized: true), {'ok': true});
    expect(await api.get(Uri.https('openlibrary.org', '/search.json')), {
      'ok': true,
    });
    await expectLater(
      api.get(Uri.https('openlibrary.org'), authorized: true),
      throwsA(isA<ConfigurationException>()),
    );
  });

  test('POST encodes the request and accepts HTTP 201', () async {
    final api = ApiClient(
      MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.headers['content-type'], 'application/json');
        expect(request.body, '{"title":"Example"}');
        return http.Response('{"id":"1"}', 201);
      }),
      InMemorySecureStore(),
    );
    addTearDown(api.close);
    expect(await api.post(url, {'title': 'Example'}), {'id': '1'});
  });

  test('DELETE accepts empty 204 and 200 responses', () async {
    var status = 204;
    final api = ApiClient(
      MockClient((request) async {
        expect(request.method, 'DELETE');
        return http.Response('', status);
      }),
      InMemorySecureStore(),
    );
    addTearDown(api.close);
    await api.delete(url);
    status = 200;
    await api.delete(url);
  });

  test(
    'protected 401 invokes session expiry only for the authorized request',
    () async {
      var expired = 0;
      final store = InMemorySecureStore();
      await store.writeToken('demo');
      final api = ApiClient(
        MockClient((_) async => http.Response('', 401)),
        store,
        protectedOrigin: url.origin,
        onUnauthorized: () async {
          expired++;
        },
      );
      addTearDown(api.close);
      await expectLater(api.get(url), throwsA(isA<UnauthorizedException>()));
      expect(expired, 0);
      await expectLater(
        api.get(url, authorized: true),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(expired, 1);
    },
  );

  for (final (status, matcher) in [
    (404, isA<NotFoundException>()),
    (422, isA<ClientException>()),
    (
      503,
      isA<ServerException>().having((error) => error.statusCode, 'code', 503),
    ),
    (200, isA<BadResponseException>()),
  ]) {
    test('maps HTTP $status with malformed body', () async {
      final api = ApiClient(
        MockClient((_) async => http.Response('invalid', status)),
        InMemorySecureStore(),
      );
      addTearDown(api.close);
      await expectLater(api.get(url), throwsA(matcher));
    });
  }

  test('network failures become offline errors', () async {
    final api = ApiClient(
      MockClient((_) async => throw http.ClientException('offline')),
      InMemorySecureStore(),
    );
    addTearDown(api.close);
    await expectLater(api.get(url), throwsA(isA<NoConnectionException>()));
  });

  test('timeout becomes an offline error', () async {
    final api = ApiClient(
      MockClient((_) => Completer<http.Response>().future),
      InMemorySecureStore(),
      timeout: const Duration(milliseconds: 1),
    );
    addTearDown(api.close);
    await expectLater(api.get(url), throwsA(isA<NoConnectionException>()));
  });
}
