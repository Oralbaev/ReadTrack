import 'package:flutter/material.dart';

class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.title,
    this.url,
    this.width = 62,
    this.height = 86,
    this.allowNetwork = true,
  });

  final String title;
  final String? url;
  final double width;
  final double height;
  final bool allowNetwork;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tint = switch (title.codeUnits.fold(0, (a, b) => a + b) % 3) {
      0 => colors.primaryContainer,
      1 => colors.secondaryContainer,
      _ => colors.tertiaryContainer,
    };
    final placeholder = ColoredBox(
      color: tint,
      child: Center(
        child: Icon(
          Icons.auto_stories_outlined,
          size: width * .48,
          color: colors.onSurface,
        ),
      ),
    );
    final source = url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: width,
        height: height,
        child: source == null || !allowNetwork
            ? placeholder
            : Image.network(
                source,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
                frameBuilder: (_, child, frame, _) =>
                    frame == null ? placeholder : child,
              ),
      ),
    );
  }
}
