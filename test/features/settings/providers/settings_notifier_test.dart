import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readtrack/features/library/models/library_entry.dart';
import 'package:readtrack/features/settings/models/app_settings.dart';
import 'package:readtrack/features/settings/providers/settings_notifier.dart';

void main() {
  test('persists changes and restores settings from JSON', () async {
    var saved = const AppSettings();
    final notifier = SettingsNotifier(saved, (value) async => saved = value);
    addTearDown(notifier.dispose);
    await notifier.setTheme(ThemeMode.dark);
    await notifier.setName('Ada');
    await notifier.setFilter(ReadingStatus.reading);
    await notifier.setGoal(20);
    final restored = AppSettings.fromJson(saved.toJson());
    expect(restored.theme, ThemeMode.dark);
    expect(restored.displayName, 'Ada');
    expect(restored.defaultFilter, ReadingStatus.reading);
    expect(restored.annualGoal, 20);
  });

  test('does not report a saved preference after a storage failure', () async {
    final notifier = SettingsNotifier(
      const AppSettings(),
      (_) async => throw Exception('disk'),
    );
    addTearDown(notifier.dispose);
    await notifier.setTheme(ThemeMode.dark);
    expect(notifier.settings.theme, ThemeMode.system);
    expect(notifier.error, isNotNull);
  });
}
