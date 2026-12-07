import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readtrack/core/api/api_exception.dart';
import 'package:readtrack/core/storage/secure_store.dart';
import 'package:readtrack/features/auth/providers/auth_notifier.dart';
import 'package:readtrack/features/auth/repositories/fake_auth_repository.dart';
import 'package:readtrack/features/catalogue/repositories/fake_book_repository.dart';
import 'package:readtrack/features/library/screens/library_entry_form.dart';
import 'package:readtrack/features/library/repositories/fake_library_repository.dart';
import 'package:readtrack/features/settings/models/app_settings.dart';
import 'package:readtrack/features/settings/providers/settings_notifier.dart';
import 'package:readtrack/readtrack_app.dart';

import 'features/library/models/library_entry_test.dart';

Future<void> start(
  WidgetTester tester, {
  bool signedIn = true,
  FakeBookRepository? books,
  FakeLibraryRepository? library,
}) async {
  final store = InMemorySecureStore();
  final auth = FakeAuthRepository(store);
  if (signedIn) {
    await auth.signIn(FakeAuthRepository.email, FakeAuthRepository.password);
  }
  await tester.pumpWidget(
    ReadTrackApp(
      auth: AuthNotifier(auth),
      settings: SettingsNotifier(const AppSettings(), (_) async {}),
      books: books ?? FakeBookRepository(),
      library: library ?? FakeLibraryRepository(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('auth gate opens the catalogue after demo sign-in', (
    tester,
  ) async {
    await start(tester, signedIn: false);
    expect(find.text('Sign in'), findsOneWidget);
    await tester.tap(find.text('Use demo account'));
    await tester.pumpAndSettle();
    expect(find.text('Find your next read'), findsOneWidget);
  });

  testWidgets('catalogue error retries and returns to data', (tester) async {
    var failure = true;
    await start(
      tester,
      books: FakeBookRepository(
        failure: () => failure ? const ServerException(503) : null,
      ),
    );
    expect(find.textContaining('503'), findsOneWidget);
    failure = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Pride and Prejudice'), findsOneWidget);
  });

  testWidgets('library retries an offline error and displays an empty state', (
    tester,
  ) async {
    var offline = true;
    await start(
      tester,
      library: FakeLibraryRepository(
        failure: () => offline ? const NoConnectionException() : null,
      ),
    );
    await tester.tap(find.text('My Library').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Unable to connect'), findsOneWidget);
    offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your library is empty'), findsOneWidget);
  });

  testWidgets(
    'form validates crossed page counts and confirms discarding edits',
    (tester) async {
      await start(tester);
      await tester.tap(find.text('My Library').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add book'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Total pages (optional)'),
        '10',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Pages read'),
        '11',
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Pages read cannot exceed total pages.'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Your library is empty'), findsOneWidget);
    },
  );

  testWidgets(
    'details add returns the saved book and displays joined progress',
    (tester) async {
      await start(tester);
      await tester.tap(find.text('Pride and Prejudice'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to My Library'));
      await tester.pumpAndSettle();
      final save = find.text('Save book');
      await tester.scrollUntilVisible(
        save,
        200,
        scrollable: find
            .descendant(
              of: find.byType(LibraryEntryForm),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.textContaining('In My Library'), findsOneWidget);
      expect(find.text('Discard changes?'), findsNothing);
    },
  );

  testWidgets('delete requires confirmation', (tester) async {
    final repository = FakeLibraryRepository();
    await repository.create(sampleEntry(id: ''));
    await start(tester, library: repository);
    await tester.tap(find.text('My Library').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Book actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Remove book?'), findsOneWidget);
    expect(await repository.getAll('demo-reader'), hasLength(1));
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(await repository.getAll('demo-reader'), isEmpty);
  });

  testWidgets('statistics shows current reading and saves a new goal', (
    tester,
  ) async {
    final library = FakeLibraryRepository();
    await library.create(sampleEntry(id: ''));
    await start(tester, library: library);
    await tester.tap(find.text('Statistics').last);
    await tester.pumpAndSettle();
    expect(find.text('Currently reading'), findsOneWidget);
    expect(find.textContaining('of 12 books'), findsOneWidget);
    await tester.tap(find.text('Edit goal'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '24');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('of 24 books'), findsOneWidget);
  });

  testWidgets('empty statistics can navigate to Discover', (tester) async {
    await start(tester);
    await tester.tap(find.text('Statistics').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Browse catalogue'));
    await tester.pumpAndSettle();
    expect(find.text('Find your next read'), findsOneWidget);
  });

  testWidgets('settings switches dark theme', (tester) async {
    await start(tester);
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byTooltip('Change appearance'), 150);
    await tester.tap(find.byTooltip('Change appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets(
    'catalogue adapts to wide and narrow layouts with enlarged text',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(600, 720);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await start(tester);
      expect(find.byKey(const ValueKey('results-grid')), findsOneWidget);
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(599, 720);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('results-grid')), findsNothing);
      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('results-grid')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
