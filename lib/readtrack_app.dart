import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routing/routes.dart';
import 'core/theme/readtrack_theme.dart';
import 'features/auth/providers/auth_notifier.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/catalogue/models/book.dart';
import 'features/catalogue/providers/catalogue_notifier.dart';
import 'features/catalogue/repositories/book_repository.dart';
import 'features/catalogue/screens/book_details_screen.dart';
import 'features/catalogue/screens/catalogue_screen.dart';
import 'features/library/models/library_entry.dart';
import 'features/library/providers/library_notifier.dart';
import 'features/library/repositories/library_repository.dart';
import 'features/library/screens/library_entry_form.dart';
import 'features/library/screens/library_screen.dart';
import 'features/settings/providers/settings_notifier.dart';
import 'features/settings/screens/about_screen.dart';
import 'features/settings/screens/settings_screen.dart';
import 'features/statistics/screens/statistics_screen.dart';

class ReadTrackApp extends StatefulWidget {
  const ReadTrackApp({
    super.key,
    required this.auth,
    required this.settings,
    required this.books,
    required this.library,
    this.onDispose,
  });

  final AuthNotifier auth;
  final SettingsNotifier settings;
  final BookRepository books;
  final LibraryRepository library;
  final VoidCallback? onDispose;

  @override
  State<ReadTrackApp> createState() => _ReadTrackAppState();
}

class _ReadTrackAppState extends State<ReadTrackApp> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.auth.restore());
  }

  @override
  void dispose() {
    widget.auth.dispose();
    widget.settings.dispose();
    widget.onDispose?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: widget.auth),
      ChangeNotifierProvider.value(value: widget.settings),
    ],
    child: Builder(
      builder: (context) {
        // Only theme changes need to rebuild MaterialApp.
        final theme = context.select(
          (SettingsNotifier notifier) => notifier.settings.theme,
        );
        return MaterialApp(
          title: 'ReadTrack',
          debugShowCheckedModeBanner: false,
          theme: readTrackTheme(Brightness.light),
          darkTheme: readTrackTheme(Brightness.dark),
          themeMode: theme,
          home: _AuthGate(widget.books, widget.library),
        );
      },
    ),
  );
}

class _AuthGate extends StatelessWidget {
  const _AuthGate(this.books, this.library);
  final BookRepository books;
  final LibraryRepository library;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    if (!auth.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final session = auth.session;
    if (session == null) return const LoginScreen();
    return MultiProvider(
      key: ValueKey(session.userId),
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final notifier = CatalogueNotifier(books);
            unawaited(notifier.refresh());
            return notifier;
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final notifier = LibraryNotifier(
              library,
              session.userId,
              filter: context.read<SettingsNotifier>().settings.defaultFilter,
            );
            unawaited(notifier.refresh());
            return notifier;
          },
        ),
      ],
      child: const _SessionRoutes(),
    );
  }
}

class _SessionRoutes extends StatefulWidget {
  const _SessionRoutes();

  @override
  State<_SessionRoutes> createState() => _SessionRoutesState();
}

class _SessionRoutesState extends State<_SessionRoutes> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => NavigatorPopHandler<Object?>(
    onPopWithResult: (_) => _navigator.currentState?.maybePop(),
    child: Navigator(key: _navigator, onGenerateRoute: _route),
  );

  Route<dynamic> _route(RouteSettings settings) {
    final argument = settings.arguments;
    final builder = switch (settings.name) {
      Routes.home => (_) => const _HomeScreen(),
      Routes.details when argument is Book => (_) => BookDetailsScreen(
        argument,
      ),
      Routes.entry => (_) => LibraryEntryForm(
        book: argument is Book ? argument : null,
        entry: argument is LibraryEntry ? argument : null,
      ),
      Routes.about => (_) => const AboutScreen(),
      _ => (_) => const Scaffold(body: Center(child: Text('Page not found.'))),
    };
    if (settings.name == Routes.entry) {
      return MaterialPageRoute<LibraryEntry>(
        settings: settings,
        builder: builder,
      );
    }
    return MaterialPageRoute<void>(settings: settings, builder: builder);
  }
}

class _HomeScreen extends StatefulWidget {
  const _HomeScreen();

  @override
  State<_HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<_HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    const titles = ['Discover', 'My Library', 'Statistics', 'Settings'];
    return Scaffold(
      appBar: AppBar(
        title: _index == 0
            ? const Row(
                children: [
                  Icon(Icons.auto_stories_outlined),
                  SizedBox(width: 10),
                  Text('ReadTrack'),
                ],
              )
            : Text(titles[_index]),
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: [
            const CatalogueScreen(),
            const LibraryScreen(),
            StatisticsScreen(openCatalogue: () => setState(() => _index = 0)),
            const SettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks),
            label: 'My Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Statistics',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
