import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/env.dart';
import '../../../core/routing/routes.dart';
import '../../../core/widgets/adaptive_results.dart';
import '../../../core/widgets/book_cover.dart';
import '../../../core/widgets/feedback_panel.dart';
import '../../../core/widgets/load_state.dart';
import '../models/library_entry.dart';
import '../providers/library_notifier.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  Future<void> _edit(BuildContext context, [LibraryEntry? entry]) async {
    final library = context.read<LibraryNotifier>();
    try {
      final current = entry == null ? null : await library.getById(entry.id);
      if (!context.mounted) return;
      final saved = await Navigator.pushNamed<LibraryEntry>(
        context,
        Routes.entry,
        arguments: current,
      );
      if (context.mounted && saved != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Book saved.')));
      }
    } on ApiException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, LibraryEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove book?'),
        content: Text('Remove “${entry.title}” from My Library?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;
    final library = context.read<LibraryNotifier>();
    final removed = await library.delete(entry.id);
    if (context.mounted && removed) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Book removed.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryNotifier>();
    final entries = library.visibleEntries;
    return RefreshIndicator(
      onRefresh: context.read<LibraryNotifier>().refresh,
      child: CustomScrollView(
        key: const PageStorageKey('library'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: _controls(context, library),
            ),
          ),
          if (library.error != null && library.state != LoadState.error)
            SliverToBoxAdapter(child: _error(context, library)),
          if (library.state == LoadState.loading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (library.state == LoadState.error)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _error(context, library),
            )
          else if (entries.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: FeedbackPanel(
                library.entries.isEmpty
                    ? 'Your library is empty. Add a book to begin tracking it.'
                    : 'No books match this filter.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              sliver: AdaptiveResults(
                count: entries.length,
                item: (context, index) {
                  final entry = entries[index];
                  return _EntryCard(
                    entry: entry,
                    offline: library.error is NoConnectionException,
                    edit: library.busy ? null : () => _edit(context, entry),
                    remove: library.busy
                        ? null
                        : () => _confirmDelete(context, entry),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _error(BuildContext context, LibraryNotifier library) => FeedbackPanel(
    library.error?.message ?? 'Could not load your library.',
    icon: Icons.cloud_off_outlined,
    onAction: context.read<LibraryNotifier>().refresh,
  );

  Widget _controls(BuildContext context, LibraryNotifier library) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: library.busy ? null : () => _edit(context),
            icon: const Icon(Icons.add),
            label: const Text('Add book'),
          ),
          PopupMenuButton<LibrarySort>(
            tooltip: 'Sort library',
            onSelected: context.read<LibraryNotifier>().setSort,
            initialValue: library.sort,
            itemBuilder: (_) => [
              for (final sort in LibrarySort.values)
                PopupMenuItem(value: sort, child: Text(sort.label)),
            ],
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Sort · ${library.sort.label}'),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          for (final status in [null, ...ReadingStatus.values])
            ChoiceChip(
              label: Text(status?.label ?? 'All'),
              selected: library.filter == status,
              onSelected: (_) =>
                  context.read<LibraryNotifier>().setFilter(status),
            ),
        ],
      ),
    ],
  );
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.entry,
    required this.offline,
    this.edit,
    this.remove,
  });
  final LibraryEntry entry;
  final bool offline;
  final VoidCallback? edit;
  final VoidCallback? remove;

  @override
  Widget build(BuildContext context) {
    final progress = entry.readingProgress;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BookCover(
                  title: entry.title,
                  url: entry.coverUrl,
                  allowNetwork: !Env.useFakes && !offline,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(entry.status.label),
                      Text('${entry.pagesRead} pages read'),
                      if (entry.remainingPages case final remaining?)
                        Text('$remaining left · ${entry.percentageCompleted}%'),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Book actions',
                  enabled: edit != null,
                  onSelected: (action) =>
                      action == 'edit' ? edit?.call() : remove?.call(),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Remove')),
                  ],
                ),
              ],
            ),
            if (progress != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: LinearProgressIndicator(
                  value: progress,
                  semanticsLabel: 'Reading progress',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
