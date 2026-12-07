import 'dart:convert';

import '../../../core/api/api_exception.dart';
import '../../../core/api/json_fields.dart';
import '../models/library_entry.dart';
import 'library_repository.dart';

class FakeLibraryRepository implements LibraryRepository {
  FakeLibraryRepository({this.failure, this.read, this.write});

  final ApiException? Function()? failure;
  final Future<String?> Function()? read;
  final Future<void> Function(String)? write;
  List<LibraryEntry>? _entries;
  Future<void> _pendingWrite = Future.value();
  int _sequence = 0;

  Future<List<LibraryEntry>> _load() async {
    final error = failure?.call();
    if (error != null) throw error;
    final entries = _entries;
    if (entries != null) return entries;
    try {
      final raw = await read?.call();
      final loaded = raw == null
          ? <LibraryEntry>[]
          : array<Json>({
              'entries': jsonDecode(raw),
            }, 'entries').map(LibraryEntry.fromJson).toList();
      return _entries ??= loaded;
    } on FormatException catch (error) {
      throw BadResponseException('demo library', error.message);
    } on Exception {
      throw const StorageException();
    }
  }

  Future<void> _save(List<LibraryEntry> entries) async {
    try {
      await write?.call(
        jsonEncode(entries.map((entry) => entry.toJson()).toList()),
      );
      _entries = entries;
    } on Exception {
      throw const StorageException();
    }
  }

  Future<T> _serialize<T>(Future<T> Function() operation) {
    final next = _pendingWrite.then((_) => operation());
    // The caller receives the error; later writes can still run.
    _pendingWrite = next.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return next;
  }

  @override
  Future<List<LibraryEntry>> getAll(String userId) async {
    await _pendingWrite;
    return (await _load()).where((entry) => entry.userId == userId).toList();
  }

  @override
  Future<LibraryEntry> getById(String id) async {
    await _pendingWrite;
    return (await _load()).firstWhere(
      (entry) => entry.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<LibraryEntry> create(LibraryEntry entry) => _serialize(() async {
    final entries = await _load();
    String id;
    do {
      id = 'demo-${++_sequence}';
    } while (entries.any((entry) => entry.id == id));
    final created = entry.copyWith(id: id);
    await _save([...entries, created]);
    return created;
  });

  @override
  Future<LibraryEntry> update(LibraryEntry entry) => _serialize(() async {
    final entries = [...await _load()];
    final index = entries.indexWhere((existing) => existing.id == entry.id);
    if (index < 0) throw const NotFoundException();
    entries[index] = entry;
    await _save(entries);
    return entry;
  });

  @override
  Future<void> delete(String id) => _serialize(() async {
    final entries = [...await _load()];
    final index = entries.indexWhere((entry) => entry.id == id);
    if (index < 0) throw const NotFoundException();
    entries.removeAt(index);
    await _save(entries);
  });
}
