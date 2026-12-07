import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

final _preferences = SharedPreferencesAsync();

Future<String?> readText(String name) =>
    _preferences.getString('readtrack.file.$name');
Future<void> writeText(String name, String data) =>
    _preferences.setString('readtrack.file.$name', data);
Future<Uint8List?> readPhoto(String path) async => base64Decode(path);
Future<String> writePhoto(Uint8List data) async => base64Encode(data);
Future<void> deletePhoto(String path) async {}
