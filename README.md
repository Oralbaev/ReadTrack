# ReadTrack

ReadTrack helps readers discover books, manage a personal library, and track progress toward an annual reading goal.

- Search Open Library by title or author, browse result pages, and open book details.
- Track reading status, pages, ratings, and reviews. Filter and sort your library.
- View reading statistics, set a yearly goal, and choose a theme or profile photo.
- Read cached catalogue pages while offline or use the self-contained demo.

## Screenshots

Actual screenshots of v1.1.0 in Chrome, using Fake Mode. [Two-minute walkthrough](docs/readtrack-demo.webm).

| Sign in | Discover | My Library | Statistics |
| --- | --- | --- | --- |
| ![Sign-in screen](docs/screenshots/sign-in.png) | ![Discover screen](docs/screenshots/discover.png) | ![Library screen](docs/screenshots/library.png) | ![Statistics screen](docs/screenshots/statistics.png) |

## Run the app

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run -d chrome --dart-define-from-file=env/fake.json
```

Select **Use demo account** or enter `reader@example.com` and `ReadTrack123`. Fake Mode keeps its own library on the device and works without external API calls. Browser builds serve the app and renderer assets from the same origin.

### Real API Mode

1. Create a dedicated project in MockAPI and add the `libraryEntries` resource. [MockAPI setup](https://github.com/mockapi-io/docs/wiki/Getting-Started)
2. Add string fields `bookId`, `title`, `coverUrl`, `status`, `review` and `userId`. Add number fields `totalPages`, `pagesRead` and `rating`. Use ISO-8601 strings for `createdAt` and `finishedAt`. Keep the generated `id`. Optional values can be null. Use an empty resource or the [example entry](docs/mockapi-library-entry.json).
3. Copy `env/prod.json` to `env/prod.local.json`. Set `COLLECTION_BASE_URL` to your project's HTTPS prefix, such as `https://<your-project>.mockapi.io/api/v1`. The app appends `/libraryEntries`.
4. Run `flutter run --dart-define-from-file=env/prod.local.json`. After creating, editing, and reloading an entry, delete the demonstration record in the app.

The demo login establishes a local session and provides a sample bearer marker. MockAPI is a public classroom backend. Use sample entries and reviews for the live demo. Android uses a document-directory cache. Chrome keeps matching pages in browser storage for its current origin.

## Architecture

- `main.dart` selects real or fake repositories and restores preferences before rendering.
- `lib/core/api` owns HTTP, typed errors, and the secure token lookup.
- Feature screens react to Provider-backed ChangeNotifiers with injected repositories.
- Repositories parse immutable models and manage the catalogue cache or persistent demo records.
- Reading statistics and the book/library join derive from the collection state.

[Decisions](docs/decisions.md) · [Package inventory](docs/packages.md) · [Requirement audit](docs/requirements-checklist.md) · [Regression trace](docs/trace.md)

## Validation

Flutter 3.47.3 and Dart 3.13.3. Static analysis reported zero issues, formatting and layer checks passed, and all 43 offline tests passed. With the emulator stopped, the final offline run reached 43 passing tests in about 12 seconds. The milestone tag has 38 passing tests.

The Android debug APK and Chrome build succeeded. Android launch, demo sign-in, and search worked on the Pixel 7 emulator. The emulator's automation bridge intermittently lost its root window during the longer flow. The Chrome smoke test exercised login, details, save, the library, statistics, About, and session restoration with external requests blocked.

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
sh tool/check_layers.sh
```

Windows can use `powershell -File tool/check_layers.ps1`.

## Team

| Owner | Role |
| --- | --- |
| [Student name / ID] | Confirm ownership for the complete application, validation and release. |

See [TEAM.md](TEAM.md) for the workflow and feature ownership.

## Android release builds

Install Android SDK platform 37.0. The camera permissions plugin requires that compile SDK. [Android toolchain compatibility](https://developer.android.com/build/releases/about-agp#api-level-support)

Create a keystore locally and answer the password prompts. Keep the credentials and file private.

```powershell
keytool -genkeypair -v -keystore "$env:USERPROFILE/readtrack-release.jks" -storetype PKCS12 -keyalg RSA -keysize 2048 -validity 10000 -alias readtrack
```

Create `android/key.properties` with your actual values, using forward slashes in Windows paths. For a PKCS12 key, use the same prompted password in both password fields.

```properties
storeFile=C:/path/to/readtrack-release.jks
storePassword=<your store password>
keyAlias=readtrack
keyPassword=<your key password>
```

Build the configured real release and the offline alternative.

```sh
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols/v1.1.0 --dart-define-from-file=env/prod.local.json
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols/v1.1.0-fake --dart-define-from-file=env/fake.json
```

Preserve each APK before another build replaces it. The arm64 output is `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`. Build v1.0.0 from its own checkout with a local `android/key.properties`, environment file, and `build/symbols/v1.0.0` (or `v1.0.0-fake`) directory. For a GitHub repository you own and have approved for publication, push the two tags and attach each matching APK to its release.

```sh
git push origin v1.0.0 v1.1.0
gh release create v1.0.0 ./artifacts/readtrack-v1.0.0-arm64-v8a.apk --title "ReadTrack v1.0.0" --verify-tag
gh release create v1.1.0 ./artifacts/readtrack-v1.1.0-arm64-v8a.apk --title "ReadTrack v1.1.0" --verify-tag
```

## Release checklist

- [x] Version the working milestone and final source.
- [x] Configure the Android application ID and ReadTrack branding.
- [x] Configure launcher, splash, Internet, and camera permissions.
- [x] Keep signing files and local environment files ignored.
- [x] Exercise offline Fake Mode.
- [x] Verify Open Library response mapping and server search.
- [ ] Verify real MockAPI CRUD using the student-owned endpoint.
- [ ] Configure the student keystore.
- [ ] Build and preserve the signed v1.0.0 arm64 APK and symbols.
- [ ] Build and preserve the signed v1.1.0 arm64 APK and symbols.
- [ ] Install the signed APK on a physical phone and check camera, offline use, and mobile data.
- [x] Include real app screenshots.
- [x] Record the two-minute demonstration in Fake Mode.
- [ ] Publish both tagged releases with their matching APKs after repository authorization.
