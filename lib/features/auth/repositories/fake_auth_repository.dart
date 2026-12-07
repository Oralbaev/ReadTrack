import '../../../core/storage/secure_store.dart';
import '../models/user_session.dart';
import 'auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  const FakeAuthRepository(this._store);

  final SecureStore _store;
  static const email = 'reader@example.com';
  static const password = 'ReadTrack123';
  static const _token = 'readtrack-demo-session-v1';
  static const session = UserSession(userId: 'demo-reader', email: email);

  @override
  Future<UserSession?> restore() async =>
      await _store.readToken() == _token ? session : null;

  @override
  Future<UserSession?> signIn(String address, String secret) async {
    if (address.trim().toLowerCase() != email || secret != password) {
      return null;
    }
    await _store.writeToken(_token);
    return session;
  }

  @override
  Future<UserSession?> signInDemo() => signIn(email, password);

  @override
  Future<void> signOut() => _store.clearToken();
}
