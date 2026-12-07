# ReadTrack

ReadTrack is an English-language Material 3 app for finding books and tracking a personal library.

Run the offline demo on Android or Chrome.

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run -d chrome --dart-define-from-file=env/fake.json
```

Choose **Use demo account**, or enter `reader@example.com` and `ReadTrack123`. The account and bearer token are classroom demonstration data.

```sh
flutter analyze
flutter test
sh tool/check_layers.sh
```

On Windows, use `powershell -File tool/check_layers.ps1` for the layer check. See [Team](TEAM.md) and [Architecture decisions](docs/decisions.md).
