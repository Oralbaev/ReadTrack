import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/env.dart';
import '../../../core/routing/routes.dart';
import '../../../core/widgets/book_cover.dart';
import '../../../core/widgets/feedback_panel.dart';
import '../../library/models/library_entry.dart';
import '../../library/providers/library_notifier.dart';
import '../models/book.dart';
import '../providers/catalogue_notifier.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen(this.summary, {super.key});
  final Book summary;

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  Book? _book;
  ApiException? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final book = await context.read<CatalogueNotifier>().details(
        widget.summary,
      );
      if (mounted) setState(() => _book = book);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openLink() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final uri = Uri.https(Env.catalogueHost, '/works/${widget.summary.id}');
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on Exception catch (error) {
      debugPrint('Book link could not open: ${error.runtimeType}');
    }
    if (mounted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open the book link.')),
      );
    }
  }

  Future<void> _add(Book book) async {
    final result = await Navigator.pushNamed<LibraryEntry>(
      context,
      Routes.entry,
      arguments: book,
    );
    if (!mounted || result == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Added to My Library.')));
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryNotifier>();
    final book = _book ?? widget.summary;
    final joined = library.detailsFor(book);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Book details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ..._metadata(joined.book, theme),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(12),
              child: LinearProgressIndicator(),
            ),
          if (_error case final error?)
            FeedbackPanel(
              error.message,
              label: error is NotFoundException ? 'Go back' : 'Retry',
              onAction: error is NotFoundException
                  ? () => Navigator.maybePop(context)
                  : _load,
            ),
          const SizedBox(height: 12),
          _libraryAction(joined.book, joined.entry, library.busy),
          OutlinedButton.icon(
            onPressed: Env.useFakes ? null : _openLink,
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open in Open Library'),
          ),
          ..._description(joined.book, theme),
        ],
      ),
    );
  }

  List<Widget> _metadata(Book book, ThemeData theme) => [
    Center(
      child: BookCover(
        title: book.title,
        url: book.coverUrl,
        width: 116,
        height: 158,
        allowNetwork: !Env.useFakes && _error is! NoConnectionException,
      ),
    ),
    const SizedBox(height: 16),
    Text(
      book.title,
      style: theme.textTheme.headlineMedium,
      textAlign: TextAlign.center,
    ),
    Text(
      book.authorNames,
      textAlign: TextAlign.center,
      style: theme.textTheme.titleMedium,
    ),
    const SizedBox(height: 12),
    Text(
      '${book.year ?? 'Year unknown'} · ${book.totalPages == null ? 'Pages unknown' : '${book.totalPages} pages'}',
      textAlign: TextAlign.center,
    ),
  ];

  Widget _libraryAction(Book book, LibraryEntry? entry, bool busy) {
    if (entry != null) {
      return Text(
        'In My Library · ${entry.status.label} · ${entry.pagesRead} pages read'
        '${entry.percentageCompleted == null ? '' : ' (${entry.percentageCompleted}%)'}',
      );
    }
    return FilledButton.icon(
      onPressed: busy ? null : () => _add(book),
      icon: const Icon(Icons.bookmark_add_outlined),
      label: const Text('Add to My Library'),
    );
  }

  List<Widget> _description(Book book, ThemeData theme) => [
    const SizedBox(height: 16),
    Text('Description', style: theme.textTheme.titleLarge),
    Text(book.description ?? 'No description available.'),
    const SizedBox(height: 12),
    if (book.subjects.isNotEmpty)
      Wrap(
        spacing: 8,
        children: [
          for (final subject in book.subjects.take(12))
            Chip(label: Text(subject)),
        ],
      ),
  ];
}
