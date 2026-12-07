import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../models/user_session.dart';
import '../repositories/auth_repository.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository);

  final AuthRepository _repository;
  UserSession? session;
  String? error;
  bool busy = false;
  bool initialized = false;
  bool _disposed = false;

  Future<void> restore() async {
    try {
      session = await _repository.restore();
    } on Exception catch (exception) {
      log('Could not restore session', name: 'auth', error: exception);
      error = 'The saved session could not be restored.';
    } finally {
      initialized = true;
      _notify();
    }
  }

  Future<void> signIn(String email, String password) =>
      _signIn(() => _repository.signIn(email, password));

  Future<void> signInDemo() => _signIn(_repository.signInDemo);

  Future<void> _signIn(Future<UserSession?> Function() attempt) async {
    if (busy) return;
    busy = true;
    error = null;
    _notify();
    try {
      session = await attempt();
      if (session == null) error = 'Check your email and password.';
    } on Exception catch (exception) {
      log('Could not save session', name: 'auth', error: exception);
      error = 'Could not start a session. Please retry.';
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> signOut({bool expired = false}) async {
    if (busy || session == null) return;
    busy = true;
    _notify();
    try {
      await _repository.signOut();
      session = null;
      error = expired ? 'Your session expired. Sign in again.' : null;
    } on Exception catch (exception) {
      log('Could not clear session', name: 'auth', error: exception);
      if (expired) session = null;
      error = 'Could not clear the saved session.';
    } finally {
      busy = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
