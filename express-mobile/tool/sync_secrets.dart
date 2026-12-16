// Génère la configuration native à partir de env/secrets.json (non versionné) :
//   - env/secrets.properties  (Gradle, Android)
//   - env/secrets.xcconfig    (Xcode, iOS)
// Usage : dart run tool/sync_secrets.dart
import 'dart:convert';
import 'dart:io';

void main() {
  final source = File('env/secrets.json');
  if (!source.existsSync()) {
    stderr.writeln(
      'env/secrets.json introuvable : copier env/secrets.example.json '
      'et y mettre les vraies valeurs.',
    );
    exit(1);
  }
  final secrets = (jsonDecode(source.readAsStringSync()) as Map)
      .map((k, v) => MapEntry('$k', '$v'));

  File('env/secrets.properties').writeAsStringSync(
    '${secrets.entries.map((e) => '${e.key}=${e.value}').join('\n')}\n',
  );
  File('env/secrets.xcconfig').writeAsStringSync(
    '${secrets.entries.map((e) => '${e.key} = ${e.value}').join('\n')}\n',
  );
  stdout.writeln('env/secrets.properties et env/secrets.xcconfig écrits.');
}
