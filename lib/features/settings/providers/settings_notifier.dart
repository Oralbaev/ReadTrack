import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/storage/app_files.dart' as files;
import '../../library/models/library_entry.dart';
import '../models/app_settings.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this.settings, this._save, {this.photo});

  final Future<void> Function(AppSettings) _save;
  AppSettings settings;
  Uint8List? photo;
  bool busy = false;
  String? error;
  bool _disposed = false;

  Future<void> setTheme(ThemeMode value) =>
      _update(() async => settings.copyWith(theme: value));
  Future<void> setName(String value) =>
      _update(() async => settings.copyWith(displayName: value.trim()));
  Future<void> setFilter(ReadingStatus? value) => _update(
    () async =>
        settings.copyWith(defaultFilter: value, clearFilter: value == null),
  );
  Future<void> setGoal(int value) =>
      _update(() async => settings.copyWith(annualGoal: value));

  Future<void> setPhoto(Uint8List? bytes) async {
    final previous = settings.photoPath;
    String? newPath;
    final saved = await _update(() async {
      if (bytes != null) newPath = await files.writePhoto(bytes);
      return settings.copyWith(photoPath: newPath, clearPhoto: bytes == null);
    }, afterSave: () => photo = bytes);
    final unused = saved ? previous : newPath;
    if (unused != null && unused != settings.photoPath) {
      try {
        await files.deletePhoto(unused);
      } on Exception catch (error) {
        log(
          'Could not remove old profile photo',
          name: 'storage',
          error: error,
        );
      }
    }
  }

  Future<bool> _update(
    Future<AppSettings> Function() change, {
    VoidCallback? afterSave,
  }) async {
    if (busy) return false;
    busy = true;
    error = null;
    _notify();
    try {
      final next = await change();
      await _save(next);
      settings = next;
      afterSave?.call();
      return true;
    } on Exception catch (exception) {
      log('Could not save preferences', name: 'storage', error: exception);
      error = 'Could not save your settings.';
      return false;
    } finally {
      busy = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
