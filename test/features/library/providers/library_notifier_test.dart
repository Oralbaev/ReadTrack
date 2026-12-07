import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:readtrack/core/api/api_exception.dart';
import 'package:readtrack/features/library/models/library_entry.dart';
import 'package:readtrack/features/library/providers/library_notifier.dart';
import 'package:readtrack/features/library/repositories/fake_library_repository.dart';

import '../models/library_entry_test.dart';

void main() {
  test(
    'library mutations update visible data and failed deletes preserve entries',
    () async {
      var fail = false;
      final notifier = LibraryNotifier(
        FakeLibraryRepository(
          failure: () => fail ? const ServerException(500) : null,
        ),
        'demo-reader',
      );
      addTearDown(notifier.dispose);
      await notifier.refresh();
      final created = await notifier.save(sampleEntry(id: ''));
      final id = created?.id ?? '';
      expect(id, isNotEmpty);
      await notifier.save(sampleEntry(id: id, title: 'Changed'));
      expect(notifier.visibleEntries.single.title, 'Changed');
      fail = true;
      expect(await notifier.delete(id), isFalse);
      expect(notifier.entries, hasLength(1));
      fail = false;
      expect(await notifier.delete(id), isTrue);
      expect(notifier.entries, isEmpty);
    },
  );

  test('filters and sorts without mutating the server order', () async {
    final repository = FakeLibraryRepository();
    await repository.create(sampleEntry(id: '', title: 'Zulu'));
    await repository.create(
      sampleEntry(id: '', title: 'Alpha', status: ReadingStatus.finished),
    );
    final notifier = LibraryNotifier(repository, 'demo-reader');
    addTearDown(notifier.dispose);
    await notifier.refresh();
    notifier.setSort(LibrarySort.title);
    expect(notifier.visibleEntries.map((entry) => entry.title), [
      'Alpha',
      'Zulu',
    ]);
    expect(notifier.entries.first.title, 'Zulu');
    notifier.setFilter(ReadingStatus.finished);
    expect(notifier.visibleEntries.single.title, 'Alpha');
  });

  test('a pending save blocks duplicate submissions', () async {
    final write = Completer<void>();
    final notifier = LibraryNotifier(
      FakeLibraryRepository(write: (_) => write.future),
      'demo-reader',
    );
    addTearDown(notifier.dispose);
    final save = notifier.save(sampleEntry(id: ''));
    expect(notifier.busy, isTrue);
    expect(await notifier.save(sampleEntry(id: '')), isNull);
    write.complete();
    await save;
    expect(notifier.entries, hasLength(1));
  });
}
