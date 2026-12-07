import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/app_files.dart' as files;
import 'core/storage/secure_store.dart';
import 'features/auth/providers/auth_notifier.dart';
import 'features/auth/repositories/fake_auth_repository.dart';
import 'features/catalogue/repositories/book_repository.dart';
import 'features/catalogue/repositories/catalogue_cache.dart';
import 'features/catalogue/repositories/fake_book_repository.dart';
import 'features/catalogue/repositories/http_book_repository.dart';
import 'features/library/repositories/fake_library_repository.dart';
import 'features/library/repositories/http_library_repository.dart';
import 'features/library/repositories/library_repository.dart';
import 'features/settings/providers/settings_notifier.dart';
import 'features/settings/repositories/settings_repository.dart';
import 'readtrack_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const secureStore = FlutterSecureStore(FlutterSecureStorage());
  final preferences = SharedPreferencesAsync();
  final settingsRepository = SettingsRepository(preferences);
  final settings = await settingsRepository.load();
  Uint8List? photo;
  if (settings.photoPath case final path?) {
    try {
      photo = await files.readPhoto(path);
    } on Exception catch (error) {
      debugPrint('Could not restore profile photo: ${error.runtimeType}');
    }
  }
  final auth = AuthNotifier(const FakeAuthRepository(secureStore));
  final api = Env.useFakes
      ? null
      : ApiClient.production(
          secureStore,
          protectedOrigin: Env.collectionBase?.origin,
          onUnauthorized: () => auth.signOut(expired: true),
        );
  final BookRepository books = api == null
      ? FakeBookRepository()
      : HttpBookRepository(api, Env.catalogueHost, CatalogueCache());
  final LibraryRepository library = api == null
      ? FakeLibraryRepository(
          read: () => preferences.getString('readtrack.demo.library'),
          write: (value) =>
              preferences.setString('readtrack.demo.library', value),
        )
      : HttpLibraryRepository(api, Env.collectionBase);

  runApp(
    ReadTrackApp(
      auth: auth,
      settings: SettingsNotifier(
        settings,
        settingsRepository.save,
        photo: photo,
      ),
      books: books,
      library: library,
      onDispose: api?.close,
    ),
  );
}
