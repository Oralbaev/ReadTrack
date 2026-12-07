import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/json_fields.dart';
import '../models/library_entry.dart';
import 'library_repository.dart';

class HttpLibraryRepository implements LibraryRepository {
  HttpLibraryRepository(this._api, this.baseUrl);

  final ApiClient _api;
  final Uri? baseUrl;
  static const _resource = 'libraryEntries';

  Uri _uri({String? id, String? userId}) {
    final base = baseUrl;
    if (base == null) throw const ConfigurationException();
    return base.replace(
      pathSegments: [
        ...base.pathSegments.where((segment) => segment.isNotEmpty),
        _resource,
        ?id,
      ],
      queryParameters: userId == null ? null : {'userId': userId},
    );
  }

  LibraryEntry _parse(Object? raw) {
    try {
      return LibraryEntry.fromJson(
        requiredField<Json>({'entry': raw}, 'entry'),
      );
    } on FormatException catch (error) {
      throw BadResponseException(_resource, error.message);
    }
  }

  @override
  Future<List<LibraryEntry>> getAll(String userId) async {
    final raw = await _api.get(_uri(userId: userId), authorized: true);
    if (raw is! List) throw BadResponseException(_resource, 'root');
    return raw.map(_parse).where((entry) => entry.userId == userId).toList();
  }

  @override
  Future<LibraryEntry> getById(String id) async =>
      _parse(await _api.get(_uri(id: id), authorized: true));

  @override
  Future<LibraryEntry> create(LibraryEntry entry) async =>
      _parse(await _api.post(_uri(), entry.toJson(), authorized: true));

  @override
  Future<LibraryEntry> update(LibraryEntry entry) async => _parse(
    await _api.put(_uri(id: entry.id), entry.toJson(), authorized: true),
  );

  @override
  Future<void> delete(String id) => _api.delete(_uri(id: id), authorized: true);
}
