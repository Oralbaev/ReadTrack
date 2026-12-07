import 'dart:convert';
import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/json_fields.dart';
import '../models/app_settings.dart';

class SettingsRepository {
  const SettingsRepository(this._preferences);
  final SharedPreferencesAsync _preferences;
  static const _key = 'readtrack.settings';

  Future<AppSettings> load() async {
    try {
      final raw = await _preferences.getString(_key);
      return raw == null
          ? const AppSettings()
          : AppSettings.fromJson(
              requiredField<Json>({'settings': jsonDecode(raw)}, 'settings'),
            );
    } on Exception catch (error) {
      log('Could not read settings', name: 'storage', error: error);
      return const AppSettings();
    }
  }

  Future<void> save(AppSettings settings) =>
      _preferences.setString(_key, jsonEncode(settings.toJson()));
}
