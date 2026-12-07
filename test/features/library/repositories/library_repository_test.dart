import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:readtrack/core/api/api_client.dart';
import 'package:readtrack/core/api/api_exception.dart';
import 'package:readtrack/core/storage/secure_store.dart';
import 'package:readtrack/features/library/repositories/fake_library_repository.dart';
import 'package:readtrack/features/library/repositories/http_library_repository.dart';

import '../models/library_entry_test.dart';

void main() {
  test('demo CRUD persists across repository instances', () async {
    String? stored;
    FakeLibraryRepository repo() => FakeLibraryRepository(
      read: () async => stored,
      write: (value) async => stored = value,
    );
    final created = await repo().create(sampleEntry(id: ''));
    expect((await repo().getAll('demo-reader')).single.id, created.id);
    expect(await repo().getAll('another-user'), isEmpty);
    await repo().update(sampleEntry(id: created.id, title: 'Updated'));
    expect((await repo().getById(created.id)).title, 'Updated');
    await repo().delete(created.id);
    await expectLater(
      repo().getById(created.id),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('failed and concurrent demo writes preserve the collection', () async {
    var reject = true;
    final repository = FakeLibraryRepository(
      write: (_) async {
        if (reject) throw Exception('disk full');
      },
    );
    await expectLater(
      repository.create(sampleEntry(id: '')),
      throwsA(isA<StorageException>()),
    );
    expect(await repository.getAll('demo-reader'), isEmpty);
    reject = false;
    final saved = await Future.wait([
      repository.create(sampleEntry(id: '', title: 'First')),
      repository.create(sampleEntry(id: '', title: 'Second')),
    ]);
    expect(saved.map((entry) => entry.id).toSet(), hasLength(2));
    expect(await repository.getAll('demo-reader'), hasLength(2));
  });

  test(
    'HTTP library uses each REST method and maps returned records',
    () async {
      final base = Uri.https('collection.example', '/api/v1');
      final methods = <String>[];
      final api = ApiClient(
        MockClient((request) async {
          methods.add(request.method);
          final entry = sampleEntry().toJson();
          expect(request.url.path, startsWith('/api/v1/libraryEntries'));
          if (request.method == 'DELETE') return http.Response('', 204);
          if (request.method == 'GET' &&
              request.url.path.endsWith('/libraryEntries')) {
            return http.Response(jsonEncode([entry]), 200);
          }
          if (request.method == 'POST') {
            expect(jsonDecode(request.body), isNot(contains('id')));
          }
          return http.Response(
            jsonEncode(entry),
            request.method == 'POST' ? 201 : 200,
          );
        }),
        InMemorySecureStore(),
        protectedOrigin: base.origin,
      );
      addTearDown(api.close);
      final repository = HttpLibraryRepository(api, base);
      expect((await repository.getAll('demo-reader')).single.id, '1');
      expect((await repository.getById('1')).title, 'Example');
      expect((await repository.create(sampleEntry(id: ''))).id, '1');
      expect((await repository.update(sampleEntry())).pagesRead, 25);
      await repository.delete('1');
      expect(methods, ['GET', 'GET', 'POST', 'PUT', 'DELETE']);
    },
  );
}
