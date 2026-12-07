import 'package:flutter_test/flutter_test.dart';
import 'package:readtrack/core/storage/secure_store.dart';
import 'package:readtrack/features/auth/providers/auth_notifier.dart';
import 'package:readtrack/features/auth/repositories/fake_auth_repository.dart';

void main() {
  test('sign-in stores token, restores session and expiry clears it', () async {
    final store = InMemorySecureStore();
    final repo = FakeAuthRepository(store);
    final notifier = AuthNotifier(repo);
    addTearDown(notifier.dispose);
    await notifier.restore();
    expect(notifier.session, isNull);
    await notifier.signIn(
      FakeAuthRepository.email,
      FakeAuthRepository.password,
    );
    expect((await repo.restore())?.userId, 'demo-reader');
    await notifier.signOut(expired: true);
    expect(notifier.error, contains('expired'));
    expect(await store.readToken(), isNull);
  });

  test(
    'invalid credentials report a failure without saving a session',
    () async {
      final store = InMemorySecureStore();
      final notifier = AuthNotifier(FakeAuthRepository(store));
      addTearDown(notifier.dispose);
      await notifier.signIn('fake@example.com', 'invalid');
      expect(notifier.error, contains('Check'));
      expect(notifier.busy, isFalse);
      expect(await store.readToken(), isNull);
    },
  );
}
