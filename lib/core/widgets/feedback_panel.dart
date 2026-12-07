import 'package:flutter/material.dart';

class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel(
    this.message, {
    super.key,
    this.icon = Icons.auto_stories_outlined,
    this.label,
    this.onAction,
  });

  final String message;
  final IconData icon;
  final String? label;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          if (onAction != null)
            TextButton(onPressed: onAction, child: Text(label ?? 'Retry')),
        ],
      ),
    ),
  );
}
