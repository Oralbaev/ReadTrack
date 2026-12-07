import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/load_state.dart';
import '../models/book.dart';
import '../repositories/book_repository.dart';

class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(
    this._repository, {
    this.pageSize = 4,
    this.debounceDuration = const Duration(milliseconds: 450),
  });

  final BookRepository _repository;
  final int pageSize;
  final Duration debounceDuration;
  List<Book> books = const [];
  LoadState state = LoadState.loading;
  ApiException? error;
  DateTime? cachedAt;
  bool hasMore = false;
  bool loadingMore = false;
  String _query = '';
  int _generation = 0;
  int _page = 0;
  Timer? _debounce;

  void search(String value) {
    final query = value.trim();
    if (query == _query) return;
    _query = query;
    final generation = ++_generation;
    _debounce?.cancel();
    _reset();
    _debounce = Timer(debounceDuration, () => unawaited(_load(generation, 1)));
  }

  Future<void> refresh() {
    _debounce?.cancel();
    final generation = ++_generation;
    _reset();
    return _load(generation, 1);
  }

  void _reset() {
    books = const [];
    state = LoadState.loading;
    error = null;
    cachedAt = null;
    hasMore = false;
    loadingMore = false;
    _page = 0;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (loadingMore || !hasMore) return;
    loadingMore = true;
    error = null;
    notifyListeners();
    await _load(_generation, _page + 1);
  }

  Future<void> _load(int generation, int page) async {
    try {
      final result = await _repository.search(
        _query,
        page: page,
        limit: pageSize,
      );
      if (generation != _generation) return;
      books = List.unmodifiable(
        {
          for (final book in [...books, ...result.books]) book.id: book,
        }.values,
      );
      cachedAt = result.cachedAt ?? cachedAt;
      hasMore = result.hasMore;
      _page = page;
      state = books.isEmpty ? LoadState.empty : LoadState.data;
    } on ApiException catch (exception) {
      if (generation != _generation) return;
      error = exception;
      if (page == 1) state = LoadState.error;
    } finally {
      if (generation == _generation) {
        loadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<Book> details(Book book) => _repository.getDetails(book);

  @override
  void dispose() {
    _debounce?.cancel();
    _generation++;
    super.dispose();
  }
}
