import '../models/library_entry.dart';

abstract interface class LibraryRepository {
  Future<List<LibraryEntry>> getAll(String userId);
  Future<LibraryEntry> getById(String id);
  Future<LibraryEntry> create(LibraryEntry entry);
  Future<LibraryEntry> update(LibraryEntry entry);
  Future<void> delete(String id);
}
