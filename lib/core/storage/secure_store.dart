import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SecureStore {
  Future<String?> readToken();
  Future<void> writeToken(String token);
  Future<void> clearToken();
}

class FlutterSecureStore implements SecureStore {
  const FlutterSecureStore(this.storage);
  final FlutterSecureStorage storage;
  static const _key = 'readtrack.session';

  @override
  Future<String?> readToken() => storage.read(key: _key);
  @override
  Future<void> writeToken(String token) =>
      storage.write(key: _key, value: token);
  @override
  Future<void> clearToken() => storage.delete(key: _key);
}

class InMemorySecureStore implements SecureStore {
  String? _token;

  @override
  Future<String?> readToken() async => _token;
  @override
  Future<void> writeToken(String token) async => _token = token;
  @override
  Future<void> clearToken() async => _token = null;
}
