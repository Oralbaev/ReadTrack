import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/routes.dart';
import '../../../core/widgets/adaptive_results.dart';
import '../../../core/widgets/book_cover.dart';
import '../../../core/widgets/feedback_panel.dart';
import '../../../core/widgets/load_state.dart';
import '../models/book.dart';
import '../providers/catalogue_notifier.dart';

class CatalogueScreen extends StatelessWidget {
  const CatalogueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<CatalogueNotifier>();
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Find your next read',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Search by title or author',
                  prefixIcon: Icon(Icons.search),
                ),
                textInputAction: TextInputAction.search,
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                onChanged: context.read<CatalogueNotifier>().search,
                onSubmitted: (_) => context.read<CatalogueNotifier>().refresh(),
              ),
              if (catalogue.cachedAt case final time?)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Offline: saved ${MaterialLocalizations.of(context).formatShortDate(time.toLocal())} '
                    '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(time.toLocal()))}',
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: context.read<CatalogueNotifier>().refresh,
            child: CustomScrollView(
              key: const PageStorageKey('catalogue'),
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: switch (catalogue.state) {
                LoadState.loading => [
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
                LoadState.empty => [
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: FeedbackPanel('No books match your search.'),
                  ),
                ],
                LoadState.error => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: FeedbackPanel(
                      catalogue.error?.message ?? 'Could not load books.',
                      icon: Icons.cloud_off_outlined,
                      onAction: context.read<CatalogueNotifier>().refresh,
                    ),
                  ),
                ],
                LoadState.data => _results(context, catalogue),
              },
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _results(BuildContext context, CatalogueNotifier catalogue) => [
    SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      sliver: AdaptiveResults(
        count: catalogue.books.length,
        item: (context, index) => _BookCard(
          book: catalogue.books[index],
          allowNetwork: catalogue.cachedAt == null,
        ),
      ),
    ),
    if (catalogue.hasMore)
      SliverToBoxAdapter(
        child: Center(
          child: catalogue.loadingMore
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                )
              : catalogue.error != null
              ? FeedbackPanel(
                  catalogue.error?.message ?? 'Could not load more books.',
                  onAction: context.read<CatalogueNotifier>().loadMore,
                )
              : TextButton(
                  onPressed: context.read<CatalogueNotifier>().loadMore,
                  child: const Text('Load more'),
                ),
        ),
      ),
    const SliverToBoxAdapter(child: SizedBox(height: 16)),
  ];
}

class _BookCard extends StatelessWidget {
  const _BookCard({required this.book, required this.allowNetwork});
  final Book book;
  final bool allowNetwork;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () =>
          Navigator.pushNamed(context, Routes.details, arguments: book),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            BookCover(
              title: book.title,
              url: book.coverUrl,
              allowNetwork: allowNetwork,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(book.authorNames),
                  if (book.year case final year?) Text('$year'),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    ),
  );
}
