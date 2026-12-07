# ReadTrack — Flutter Final Project & Lab 2

## 1. Основная задача

Разработай с нуля полноценное Flutter-приложение ReadTrack для университетского курса Mobile Development.

Приложение должно одновременно соответствовать требованиям Lab 2 REST API Client (R1–R45) и Final Project (F1–F18).

Преподаватель разрешил использовать один проект для защиты Lab 2 и Final Project при наличии дополнительных функциональных возможностей.

ReadTrack — приложение для поиска книг, управления личной библиотекой, отслеживания прогресса чтения и просмотра статистики.

Главный приоритет — рабочая функциональность, соответствие требованиям курса, простота архитектуры, читаемость кода и возможность самостоятельно объяснить и изменить любой участок кода на защите.

Если в рабочей директории находятся документы Lab_02_REST_API_Client.docx и Final_Project_Brief.docx, сначала полностью изучи их и используй как источник требований.

Не ограничивайся созданием плана. Самостоятельно реализуй приложение, проведи проверки и исправь обнаруженные ошибки.

## 2. Ограничения

- Использовать Flutter и Dart.
- Основная платформа — Android.
- По возможности обеспечить запуск в Chrome для удобной разработки и тестирования.
- Весь интерфейс приложения должен быть на английском языке.
- Весь код, названия классов, переменных, методов и документация — на английском языке.
- Использовать Material 3.
- Использовать Provider и ChangeNotifier.
- Использовать пакет http для сетевых запросов.
- Не использовать Riverpod, Bloc, Cubit, GetIt, Dio, Freezed, Firebase, GraphQL.
- Не использовать генерацию кода для моделей.
- Не использовать избыточную Clean Architecture с UseCases, Entities, DTO Mappers и многочисленными промежуточными слоями.
- Не писать собственный backend.
- Не создавать абстракции без практической необходимости.
- Не добавлять функциональность, не связанную с назначением приложения или требованиями курса.
- Не использовать print().
- Не оставлять пустые catch-блоки.
- Не использовать оператор ! без объяснения его безопасности.
- Не использовать ! внутри fromJson.
- Один основной класс на файл, кроме случаев, когда Dart требует совместного размещения связанных sealed-классов.
- Не создавать utils.dart.
- Методы build не должны превышать 60 строк.
- Не изменять другие проекты за пределами текущей рабочей директории.
- Не изменять глобальную конфигурацию Git.
- Не создавать фиктивные результаты тестирования, скриншоты, отзывы, участников команды или историю разработки.

Код должен быть понятен студенту, который изучал Flutter в течение одного семестра. Предпочитай простые и очевидные решения сложным архитектурным паттернам.

## 3. Функциональность приложения

Пользователь должен иметь возможность:

1. Войти в приложение.
2. Искать книги по названию и автору.
3. Просматривать каталог книг.
4. Просматривать подробную информацию о книге.
5. Добавлять книгу в личную библиотеку.
6. Изменять информацию о книге в личной библиотеке.
7. Удалять книгу из библиотеки.
8. Устанавливать статус чтения.
9. Указывать количество прочитанных страниц.
10. Оставлять оценку и личный отзыв.
11. Просматривать статистику чтения.
12. Устанавливать годовую цель чтения.
13. Фильтровать и сортировать личную библиотеку.
14. Переключать светлую и тёмную темы.
15. Устанавливать фотографию профиля.
16. Выходить из аккаунта.
17. Просматривать ранее загруженный каталог без интернета.
18. Запускать все основные сценарии приложения в Fake Mode без доступа к сети.

Не реализовывать социальную сеть, чат, рекомендации на основе AI, оплату, скачивание книг или чтение электронных книг внутри приложения.

## 4. Экраны

Реализовать минимум восемь полноценных экранов.

### Login Screen

- Email.
- Password.
- Валидация полей.
- Кнопка Sign In.
- Loading indicator.
- Обработка ошибки авторизации.
- Блокировка повторного нажатия во время авторизации.
- Возможность использовать демонстрационный аккаунт.
- Понятный переход в основное приложение после входа.

### Catalogue Screen

- Каталог книг из Open Library API.
- Поиск по названию или автору.
- Поиск через API, а не локальная фильтрация всего каталога.
- Debounce примерно 400–500 ms.
- Серверная пагинация или infinite scroll.
- Обложка, название, автор и год публикации.
- Pull-to-refresh.
- Loading, Error, Empty, Data states.
- Retry.
- Offline cache banner.
- List layout на смартфоне.
- Grid layout при ширине от 600 px через LayoutBuilder.
- Переход на Book Details Screen.

### Book Details Screen

- Обложка книги.
- Название.
- Авторы.
- Описание.
- Год публикации, если доступен.
- Количество страниц, если доступно.
- Категории или subjects.
- Отображение данных из реального вложенного JSON-объекта.
- Кнопка Add to My Library.
- Информация о том, добавлена ли книга в библиотеку.
- Кнопка Open in Open Library через url_launcher.
- Обработка false, возвращаемого launchUrl.
- Корректные placeholder-значения для отсутствующих полей и изображений.

### My Library Screen

- Список сохранённых книг из CRUD API.
- Loading, Error, Empty, Data states.
- Retry и Pull-to-refresh.
- Фильтрация по статусу.
- Сортировка по названию, дате добавления или прогрессу.
- Отображение прогресса чтения.
- Переход к редактированию.
- Удаление с confirmation dialog.
- Корректное отображение результата серверной операции.
- Честное отображение offline-состояния и последней ошибки.
- Не показывать успешное сохранение или удаление, если серверная операция завершилась ошибкой.
- Адаптивный List/Grid layout с breakpoint 600 px.

### Library Entry Form Screen

Один экран для создания и редактирования записи.

Поля:

- Book title или выбранная книга.
- Reading status.
- Total pages.
- Pages read.
- Rating от 1 до 5, необязательный.
- Personal review, необязательный.
- Date added или reading start date.

Требования:

- Использовать Form и GlobalKey<FormState>.
- Использовать TextEditingController внутри State.
- Освобождать контроллеры в dispose().
- DropdownButtonFormField для статуса.
- DatePicker через showDatePicker.
- Поле даты readOnly.
- AutovalidateMode.onUserInteraction.
- Ошибки валидации рядом с полями.
- Pages read не может быть отрицательным.
- Total pages должен быть положительным, когда количество страниц известно.
- Pages read не может превышать Total pages.
- Корректно обрабатывать книги с неизвестным количеством страниц.
- Form должна прокручиваться при открытой клавиатуре.
- TextInputAction.next и done.
- onTapOutside для закрытия клавиатуры.
- PopScope для подтверждения выхода из изменённой формы.
- Чистая форма не требует подтверждения.
- Успешное сохранение не вызывает подтверждение выхода.
- Возвращать сохранённый объект через Navigator.pop.
- Вызывающий экран должен проверять null и mounted.
- Блокировать повторное сохранение во время HTTP-запроса.
- Показывать небольшой progress indicator на кнопке сохранения.

### Statistics Screen

Дополнительная функциональность Final Project:

- Total books.
- Books to read.
- Currently reading.
- Finished books.
- Total pages read.
- Average rating.
- Annual reading goal.
- Прогресс достижения годовой цели.
- Empty state, если библиотека пуста.
- Возможность перейти к каталогу из empty state.

Реализовать вычисления статистики в модели или ChangeNotifier, а не внутри build().

Не использовать тяжёлые библиотеки графиков. Достаточно карточек, LinearProgressIndicator и простых встроенных Flutter-виджетов.

### Settings / Profile Screen

- Display name.
- Email или идентификатор текущего пользователя.
- Profile photo.
- Light / Dark / System theme.
- Default library filter.
- Annual reading goal.
- About application.
- Sign Out.
- Подтверждение выхода из аккаунта.

Все настройки должны сохраняться после перезапуска приложения.

### About Screen

Отображать:

- Application name.
- Version.
- Build number.
- Build mode: debug, profile или release.
- Environment.
- Catalogue API host.
- Collection API host.
- Fake Mode status.
- Licences через стандартный Flutter LicensePage.

Версию получать через package_info_plus, а не хранить вручную в строке.

## 5. UI/UX

Создай аккуратный современный интерфейс приложения для чтения книг.

Использовать:

- Material 3.
- Единую цветовую палитру.
- Светлую и тёмную темы.
- Читаемую типографику.
- Единообразные отступы.
- Карточки книг с обложками.
- Простые progress indicators.
- ChoiceChip для фильтрации.
- Понятные сообщения об ошибках.
- Skeleton или обычный CircularProgressIndicator для загрузки.
- Placeholder для отсутствующих обложек.

Основная навигация через NavigationBar:

- Discover.
- My Library.
- Statistics.
- Settings.

Login, Details, Form и About открываются отдельными маршрутами.

Использовать константы маршрутов.

Не добавлять вручную BackButton или leading там, где стандартный AppBar самостоятельно предоставляет кнопку возврата.

Не использовать сложные анимации, нестандартные navigation frameworks или избыточные визуальные эффекты.

Обеспечить работоспособность интерфейса при максимальном системном размере текста. Проверить отсутствие overflow.

## 6. API

Приложение должно использовать два независимых REST API.

### Public Catalogue API — Open Library

Использовать:

https://openlibrary.org

Поиск книг:

GET /search.json

Параметры:

- q
- page
- limit

Подробная информация:

GET /works/{workId}.json

При необходимости использовать endpoints авторов и editions.

Обложки получать через Open Library Covers API:

https://covers.openlibrary.org

Перед реализацией проверить реальные ответы API и актуальную структуру JSON.

Важно: поисковые результаты Open Library могут содержать преимущественно плоские данные. Для выполнения R13 необходимо использовать реальный вложенный JSON-объект из detail endpoint, например вложенные ссылки на авторов или структурированное описание.

Не придумывать структуру JSON.

Корректно обрабатывать:

- отсутствующие поля;
- nullable значения;
- пустые массивы;
- description в виде строки или вложенного объекта;
- отсутствие количества страниц;
- числовые значения разных типов;
- отсутствующие обложки;
- неправильные типы полей.

Добавить разумные ограничения частоты запросов. Не отправлять запрос на каждое нажатие клавиши без debounce.

### Collection CRUD API — MockAPI.io

Использовать MockAPI.io или другой разрешённый преподавателем hosted mock REST backend.

Основной ресурс:

/libraryEntries

Реализовать:

- GET /libraryEntries
- GET /libraryEntries/{id}
- POST /libraryEntries
- PUT /libraryEntries/{id}
- DELETE /libraryEntries/{id}

Использовать реальные HTTP-методы и корректные Content-Type.

Create должен учитывать ожидаемый HTTP 201.

Delete должен поддерживать HTTP 200 и 204.

Collection backend должен сохранять данные между перезапусками приложения.

Если для создания MockAPI-проекта требуется участие пользователя, не выдумывать существующий URL и не использовать случайный чужой backend.

В этом случае:

1. Полностью реализовать HttpLibraryRepository.
2. Полностью реализовать FakeLibraryRepository.
3. Подготовить конфигурацию backend URL.
4. Создать пример JSON-схемы ресурса.
5. Написать короткую пошаговую инструкцию по созданию ресурса в MockAPI.io.
6. Сообщить пользователю, какой URL необходимо предоставить.
7. Продолжить реализацию остальных требований без остановки.

Не заменять серверный CRUD исключительно локальным SharedPreferences.

MockAPI использовать только как учебный backend. Не хранить там реальные пароли, чувствительную информацию или реальные токены доступа.

## 7. Архитектура

Использовать простую feature-first архитектуру.

Пример структуры:

    lib/
    ├── main.dart
    ├── core/
    │   ├── api/
    │   ├── storage/
    │   ├── theme/
    │   ├── routing/
    │   ├── widgets/
    │   └── env.dart
    └── features/
        ├── auth/
        ├── catalogue/
        ├── library/
        ├── statistics/
        ├── settings/
        └── about/

Внутри основных features:

    feature/
    ├── models/
    ├── repositories/
    ├── providers/
    ├── screens/
    └── widgets/

Не создавать пустые папки или бессмысленные классы только ради структуры.

Основные полноценные feature-модули:

- Auth.
- Catalogue.
- Library.
- Settings.

Statistics может использовать данные Library через публичный интерфейс или внедрённую зависимость. Не создавать искусственный backend для статистики.

About может быть частью Settings, если это уменьшает количество ненужных абстракций.

Все модели, repositories, providers и экраны должны иметь очевидную принадлежность к соответствующему feature.

Соблюдать направление зависимостей:

Screen → ChangeNotifier → Repository interface → Repository implementation → ApiClient.

Screen не должен обращаться к ApiClient напрямую.

Repository не должен знать о BuildContext, Navigator, SnackBar или UI.

ChangeNotifier не должен содержать BuildContext, Navigator или SnackBar.

main.dart является composition root.

Только composition root выбирает Http или Fake implementation.

Использовать constructor dependency injection.

## 8. Модели

Создать необходимые immutable-модели.

### Book

Пример полей:

- String id
- String title
- List<Author> authors
- String? description
- int? firstPublishYear
- int? totalPages
- String? coverUrl
- List<String> subjects

Точный состав определить по реальным ответам Open Library.

### Author

Пример полей:

- String id
- String? name

Использовать реальные вложенные данные Open Library.

### LibraryEntry

Минимум шесть полей. Предлагаемая структура:

- String id
- String bookId
- String title
- String? coverUrl
- ReadingStatus status
- int? totalPages
- int pagesRead
- int? rating
- String? review
- DateTime createdAt
- DateTime? finishedAt
- String userId

ReadingStatus:

- wantToRead
- reading
- finished

### UserSession

Минимальная модель состояния авторизации.

### AppSettings

- Theme preference.
- Display name.
- Default filter.
- Annual reading goal.
- Profile photo path.

### ReadingStatistics

Модель, содержащая вычисленную статистику чтения.

Для моделей использовать:

- final fields;
- const constructors, где возможно;
- fromJson;
- toJson;
- copyWith;
- корректные nullable types;
- DateTime.parse или безопасный вариант с явной обработкой ошибки;
- преобразование чисел через num;
- immutable collections.

Не использовать небезопасное as double для JSON-чисел.

Неправильные типы JSON должны преобразовываться на уровне Repository в BadResponseException с названием ресурса и проблемного поля.

Реализовать derived values:

- readingProgress;
- percentageCompleted;
- remainingPages;
- finished books count;
- averageRating;
- annualGoalProgress.

Для неизвестного количества страниц или нулевой цели избежать деления на ноль.

Для Final Project реализовать модель, объединяющую данные каталога и коллекции, например LibraryBookDetails или BookWithReadingProgress.

Эта модель должна действительно объединять данные двух ресурсов по bookId. Добавить соответствующий тест. Не считать простое копирование title из каталога полноценным join.

## 9. ApiClient

Создать единый ApiClient в core/api/.

Использовать http.Client через constructor injection.

ApiClient должен поддерживать:

- GET.
- POST.
- PUT.
- DELETE.
- HTTPS.
- Uri.https.
- Query parameters.
- JSON encoding и decoding.
- Content-Type: application/json.
- Accept: application/json.
- Timeout 10 секунд.
- Authorization: Bearer, где это требуется.
- Централизованную проверку HTTP status codes.
- Централизованное преобразование сетевых ошибок.
- Корректное освобождение http.Client.

Структура должна позволять одному клиентскому компоненту работать с двумя API hosts.

Токен должен получаться внутри ApiClient из SecureStore.

Не передавать токен в Repository, ChangeNotifier или UI.

Не отправлять токен авторизации в публичный Open Library API или другие сторонние hosts.

Обработать:

- SocketException.
- TimeoutException.
- http.ClientException.
- FormatException.
- Некорректный JSON.
- HTTP 401.
- HTTP 404.
- Другие 4xx.
- HTTP 5xx.

В debug mode использовать log() из dart:developer с name: 'api'.

Логировать:

- HTTP method.
- Request path.
- Status code.
- Request duration.

Не логировать токены, пароли и чувствительные данные.

В release mode отключить сетевые debug logs.

Если Web требует отдельной обработки сетевых исключений, использовать минимальное условное разделение platform-specific кода. Android должен оставаться основной платформой.

## 10. Sealed Exceptions

Создать sealed class ApiException.

Минимальные subclasses:

- UnauthorizedException.
- NotFoundException.
- NoConnectionException.
- ServerException.
- ClientException.
- BadResponseException.

ServerException должен содержать statusCode.

BadResponseException должен содержать resource и field, где это возможно.

Использовать exhaustive switch при преобразовании ошибок в пользовательские сообщения.

Не использовать default в exhaustive switch.

Отображать конкретные сообщения:

- 401: session expired, возвращение к Login.
- 404: resource no longer exists, возможность вернуться назад.
- 5xx: server error с HTTP status code и Retry.
- No connection: честное offline-состояние.
- Bad response: понятное общее сообщение пользователю, подробность поля в debug log.
- Другие 4xx: понятное сообщение об ошибке запроса.

Не проглатывать ошибки молча.

## 11. Repository Pattern

Для каждого API resource создать abstract interface class.

Реальные и Fake implementations:

- BookRepository.
- HttpBookRepository.
- FakeBookRepository.
- LibraryRepository.
- HttpLibraryRepository.
- FakeLibraryRepository.

Для авторизации и хранения использовать аналогичные простые интерфейсы там, где они позволяют тестировать код.

LibraryRepository должен поддерживать:

- getAll;
- getById;
- create;
- update;
- delete.

BookRepository должен поддерживать:

- search;
- pagination;
- getById или getDetails.

Fake repositories должны:

- работать полностью без сети;
- использовать детерминированные данные;
- содержать небольшой набор реалистичных книг;
- поддерживать полный CRUD;
- поддерживать поиск и пагинацию;
- возвращать стабильные идентификаторы;
- уметь воспроизводить ошибки по заданному сценарию;
- позволять тестировать loading, error, empty и data states.

Не использовать случайные результаты, мешающие воспроизводимости тестов.

Не использовать HTTP внутри Fake repositories.

## 12. State Management

Использовать пакет provider и ChangeNotifier.

Создать необходимые классы:

- AuthNotifier.
- CatalogueNotifier.
- LibraryNotifier.
- SettingsNotifier.
- StatisticsNotifier, если действительно нужен отдельный notifier.

Каждый ChangeNotifier получает зависимости через constructor.

Реализовать состояния:

- Loading.
- Error.
- Empty.
- Data.

Допускается простой enum или sealed state, если он действительно делает код понятнее.

Не добавлять сложные state management abstractions.

Использовать:

- context.watch в build.
- context.read в callbacks.
- context.select для отдельных маленьких UI-компонентов.

Добавить короткий комментарий рядом с select, объясняющий, почему обновляется только выбранная часть интерфейса.

Например, badge с количеством книг или индикатор прогресса.

Не использовать context.read для получения реактивных данных внутри build.

Не создавать Future непосредственно в build.

Обработать завершение асинхронной операции после dispose.

Предотвратить race condition при быстром изменении поискового запроса.

Отменять или игнорировать устаревшие запросы через простой request generation counter или другой понятный механизм.

При покидании экрана во время запроса не должно быть ошибок setState after dispose или notifyListeners after dispose.

## 13. Authentication

Допускается Fake Login, поскольку преподаватель разрешает fake или real authentication.

Не создавать собственный сервер авторизации.

Реализовать:

- FakeAuthRepository.
- AuthNotifier.
- SecureStore abstraction.
- FlutterSecureStore implementation.
- InMemorySecureStore для unit tests.

Сценарий:

1. Пользователь открывает приложение.
2. Приложение проверяет наличие сохранённой сессии.
3. При отсутствии сессии открывается Login Screen.
4. При наличии сессии открывается основное приложение.
5. После успешного входа демонстрационный токен сохраняется в flutter_secure_storage.
6. После перезапуска сессия восстанавливается.
7. Sign Out удаляет токен и возвращает на Login.
8. HTTP 401 от защищённого API завершает текущую сессию и возвращает пользователя на Login.

Явно обозначить в документации, что Fake Login является учебной демонстрацией авторизации, а не настоящей системой безопасности.

Не сохранять пароль.

Не хранить токен в SharedPreferences.

Не добавлять фиктивную серверную проверку токена в MockAPI, если backend её не поддерживает.

Не отправлять чувствительные пользовательские данные в публичный mock backend.

## 14. Storage

Использовать три разных типа хранения.

### flutter_secure_storage

- Session token.

### shared_preferences

- Theme preference.
- Default filter.
- Display name.
- Annual reading goal.
- Profile photo path.
- Другие небольшие настройки.

Настройки загружать до runApp, чтобы избежать неправильной темы при запуске.

### File cache через path_provider

Сохранять последние успешные результаты каталога в getApplicationDocumentsDirectory().

Хранить:

- Search query.
- Cached items.
- Timestamp.
- Необходимую информацию о странице.

При NoConnectionException:

- Если существует подходящий кеш, вернуть cached data.
- Показать stale banner.
- Отобразить время последнего обновления.
- Если кеша нет, показать честный offline error state.

Не показывать stale banner при обычной успешной загрузке из сети.

Retry должен повторно обращаться к API.

Не использовать getTemporaryDirectory для долговременных пользовательских данных.

Для Web при необходимости предусмотреть простую совместимую реализацию кеша или явно задокументировать, что обязательное файловое кеширование проверяется на Android.

## 15. Device Features

Реализовать фотографию профиля с помощью:

- image_picker.
- permission_handler.
- path_provider.

Запрашивать разрешение на камеру только после нажатия соответствующей кнопки.

Обрабатывать:

- granted;
- denied;
- permanentlyDenied;
- restricted;
- другие применимые статусы разрешений.

При permanentlyDenied:

- показать понятный dialog;
- предложить Open Settings;
- использовать openAppSettings().

Если пользователь отменил выбор фотографии и image_picker вернул null, не считать это ошибкой.

Копировать выбранную фотографию в постоянную директорию приложения.

Сохранять путь в SharedPreferences.

Фотография должна сохраняться после перезапуска.

Добавить необходимые Android permissions.

Если создаётся iOS-платформа, добавить необходимые usage descriptions в Info.plist.

Не запрашивать лишние разрешения при запуске.

Для Web использовать корректное platform-specific поведение, не допуская падения приложения из-за отсутствующего Android plugin API.

## 16. Offline и Fake Mode

Добавить Environment configuration:

core/env.dart

Поддерживать:

- USE_FAKES.
- APP_ENV.
- CATALOGUE_HOST.
- COLLECTION_BASE_URL.

Использовать const String.fromEnvironment и bool.fromEnvironment только в core/env.dart.

Подготовить:

env/dev.json

env/prod.json

env/fake.json

Не помещать секреты в env-файлы, доступные в репозитории.

Fake mode должен запускаться командой:

    flutter run --dart-define=USE_FAKES=true

В Fake Mode всё приложение должно работать без интернета:

- Login.
- Catalogue.
- Book Details.
- Search.
- Pagination.
- My Library.
- Create.
- Update.
- Delete.
- Statistics.
- Settings.
- About.

Использовать локальные placeholder-обложки, если изображения из сети недоступны.

Не допускать скрытых сетевых запросов из Fake Mode.

Реальная конфигурация должна запускаться через:

    flutter run --dart-define-from-file=env/prod.json

Не переключать окружение редактированием исходного кода.

Если существует developer environment switch, он должен быть доступен только в kDebugMode.

## 17. Final Project Features

Помимо стандартного CRUD реализовать дополнительные функциональные возможности:

### Reading Progress

Показывать процент прочтения и количество оставшихся страниц.

### Reading Statistics

Вычислять количество книг по статусам, количество прочитанных страниц и среднюю оценку.

### Annual Reading Goal

Пользователь задаёт годовую цель. Приложение отображает количество завершённых книг за текущий год и прогресс цели.

### Ratings and Reviews

Пользователь может сохранять и редактировать оценку и личный отзыв.

### Filtering and Sorting

Фильтровать библиотеку по статусу, сортировать по дате, названию и прогрессу.

Не изменять исходный список сервера при сортировке in-place.

### Catalogue and Library Join

Хотя бы один экран должен объединять данные из двух API resources.

Например, Book Details Screen показывает актуальную информацию Open Library и пользовательский reading progress из LibraryRepository.

Объединение выполнять в модели или соответствующем notifier, а не в build.

Добавить тест для этого сценария.

## 18. Testing

Тесты писать одновременно с реализацией функциональности, а не только после завершения проекта.

Минимум 15 проходящих Flutter-тестов, выполняющихся offline менее чем за 15 секунд на подходящем окружении.

Не включать реальные HTTP-запросы в unit/widget tests.

Структура test/ должна отражать структуру lib/.

Реализовать минимум следующие тесты.

### Model tests

- Book.fromJson с корректными данными.
- Вложенный Author или другой nested object.
- Nullable fields.
- Некорректный тип поля.
- LibraryEntry.fromJson.
- JSON round-trip.
- Reading progress.
- Некорректные значения страниц.
- ReadingStatistics.
- Join двух ресурсов.

### ApiClient tests

Использовать MockClient из package:http/testing.dart.

Проверить:

- HTTP 200.
- HTTP 201.
- HTTP 204.
- HTTP 401.
- HTTP 404.
- HTTP 500 или 503.
- SocketException или эквивалентную сетевую ошибку.
- Timeout.
- Некорректный JSON.

Для timeout-теста использовать короткий внедряемый timeout или контролируемое виртуальное время, чтобы не замедлять suite.

### Repository tests

- Fake search.
- Fake pagination.
- Fake CRUD.
- JSON mapping.
- BadResponseException при неправильных полях.
- Cache fallback при отсутствии сети.

### ChangeNotifier tests

Для каждого основного ChangeNotifier минимум два осмысленных теста.

Проверить:

- Успешную загрузку.
- NoConnectionException.
- Изменение loading state.
- Error и Retry.
- Create/update/delete.
- Предотвращение повторного запроса.
- Фильтрацию.
- Сортировку.
- Корректную обработку dispose.
- Игнорирование устаревших результатов поиска.

### Widget tests

Минимум один widget test для каждой основной feature.

Обязательно:

- Auth Gate.
- Catalogue error state и Retry.
- My Library error state и Retry.
- Empty state.
- Form validation.
- Delete confirmation.
- Statistics.
- Settings.
- Проверка адаптивного layout.
- Проверка большого системного текста.

Каждое важное бизнес-правило, заявленное в документации или на защите, должно иметь тест.

Не добавлять бессмысленные тесты только ради количества.

## 19. Code Quality

Добавить analysis_options.yaml с flutter_lints.

Включить:

- avoid_print.
- unawaited_futures.

Использовать unawaited только там, где действительно намеренно не ожидается Future.

Обеспечить:

    flutter analyze

Результат: 0 issues.

Выполнить:

    dart format .

Проверить, что повторное форматирование не вносит изменений.

Выполнить:

    flutter test

Все тесты должны проходить.

Создать:

tool/check_layers.sh

Скрипт должен проверять архитектурные ограничения:

- package:http импортируется только в core/api/ и *_repository.dart;
- presentation не обращается напрямую к ApiClient;
- запрещённые зависимости между слоями;
- остальные обоснованные правила архитектуры.

При успешной проверке скрипт не должен выводить ошибок.

По возможности создать эквивалент tool/check_layers.ps1 для удобного запуска на Windows.

Не подавлять lint warnings только ради успешного analyze.

Исправлять реальные проблемы.

## 20. Release

Настроить Android applicationId:

com.readtrack.app

Использовать собственное название ReadTrack.

Создать оригинальную простую иконку приложения, связанную с книгами.

Настроить:

- Adaptive launcher icon.
- Splash screen.
- Android 12 splash.
- INTERNET permission в основном AndroidManifest.xml.
- Необходимые permissions.
- Корректные application name и package name.

Использовать значения minSdk, versionCode и versionName из Flutter configuration там, где это требуется.

Настроить release signing через пользовательский keystore.

Не использовать debug signing для итогового release APK.

Добавить в .gitignore:

- key.properties;
- *.jks;
- *.keystore;
- локальные секреты;
- build artifacts;
- signing passwords.

Если нужен пароль или участие пользователя для создания keystore, подготовить конфигурацию и точные команды, но не выдумывать пароль и не публиковать его в репозитории.

Подготовить две версии:

- v1.0.0, milestone.
- v1.1.0, final release.

Соответствующие версии pubspec:

- 1.0.0+1.
- 1.1.0+2.

Для milestone использовать реально работоспособное состояние проекта минимум с пятью экранами и десятью тестами.

Для final release — полный функционал.

Сохранять реальные последовательные milestones через Git-коммиты и теги. Не фальсифицировать даты и не утверждать, что milestone был сдан преподавателю вовремя.

Команда release build:

    flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols/v1.1.0 --dart-define-from-file=env/prod.json

Подготовить аналогичную команду для Fake Mode.

Основной release APK — arm64-v8a.

Сохранять debug symbols отдельно для каждой версии.

Подготовить GitHub Releases:

- v1.0.0.
- v1.1.0.

Каждый Release должен содержать соответствующий arm64 APK.

Если нет авторизованного GitHub CLI или удалённого репозитория, не создавать фиктивные releases. Подготовить локальные теги и команды публикации.

Не публиковать проект во внешний GitHub-репозиторий без предоставленного пользователем remote и разрешения.

Установка APK на физический телефон и проверка через mobile data должны быть отмечены как ручной шаг, если отсутствует подключённое устройство.

## 21. Documentation

Подготовить минимальную, но достаточную документацию по требованиям курса.

Не создавать многочисленные ненужные отчёты.

### README.md

Содержимое:

- Назначение приложения в одном предложении.
- Main features.
- Четыре реальных скриншота приложения.
- Инструкции запуска.
- Инструкции Fake Mode.
- Инструкции Real API Mode.
- Build instructions.
- Architecture overview примерно в пяти строках.
- Test count.
- Результаты реально выполненных flutter analyze и flutter test.
- Team table.
- Ссылка на Decisions.
- Release checklist из четырнадцати пунктов.
- Ссылка на двухминутную запись основного сценария, если запись реально создана.

Не использовать фиктивные скриншоты или ссылки.

Если скриншоты или запись требуют ручного участия пользователя, добавить понятный TODO и инструкцию.

### TEAM.md

- Owners.
- Workflow.
- Contributions.
- Decisions.
- API providers и base URLs.
- Ownership каждого основного feature.
- Ownership core/api, storage, tests и release.

Если имена участников неизвестны, использовать явно отмеченные placeholders, которые пользователь заполнит самостоятельно.

Не создавать фиктивного второго разработчика.

Не изменять Git identity.

Не фальсифицировать git shortlog.

Не создавать фиктивные Pull Requests и reviews.

Если проект выполняется индивидуально, отметить, что это нужно согласовать с преподавателем.

### PROPOSAL.md

Одна страница:

- Target user.
- Product purpose.
- Features.
- Screens.
- APIs.
- Models.
- Storage.
- Device feature.
- Team split.
- Risks и mitigation.

Не утверждать, что proposal был одобрен преподавателем, если подтверждения нет.

### CHANGELOG.md

Минимум две записи:

- v1.0.0.
- v1.1.0.

Описывать только действительно реализованные изменения.

### docs/decisions.md

10–15 коротких архитектурных решений.

Для каждого:

- Decision.
- Reason.
- Rejected alternative.
- Owner.

Например:

- Provider instead of Riverpod.
- Constructor injection instead of service locator.
- Repository interfaces instead of direct HTTP from UI.
- Secure storage instead of SharedPreferences for tokens.
- File cache instead of temporary directory.
- Fake repositories for offline defence.
- Sealed exceptions instead of generic errors.

### docs/packages.md

Для каждого пакета из pubspec.yaml указать:

- Purpose.
- Publisher.
- Release date.
- Supported platforms.
- Pub points.
- Important dependencies.
- Краткий verdict.

Проверять реальные сведения о пакетах. Если информация недоступна, отметить это, а не выдумывать данные.

### docs/trace.md

Создать пример реально воспроизведённой и исправленной ошибки.

Указать:

- Error message.
- First application stack frame.
- File.
- Line and column.
- Cause.
- Fix.
- Regression test.

Не оставлять намеренно сломанный код в финальной версии.

### docs/defence-guide.md

Создать краткое руководство для подготовки студента к защите.

Описать:

1. Application startup flow.
2. Project structure.
3. Authentication flow.
4. Catalogue search flow.
5. CRUD flow.
6. State management.
7. HTTP error handling.
8. Storage.
9. Offline cache.
10. Fake Mode.
11. Unit tests.
12. Widget tests.
13. Release configuration.

Для каждого раздела указать точные пути к файлам и короткое объяснение ответственности классов.

Дополнительно включить задания из Defence Pool преподавателя:

- Add nullable model field.
- Add HTTP 429 exception.
- Change timeout.
- Add filter.
- Add sorting.
- Add cross-field validator.
- Duplicate library entry.
- Show cache age.
- Add counter using select.
- Write widget test for HTTP 503.
- Open browser link.
- Move a value between storage types.
- Change environment display.
- Find and fix a planted defect.
- Write a red-first regression test.
- Bump application version.

Для каждого задания указать, какие файлы студент должен изменить.

Не делать этот документ чрезмерно длинным.

## 22. Git Workflow

Если текущая папка не является Git-репозиторием, инициализировать Git.

Реализовывать проект последовательными этапами с отдельными осмысленными локальными коммитами.

Предлагаемая последовательность:

1. Initialize Flutter project and application structure.
2. Add immutable models and JSON tests.
3. Implement API client and typed exceptions.
4. Add repository interfaces and fake implementations.
5. Implement authentication and secure storage.
6. Implement catalogue and book details.
7. Implement library CRUD and forms.
8. Add offline cache and environment configuration.
9. Implement settings and profile photo.
10. Complete milestone version 1.0.0.
11. Add reading statistics, goals and final features.
12. Complete adaptive layouts and accessibility.
13. Complete regression tests and architecture checks.
14. Configure release version 1.1.0.
15. Add project documentation.

Не создавать один гигантский коммит со всем проектом.

Не переписывать Git history без необходимости.

Коммиты должны соответствовать реально выполненным изменениям.

Не создавать фиктивные contributions, reviews или даты.

Если требования парной работы нельзя выполнить индивидуально, явно перечислить это среди оставшихся ручных действий.

## 23. Проверка перед завершением

Не завершать работу сразу после написания файлов.

Последовательно выполнить:

    flutter --version
    flutter doctor
    flutter pub get
    dart format .
    flutter analyze
    flutter test

Запустить layer checks.

При наличии Chrome проверить запуск приложения в Fake Mode.

При наличии Android SDK проверить Android build.

При наличии подключённого устройства проверить запуск приложения.

При наличии реального MockAPI URL проверить полноценный REST CRUD.

Проверить основные сценарии:

- First launch.
- Login.
- Session restoration.
- Book search.
- Pagination.
- Book details.
- Create library entry.
- Edit library entry.
- Delete confirmation.
- Statistics.
- Theme switching.
- Profile photo.
- Fake Mode.
- No internet.
- Offline cache.
- Retry.
- HTTP 401.
- HTTP 404.
- HTTP 500.
- Invalid JSON.
- Keyboard handling.
- Large text.
- Adaptive layout.
- About.
- Logout.

Исправлять обнаруженные ошибки.

Если выполнение отдельной проверки невозможно из-за отсутствия SDK, API credentials, keystore, физического устройства или авторизации GitHub, явно сообщить об этом.

Не утверждать, что тесты или сборки прошли, если они не были реально выполнены.

## 24. Итоговый аудит требований

Создать docs/requirements-checklist.md.

Перечислить каждое требование:

- R1–R45.
- F1–F18.

Для каждого указать:

- Status: Completed / Partial / Pending.
- Evidence: точный путь к файлу, тесту или release artifact.
- Remaining action, если есть.

Не объединять все требования в одну общую отметку Completed.

Особенно внимательно проверить:

- Nested JSON models.
- Server-side search.
- Full REST CRUD.
- Sealed exceptions.
- Authorization header.
- 401 auth gate.
- Constructor injection.
- Four states.
- Dirty form PopScope.
- Request lifecycle.
- Offline cache.
- Secure storage.
- SharedPreferences.
- Camera permissions.
- Feature-first architecture.
- Tests.
- Adaptive screens.
- Data join.
- Release signing.
- Two releases.
- Documentation.

## 25. Финальный результат

После завершения реализации предоставить краткий итоговый отчёт пользователю на русском языке.

Отчёт должен содержать:

1. Что реализовано.
2. Итоговую структуру проекта.
3. Список основных экранов.
4. Использованные packages.
5. Объяснение архитектуры.
6. Количество тестов и фактические результаты их выполнения.
7. Результат flutter analyze.
8. Результат layer checks.
9. Команды запуска Fake Mode и Real API Mode.
10. Команды сборки APK.
11. Состояние требований R1–R45 и F1–F18.
12. Незавершённые требования и объективные причины.
13. Список необходимых ручных действий.
14. Список созданных Git-коммитов.
15. Какие файлы студенту нужно изучить в первую очередь перед защитой.

Не делать огромный итоговый отчёт.

Основное время потратить на рабочее приложение, качество кода, тестирование и соответствие требованиям.

Начинай с проверки рабочей директории и Flutter environment. Затем реализуй весь проект последовательно, не останавливаясь после создания плана. При необходимости внешних данных продолжай независимые части реализации и перечисли оставшиеся блокеры в финальном отчёте.

Главная цель: полноценное, красивое, простое для понимания Flutter-приложение, которое студент сможет самостоятельно защитить и изменить без помощи AI.