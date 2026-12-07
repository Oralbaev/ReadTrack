import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/feedback_panel.dart';
import '../../../core/widgets/load_state.dart';
import '../../library/providers/library_notifier.dart';
import '../../settings/providers/settings_notifier.dart';
import '../../settings/screens/settings_value_dialog.dart';
import '../models/reading_statistics.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key, required this.openCatalogue});
  final VoidCallback openCatalogue;

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryNotifier>();
    final settings = context.watch<SettingsNotifier>();
    if (library.state == LoadState.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (library.state == LoadState.error) {
      return FeedbackPanel(
        library.error?.message ?? 'Could not load reading statistics.',
        onAction: context.read<LibraryNotifier>().refresh,
      );
    }
    final stats = library.statistics;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _goal(context, stats, settings),
        if (library.error case final error?)
          FeedbackPanel(
            error.message,
            onAction: context.read<LibraryNotifier>().refresh,
          ),
        if (stats.totalBooks == 0)
          FeedbackPanel(
            'Add a book to start tracking your reading.',
            label: 'Browse catalogue',
            onAction: openCatalogue,
          )
        else
          _metrics(context, stats),
      ],
    );
  }

  Widget _goal(
    BuildContext context,
    ReadingStatistics stats,
    SettingsNotifier settings,
  ) {
    final goal = settings.settings.annualGoal;
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Annual reading goal',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              '${stats.finishedThisYear} of $goal books finished in ${DateTime.now().year}',
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: stats.annualGoalProgress(goal),
              semanticsLabel: 'Annual goal progress',
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: settings.busy
                  ? null
                  : () => editReadingGoal(context, settings),
              child: const Text('Edit goal'),
            ),
            if (settings.error case final error?) Text(error),
          ],
        ),
      ),
    );
  }

  Widget _metrics(BuildContext context, ReadingStatistics stats) {
    final entries = [
      ('Total books', '${stats.totalBooks}', Icons.bookmarks_outlined),
      ('Want to read', '${stats.wantToRead}', Icons.bookmark_add_outlined),
      ('Currently reading', '${stats.reading}', Icons.auto_stories_outlined),
      ('Finished', '${stats.finished}', Icons.check_circle_outline),
      ('Pages read', '${stats.pagesRead}', Icons.menu_book_outlined),
      (
        'Average rating',
        stats.averageRating?.toStringAsFixed(1) ?? 'Unrated',
        Icons.star_outline,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 730
            ? 3
            : (constraints.maxWidth >= 360 ? 2 : 1);
        return Wrap(
          children: [
            for (final (label, value, icon) in entries)
              SizedBox(
                width: constraints.maxWidth / columns,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon),
                        const SizedBox(height: 8),
                        Text(
                          value,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(label),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
