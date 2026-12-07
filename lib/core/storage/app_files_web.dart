import 'dart:convert';
import 'dart:typed_data';

final _cache = <String, String>{};

Future<String?> readText(String name) async => _cache[name];
Future<void> writeText(String name, String data) async => _cache[name] = data;
Future<Uint8List?> readPhoto(String path) async => base64Decode(path);
Future<String> writePhoto(Uint8List data) async => base64Encode(data);
Future<void> deletePhoto(String path) async {}
