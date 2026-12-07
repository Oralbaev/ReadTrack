import '../models/user_session.dart';

abstract interface class AuthRepository {
  Future<UserSession?> restore();
  Future<UserSession?> signIn(String email, String password);
  Future<void> signOut();
}
