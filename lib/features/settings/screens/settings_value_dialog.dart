import 'package:flutter/material.dart';

import '../providers/settings_notifier.dart';

Future<String?> showSettingsValueDialog(
  BuildContext context, {
  required String title,
  required String value,
  bool number = false,
}) => showDialog<String>(
  context: context,
  useRootNavigator: false,
  builder: (_) => _SettingsValueDialog(title, value, number),
);

Future<void> editReadingGoal(
  BuildContext context,
  SettingsNotifier notifier,
) async {
  final input = await showSettingsValueDialog(
    context,
    title: 'Annual reading goal',
    value: '${notifier.settings.annualGoal}',
    number: true,
  );
  final goal = int.tryParse(input ?? '');
  if (context.mounted && goal != null) await notifier.setGoal(goal);
}

class _SettingsValueDialog extends StatefulWidget {
  const _SettingsValueDialog(this.title, this.value, this.number);
  final String title;
  final String value;
  final bool number;

  @override
  State<_SettingsValueDialog> createState() => _SettingsValueDialogState();
}

class _SettingsValueDialogState extends State<_SettingsValueDialog> {
  late final _controller = TextEditingController(text: widget.value);
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _controller,
        autofocus: true,
        keyboardType: widget.number ? TextInputType.number : TextInputType.name,
        validator: (value) {
          final text = value?.trim() ?? '';
          if (!widget.number) {
            return text.isEmpty ? 'Enter a display name.' : null;
          }
          final goal = int.tryParse(text);
          return goal == null || goal < 1 || goal > 10000
              ? 'Enter a goal from 1 to 10,000.'
              : null;
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState?.validate() == true) {
            Navigator.pop(context, _controller.text.trim());
          }
        },
        child: const Text('Save'),
      ),
    ],
  );
}
