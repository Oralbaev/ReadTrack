import 'dart:io';

void main() {
  final lib = Directory('lib').absolute;
  final imports = RegExp(
    r'''^\s*(?:import|export|part)\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );
  final violations = <String>[];

  for (final file in lib.listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.dart')) continue;
    final path = lib.uri.relativize(file.uri);
    final contents = file.readAsStringSync();
    final screen = path.contains('/screens/');
    final provider = path.contains('/providers/');
    final repository = path.contains('/repositories/');
    final model = path.contains('/models/');
    if ((screen || provider || path.endsWith('_app.dart')) &&
        RegExp(r'\bApiClient\b').hasMatch(contents)) {
      violations.add('$path references ApiClient from presentation or state');
    }
    if ((provider || repository) &&
        RegExp(r'\b(BuildContext|Navigator|SnackBar)\b').hasMatch(contents)) {
      violations.add('$path references Flutter presentation classes');
    }

    for (final match in imports.allMatches(contents)) {
      final imported = match.group(1) ?? '';
      final target = imported.startsWith('package:readtrack/')
          ? imported.substring('package:readtrack/'.length)
          : lib.uri.relativize(file.uri.resolve(imported));
      final forbiddenHttp =
          imported.startsWith('package:http/') &&
          !path.startsWith('core/api/') &&
          !path.endsWith('_repository.dart');
      final forbiddenLayer =
          (screen &&
              (target.contains('/repositories/') ||
                  target.startsWith('core/storage/'))) ||
          ((repository || provider || model) && target.contains('/screens/')) ||
          ((repository || model) && target.contains('/providers/')) ||
          (model && target.contains('/repositories/'));
      if (forbiddenHttp || forbiddenLayer) {
        violations.add('$path has a disallowed dependency on $imported');
      }
    }
  }

  if (violations.isNotEmpty) {
    stderr.writeln(violations.join('\n'));
    exitCode = 1;
  }
}

extension on Uri {
  String relativize(Uri other) => other.toString().replaceFirst(toString(), '');
}
