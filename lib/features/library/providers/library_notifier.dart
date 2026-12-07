import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/load_state.dart';
import '../../catalogue/models/book.dart';
import '../../statistics/models/reading_statistics.dart';
import '../models/library_book_details.dart';
import '../models/library_entry.dart';
import '../repositories/library_repository.dart';

enum LibrarySort {
  recentlyAdded('Recently added'),
  title('Title'),
  progress('Reading progress');

  const LibrarySort(this.label);
  final String label;
}

class LibraryNotifier extends ChangeNotifier {
  LibraryNotifier(this._repository, this.userId, {this.filter});

  final LibraryRepository _repository;
  final String userId;
  List<LibraryEntry> entries = const [];
  LoadState state = LoadState.loading;
  ApiException? error;
  ReadingStatus? filter;
  LibrarySort sort = LibrarySort.recentlyAdded;
  bool busy = false;
  bool _disposed = false;
  ReadingStatistics get statistics =>
      ReadingStatistics.fromEntries(entries, DateTime.now().year);

  LibraryBookDetails detailsFor(Book book) =>
      LibraryBookDetails.join(book, entries);

  List<LibraryEntry> get visibleEntries =>
      entries
          .where((entry) => filter == null || entry.status == filter)
          .toList()
        ..sort(switch (sort) {
          LibrarySort.recentlyAdded => (a, b) => b.createdAt.compareTo(
            a.createdAt,
          ),
          LibrarySort.title => (a, b) => a.title.toLowerCase().compareTo(
            b.title.toLowerCase(),
          ),
          LibrarySort.progress => (a, b) => (b.readingProgress ?? -1).compareTo(
            a.readingProgress ?? -1,
          ),
        });

  void setFilter(ReadingStatus? value) {
    filter = value;
    _notify();
  }

  void setSort(LibrarySort value) {
    sort = value;
    _notify();
  }

  Future<void> refresh() async {
    if (busy) return;
    busy = true;
    error = null;
    if (entries.isEmpty) state = LoadState.loading;
    _notify();
    try {
      entries = List.unmodifiable(await _repository.getAll(userId));
      _setState();
    } on ApiException catch (exception) {
      error = exception;
      if (entries.isEmpty) state = LoadState.error;
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<LibraryEntry?> getById(String id) =>
      _mutate(() => _repository.getById(id));

  Future<LibraryEntry?> save(LibraryEntry entry) => _mutate(() async {
    if (entry.id.isEmpty &&
        entry.bookId.isNotEmpty &&
        entries.any((item) => item.bookId == entry.bookId)) {
      throw const ClientException(409);
    }
    final saved = entry.id.isEmpty
        ? await _repository.create(entry)
        : await _repository.update(entry);
    entries = List.unmodifiable([
      ...entries.where((item) => item.id != saved.id),
      saved,
    ]);
    return saved;
  });

  Future<bool> delete(String id) async =>
      await _mutate(() async {
        await _repository.delete(id);
        entries = List.unmodifiable(entries.where((entry) => entry.id != id));
        return true;
      }) ??
      false;

  Future<T?> _mutate<T>(Future<T> Function() action) async {
    if (busy) return null;
    busy = true;
    error = null;
    _notify();
    try {
      final result = await action();
      _setState();
      return result;
    } on ApiException catch (exception) {
      error = exception;
      return null;
    } finally {
      busy = false;
      _notify();
    }
  }

  void _setState() =>
      state = entries.isEmpty ? LoadState.empty : LoadState.data;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
