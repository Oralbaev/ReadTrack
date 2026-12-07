import 'package:flutter/material.dart';

class AdaptiveResults extends StatelessWidget {
  const AdaptiveResults({
    super.key,
    required this.count,
    required this.item,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
  });

  final EdgeInsets padding;

  final int count;
  final Widget Function(BuildContext, int) item;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.crossAxisExtent;
      if (width < 600) {
        return SliverPadding(
          padding: padding,
          sliver: SliverList.builder(itemCount: count, itemBuilder: item),
        );
      }
      // Use naturally sized rows so enlarged text can expand the cards.
      final columns = width >= 1000 ? 3 : 2;
      return SliverPadding(
        padding: padding,
        sliver: SliverList.builder(
          key: const ValueKey('results-grid'),
          itemCount: (count / columns).ceil(),
          itemBuilder: (context, row) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var column = 0; column < columns; column++)
                Expanded(
                  child: row * columns + column < count
                      ? item(context, row * columns + column)
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      );
    },
  );
}
