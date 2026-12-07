import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

Future<File> _file(String name) async {
  final directory = await getApplicationDocumentsDirectory();
  return File('${directory.path}/readtrack-$name');
}

Future<String?> readText(String name) async {
  final file = await _file(name);
  return await file.exists() ? file.readAsString() : null;
}

Future<void> writeText(String name, String data) async {
  final file = await _file(name);
  final temporary = await File('${file.path}.tmp')
      .writeAsString(data, flush: true);
  await temporary.rename(file.path);
}

Future<Uint8List?> readPhoto(String path) async {
  final file = File(path);
  return await file.exists() ? file.readAsBytes() : null;
}

Future<String> writePhoto(Uint8List data) async {
  final file = await _file(
    'profile-${DateTime.now().microsecondsSinceEpoch}.jpg',
  );
  await file.writeAsBytes(data, flush: true);
  return file.path;
}

Future<void> deletePhoto(String path) async {
  final file = File(path);
  if (await file.exists()) await file.delete();
}
