import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../catalogue/models/book.dart';
import '../models/library_entry.dart';
import '../providers/library_notifier.dart';

class LibraryEntryForm extends StatefulWidget {
  const LibraryEntryForm({super.key, this.book, this.entry});
  final Book? book;
  final LibraryEntry? entry;

  @override
  State<LibraryEntryForm> createState() => _LibraryEntryFormState();
}

class _LibraryEntryFormState extends State<LibraryEntryForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(
    text: widget.entry?.title ?? widget.book?.title ?? '',
  );
  late final _total = TextEditingController(
    text: (widget.entry?.totalPages ?? widget.book?.totalPages)?.toString(),
  );
  late final _read = TextEditingController(
    text: (widget.entry?.pagesRead ?? 0).toString(),
  );
  late final _review = TextEditingController(text: widget.entry?.review);
  final _dateText = TextEditingController();
  late ReadingStatus _status = widget.entry?.status ?? ReadingStatus.wantToRead;
  late int? _rating = widget.entry?.rating;
  late DateTime _date = widget.entry?.createdAt ?? DateTime.now();
  bool _dirty = false;
  bool _saving = false;
  bool _allowPop = false;
  bool _confirming = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateDate();
  }

  void _updateDate() =>
      _dateText.text = MaterialLocalizations.of(context).formatShortDate(_date);

  @override
  void dispose() {
    for (final controller in [_title, _total, _read, _review, _dateText]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final minimum = DateTime(1900);
    final initial = _date.isBefore(minimum)
        ? minimum
        : (_date.isAfter(now) ? now : _date);
    final date = await showDatePicker(
      context: context,
      useRootNavigator: false,
      initialDate: initial,
      firstDate: minimum,
      lastDate: now,
    );
    if (!mounted || date == null || DateUtils.isSameDay(date, _date)) return;
    _date = date;
    _updateDate();
    _markDirty();
  }

  Future<void> _discard() async {
    if (_saving || _confirming) return;
    _confirming = true;
    final discard = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your unsaved changes will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    _confirming = false;
    if (mounted && discard == true) _finish();
  }

  void _finish([LibraryEntry? entry]) {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, entry);
    });
  }

  Future<void> _save() async {
    if (_saving || _form.currentState?.validate() != true) return;
    final library = context.read<LibraryNotifier>();
    final read = int.tryParse(_read.text.trim());
    if (read == null) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    final existing = widget.entry;
    final review = _review.text.trim();
    final saved = await library.save(
      LibraryEntry(
        id: existing?.id ?? '',
        bookId: existing?.bookId ?? widget.book?.id ?? '',
        title: _title.text.trim(),
        coverUrl: existing?.coverUrl ?? widget.book?.coverUrl,
        status: _status,
        totalPages: int.tryParse(_total.text.trim()),
        pagesRead: read,
        rating: _rating,
        review: review.isEmpty ? null : review,
        createdAt: _date,
        userId: library.userId,
        finishedAt: _status == ReadingStatus.finished
            ? existing?.finishedAt ?? DateTime.now()
            : null,
      ),
    );
    if (!mounted) return;
    if (saved != null) {
      _finish(saved);
    } else {
      setState(() {
        _saving = false;
        _error = library.error?.message ?? 'Please wait and try again.';
      });
    }
  }

  String? _validateTotal(String? value) {
    final text = value?.trim() ?? '';
    final count = int.tryParse(text);
    return text.isEmpty || (count != null && count > 0)
        ? null
        : 'Enter a positive page count.';
  }

  String? _validateRead(String? value) {
    final count = int.tryParse(value?.trim() ?? '');
    final total = int.tryParse(_total.text.trim());
    if (count == null || count < 0) return 'Enter zero or more pages.';
    if (total != null && total > 0 && count > total) {
      return 'Pages read cannot exceed total pages.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => PopScope<LibraryEntry>(
    canPop: _allowPop || (!_dirty && !_saving),
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_discard());
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? 'Add book' : 'Edit book'),
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          onChanged: _markDirty,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ..._fields(),
              if (_error case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save book'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  List<Widget> _fields() => [
    _field(
      _title,
      'Book title',
      validator: (value) =>
          value == null || value.trim().isEmpty ? 'Enter a title.' : null,
    ),
    DropdownButtonFormField<ReadingStatus>(
      initialValue: _status,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Reading status'),
      items: [
        for (final status in ReadingStatus.values)
          DropdownMenuItem(value: status, child: Text(status.label)),
      ],
      onChanged: _saving
          ? null
          : (value) {
              if (value != null) _status = value;
            },
    ),
    const SizedBox(height: 12),
    _field(
      _total,
      'Total pages (optional)',
      validator: _validateTotal,
      numeric: true,
    ),
    _field(_read, 'Pages read', validator: _validateRead, numeric: true),
    DropdownButtonFormField<int>(
      initialValue: _rating ?? 0,
      decoration: const InputDecoration(labelText: 'Rating'),
      items: [
        for (var i = 0; i <= 5; i++)
          DropdownMenuItem(
            value: i,
            child: Text(i == 0 ? 'Unrated' : '$i / 5'),
          ),
      ],
      onChanged: _saving
          ? null
          : (value) => _rating = value == 0 ? null : value,
    ),
    const SizedBox(height: 12),
    _field(_review, 'Personal review (optional)', multiline: true),
    TextFormField(
      controller: _dateText,
      readOnly: true,
      enabled: !_saving,
      onTap: _pickDate,
      decoration: const InputDecoration(
        labelText: 'Date added',
        suffixIcon: Icon(Icons.calendar_today_outlined),
      ),
    ),
  ];

  Widget _field(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    bool numeric = false,
    bool multiline = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      enabled: !_saving,
      validator: validator,
      keyboardType: numeric
          ? TextInputType.number
          : (multiline ? TextInputType.multiline : TextInputType.text),
      minLines: multiline ? 2 : 1,
      maxLines: multiline ? 4 : 1,
      textInputAction: multiline ? TextInputAction.done : TextInputAction.next,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      decoration: InputDecoration(labelText: label),
    ),
  );
}
