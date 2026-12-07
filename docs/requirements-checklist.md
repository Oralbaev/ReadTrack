# Course requirements audit

`REQUIREMENTS.md` identifies R13 as nested API JSON. It describes the rest of the work by feature and names the R1–R45 and F1–F18 ranges without their numbered definitions. The source course briefs are needed to match the remaining IDs. The implementation evidence below follows the supplied specification.

| Specified requirement | Status | Evidence and remaining action |
| --- | --- | --- |
| Nested Open Library JSON (R13) | Completed | `lib/features/catalogue/models/book.dart`, `author.dart`, `test/features/catalogue/models/book_test.dart`. Verified against a public work response. |
| Server search, pagination, retry, offline cache | Completed | `lib/features/catalogue/repositories/http_book_repository.dart`, `catalogue_cache.dart`, `test/features/catalogue/repositories/book_repository_test.dart`. |
| REST CRUD | Partial | `lib/features/library/repositories/http_library_repository.dart`, `test/features/library/repositories/library_repository_test.dart`. Run live CRUD once the owned MockAPI URL is supplied. |
| Typed errors, bearer isolation and 401 | Completed | `lib/core/api/api_client.dart`, `api_exception.dart`, `test/core/api/api_client_test.dart`, `lib/main.dart`. |
| Session and secure storage | Completed | `lib/features/auth/providers/auth_notifier.dart`, `lib/core/storage/secure_store.dart`, `test/features/auth/providers/auth_notifier_test.dart`. |
| Four screen states and request lifecycle | Completed | `lib/features/catalogue/providers/catalogue_notifier.dart`, `lib/features/library/providers/library_notifier.dart`, `test/widget_test.dart`. |
| Library form, dirty navigation and server-confirmed operations | Completed | `lib/features/library/screens/library_entry_form.dart`, `library_screen.dart`, `test/widget_test.dart`. |
| Profile settings and camera permissions | Partial | `lib/features/settings/screens/settings_screen.dart`, `settings_notifier.dart`, `android/app/src/main/AndroidManifest.xml`. Verify on the course phone. |
| Reading progress, reviews and goal | Completed | `lib/features/library/models/library_entry.dart`, `lib/features/statistics/models/reading_statistics.dart`, `test/features/statistics/models/reading_statistics_test.dart`. |
| Filter, sort and data join | Completed | `lib/features/library/providers/library_notifier.dart`, `lib/features/library/models/library_book_details.dart`, `test/features/library/providers/library_notifier_test.dart` and `test/features/library/models/library_entry_test.dart`. |
| Material 3, adaptive view and large text | Completed | `lib/core/theme/readtrack_theme.dart`, `lib/core/widgets/adaptive_results.dart`, `test/widget_test.dart`. |
| Fake Mode, Preferences, Android file cache | Completed | `lib/core/env.dart`, `lib/core/storage/app_files_io.dart`, `lib/features/settings/repositories/settings_repository.dart`, `env/fake.json`. |
| Architecture and automated checks | Completed | `tool/check_layers.dart`, `tool/check_layers.ps1`, `tool/check_layers.sh`, `analysis_options.yaml`. |
| Release signing and two GitHub releases | Partial | `android/app/build.gradle.kts`, `README.md`, local `v1.0.0` and `v1.1.0` tags. Requires keystore, authorized remote and APK uploads. |

## Numbered rubric

Pending here means the numbered definition must be supplied and matched against the evidence above.

| Lab 2 | Status and evidence | Final Project | Status and evidence |
| --- | --- | --- | --- |
| R1 | Pending — Lab 2 source rubric | F1 | Pending — Final Project source rubric |
| R2 | Pending — Lab 2 source rubric | F2 | Pending — Final Project source rubric |
| R3 | Pending — Lab 2 source rubric | F3 | Pending — Final Project source rubric |
| R4 | Pending — Lab 2 source rubric | F4 | Pending — Final Project source rubric |
| R5 | Pending — Lab 2 source rubric | F5 | Pending — Final Project source rubric |
| R6 | Pending — Lab 2 source rubric | F6 | Pending — Final Project source rubric |
| R7 | Pending — Lab 2 source rubric | F7 | Pending — Final Project source rubric |
| R8 | Pending — Lab 2 source rubric | F8 | Pending — Final Project source rubric |
| R9 | Pending — Lab 2 source rubric | F9 | Pending — Final Project source rubric |
| R10 | Pending — Lab 2 source rubric | F10 | Pending — Final Project source rubric |
| R11 | Pending — Lab 2 source rubric | F11 | Pending — Final Project source rubric |
| R12 | Pending — Lab 2 source rubric | F12 | Pending — Final Project source rubric |
| R13 | Completed — work-response model and nested JSON test above | F13 | Pending — Final Project source rubric |
| R14 | Pending — Lab 2 source rubric | F14 | Pending — Final Project source rubric |
| R15 | Pending — Lab 2 source rubric | F15 | Pending — Final Project source rubric |
| R16 | Pending — Lab 2 source rubric | F16 | Pending — Final Project source rubric |
| R17 | Pending — Lab 2 source rubric | F17 | Pending — Final Project source rubric |
| R18 | Pending — Lab 2 source rubric | F18 | Pending — Final Project source rubric |
| R19 | Pending — Lab 2 source rubric |  |  |
| R20 | Pending — Lab 2 source rubric |  |  |
| R21 | Pending — Lab 2 source rubric |  |  |
| R22 | Pending — Lab 2 source rubric |  |  |
| R23 | Pending — Lab 2 source rubric |  |  |
| R24 | Pending — Lab 2 source rubric |  |  |
| R25 | Pending — Lab 2 source rubric |  |  |
| R26 | Pending — Lab 2 source rubric |  |  |
| R27 | Pending — Lab 2 source rubric |  |  |
| R28 | Pending — Lab 2 source rubric |  |  |
| R29 | Pending — Lab 2 source rubric |  |  |
| R30 | Pending — Lab 2 source rubric |  |  |
| R31 | Pending — Lab 2 source rubric |  |  |
| R32 | Pending — Lab 2 source rubric |  |  |
| R33 | Pending — Lab 2 source rubric |  |  |
| R34 | Pending — Lab 2 source rubric |  |  |
| R35 | Pending — Lab 2 source rubric |  |  |
| R36 | Pending — Lab 2 source rubric |  |  |
| R37 | Pending — Lab 2 source rubric |  |  |
| R38 | Pending — Lab 2 source rubric |  |  |
| R39 | Pending — Lab 2 source rubric |  |  |
| R40 | Pending — Lab 2 source rubric |  |  |
| R41 | Pending — Lab 2 source rubric |  |  |
| R42 | Pending — Lab 2 source rubric |  |  |
| R43 | Pending — Lab 2 source rubric |  |  |
| R44 | Pending — Lab 2 source rubric |  |  |
| R45 | Pending — Lab 2 source rubric |  |  |
