import 'dart:convert';
import 'dart:developer';

import '../../../core/api/json_fields.dart';
import '../../../core/storage/app_files.dart' as files;
import '../models/book_page.dart';

class CatalogueCache {
  CatalogueCache({this.read = files.readText, this.write = files.writeText});

  final Future<String?> Function(String) read;
  final Future<void> Function(String, String) write;
  final _recent = <String, Json>{};
  Future<void> _pending = Future.value();
  static const _name = 'catalogue.json';

  String _key(String query, int page, int limit) =>
      jsonEncode([query, page, limit]);

  Future<Json> _stored() async {
    final text = await read(_name);
    return text == null
        ? {}
        : requiredField<Json>({'cache': jsonDecode(text)}, 'cache');
  }

  Future<BookPage?> find(String query, int page, int limit) async {
    final key = _key(query, page, limit);
    try {
      final json = _recent[key] ?? field<Json>(await _stored(), key);
      return json == null ? null : BookPage.fromCache(json);
    } on Exception catch (error) {
      log('Unable to read catalogue cache', name: 'storage', error: error);
      return null;
    }
  }

  Future<void> save(String query, int page, int limit, BookPage result) {
    final key = _key(query, page, limit);
    final json = result.toCache(DateTime.now());
    _recent.remove(key);
    _recent[key] = json;
    if (_recent.length > 16) _recent.remove(_recent.keys.first);
    return _pending = _pending.then((_) async {
      try {
        Json stored;
        try {
          stored = await _stored();
        } on FormatException catch (error) {
          log(
            'Replacing invalid catalogue cache',
            name: 'storage',
            error: error,
          );
          stored = {};
        }
        stored.remove(key);
        stored[key] = json;
        if (stored.length > 16) stored.remove(stored.keys.first);
        await write(_name, jsonEncode(stored));
      } on Exception catch (error) {
        log('Unable to persist catalogue cache', name: 'storage', error: error);
      }
    });
  }
}
