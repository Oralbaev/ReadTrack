import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:readtrack/core/api/api_exception.dart';
import 'package:readtrack/core/widgets/load_state.dart';
import 'package:readtrack/features/catalogue/models/book.dart';
import 'package:readtrack/features/catalogue/models/book_page.dart';
import 'package:readtrack/features/catalogue/providers/catalogue_notifier.dart';
import 'package:readtrack/features/catalogue/repositories/fake_book_repository.dart';

class _ControlledBooks extends FakeBookRepository {
  final requests = <String, Completer<BookPage>>{};

  @override
  Future<BookPage> search(
    String query, {
    required int page,
    required int limit,
  }) => (requests[query] = Completer()).future;
}

void main() {
  test('catalogue can recover from an offline search', () async {
    var offline = true;
    final notifier = CatalogueNotifier(
      FakeBookRepository(
        failure: () => offline ? const NoConnectionException() : null,
      ),
    );
    addTearDown(notifier.dispose);
    expect(notifier.state, LoadState.loading);
    await notifier.refresh();
    expect(notifier.state, LoadState.error);
    expect(notifier.error, isA<NoConnectionException>());
    offline = false;
    await notifier.refresh();
    expect(notifier.state, LoadState.data);
    expect(notifier.hasMore, isTrue);
  });

  test(
    'new searches supersede pending results and dispose invalidates requests',
    () async {
      final repo = _ControlledBooks();
      final notifier = CatalogueNotifier(repo);
      final old = notifier.refresh();
      notifier.search('new');
      final current = notifier.refresh();
      final book = Book(id: 'new', title: 'New');
      repo.requests['new']?.complete(BookPage([book], hasMore: false));
      await current;
      repo.requests['']?.complete(BookPage([], hasMore: false));
      await old;
      expect(notifier.books, [book]);
      final pending = notifier.refresh();
      notifier.dispose();
      repo.requests['new']?.complete(BookPage([], hasMore: false));
      await pending;
    },
  );
}
