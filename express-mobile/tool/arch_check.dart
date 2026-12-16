// Garde-fou d'architecture O'Chantier. Voir CLAUDE.md pour les règles.
// Usage : dart run tool/arch_check.dart apps packages [--summary]
import 'dart:io';

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

const _generated = [
  '.g.dart',
  '.freezed.dart',
  '.config.dart',
  '.module.dart',
  '.gr.dart',
  '.mocks.dart'
];
const _skipped = [
  '/.dart_tool/',
  '/ios/',
  '/android/',
  '/macos/',
  '/linux/',
  '/windows/',
  '/web/',
  '/build/',
  '/.symlinks/',
  '/l10n/generated/'
];

const _forbiddenImports = <String, List<String>>{
  '/lib/domain/': [
    '/data/',
    '/presentation/',
    'package:flutter/',
    'package:flutter_bloc',
    'package:dio',
    'package:http/'
  ],
  '/lib/data/': ['/presentation/', 'package:flutter_bloc'],
  '/lib/presentation/': ['/data/'],
};

// `fontSize: AppFontSizes.x` est un token du design system : autorisé.
final _rawDesignValue =
    RegExp(r'Color\(0x|\bColors\.|fontSize:(?!\s*AppFontSizes\.)');
final _hardText = RegExp(r"""\bText\(\s*(const\s+)?['"]""");

void main(List<String> args) {
  final summary = args.contains('--summary');
  final roots = args.where((a) => !a.startsWith('--')).toList();
  final errors = <String, List<String>>{};
  void fail(String rule, String path, String msg) =>
      (errors[rule] ??= []).add('$path : $msg');

  for (final root in roots.isEmpty ? ['.'] : roots) {
    final dir = Directory(root);
    if (!dir.existsSync()) continue;
    for (final file in dir.listSync(recursive: true).whereType<File>()) {
      final path = file.absolute.path.replaceAll(r'\', '/');
      if (!path.endsWith('.dart') || !path.contains('/lib/')) continue;
      if (_skipped.any(path.contains) || _generated.any(path.endsWith)) {
        continue;
      }

      final source = file.readAsStringSync();
      final unit = parseString(
        content: source,
        featureSet: FeatureSet.latestLanguageVersion(),
        throwIfDiagnostics: false,
      ).unit;
      final rel = path.substring(path.contains('/apps/')
          ? path.indexOf('/apps/') + 1
          : path.indexOf('/packages/') + 1);
      final inPresentation = path.contains('/lib/presentation/');
      final inApp = path.contains('/apps/');

      // R3 — une seule déclaration par fichier.
      if (unit.declarations.length > 1) {
        fail('1-declaration', rel,
            '${unit.declarations.length} déclarations (max 1)');
      }

      // R3 — `part of` interdit hors sous-classes d'une sealed class.
      for (final d in unit.directives.whereType<PartOfDirective>()) {
        final parentUri = d.uri?.stringValue;
        var ok = false;
        if (parentUri != null) {
          final parent = File('${file.parent.path}/$parentUri');
          ok = parent.existsSync() &&
              parent.readAsStringSync().contains('sealed class');
        }
        if (!ok) {
          fail('part-of', rel,
              '`part of` interdit (sauf sous-classe d\'une sealed class)');
        }
      }

      // R2 — pas de View.
      if (path.endsWith('_view.dart') || path.endsWith('_view_state.dart')) {
        fail('no-view', rel,
            'notion de View interdite : XPage compose directement des widgets');
      }

      for (final decl in unit.declarations) {
        if (decl is! ClassDeclaration) continue;
        final name = decl.namePart.typeName.lexeme;
        final ext = decl.extendsClause?.superclass.toSource() ?? '';

        // R3 — classes privées interdites (widgets _Xxx, State, etc.).
        if (name.startsWith('_')) {
          fail('private-class', rel,
              'classe privée $name interdite : extraire un fichier public');
        }
        // R1 — Bloc uniquement.
        if (ext.startsWith('Cubit') || ext.startsWith('ChangeNotifier')) {
          fail('bloc-only', rel, '$name étend $ext : Bloc uniquement');
        }
        // R5 — pas de StatefulWidget / State.
        if (ext.startsWith('StatefulWidget') || ext.startsWith('State<')) {
          fail('no-stateful', rel,
              '$name étend $ext : utiliser Bloc + HookWidget');
        }
        // R4 — pas de Widget _buildXxx().
        for (final m in (decl.body as BlockClassBody)
            .members
            .whereType<MethodDeclaration>()) {
          final mName = m.name.lexeme;
          if (mName.startsWith('_build') &&
              '${m.returnType}'.contains('Widget')) {
            fail('no-build-method', rel,
                'méthode $mName interdite : extraire un widget');
          }
        }
      }

      // R8 — dépendances entre couches.
      for (final entry in _forbiddenImports.entries) {
        if (!path.contains(entry.key)) continue;
        for (final d in unit.directives.whereType<ImportDirective>()) {
          final uri = d.uri.stringValue ?? '';
          if (entry.value.any(uri.contains)) {
            fail('layers', rel, 'import interdit "$uri" dans ${entry.key}');
          }
        }
      }

      // R8 — getIt hors composition root.
      if (inPresentation &&
          !path.contains('/lib/app/') &&
          source.contains('getIt<')) {
        fail('getit', rel, 'getIt interdit dans presentation');
      }

      // R9 — pas de catch générique.
      if (path.contains('/lib/data/repositories/') &&
          (source.contains('on Exception') ||
              source.contains('e.toString()'))) {
        fail('catch-all', rel,
            'catch générique / e.toString() interdit dans RepositoryImpl');
      }

      // R6 / R7 — valeurs brutes de design et textes en dur, apps uniquement.
      if (inApp && inPresentation) {
        final raw = _rawDesignValue.allMatches(source).length;
        if (raw > 0) {
          fail('raw-design', rel,
              '$raw valeur(s) brute(s) (Color/Colors/fontSize) : utiliser design_system');
        }
        final text = _hardText.allMatches(source).length;
        if (text > 0) {
          fail('hard-text', rel, '$text texte(s) en dur : utiliser l\'i18n');
        }
      }
    }
  }

  if (errors.isEmpty) {
    stdout.writeln('Architecture OK');
    return;
  }
  final total = errors.values.fold<int>(0, (a, b) => a + b.length);
  if (summary) {
    stdout.writeln('Violations par règle ($total) :');
    for (final e in errors.entries) {
      stdout.writeln('  ${e.key.padRight(18)} ${e.value.length}');
    }
  } else {
    for (final e in errors.entries) {
      stderr.writeln('## ${e.key} (${e.value.length})');
      e.value.forEach(stderr.writeln);
    }
  }
  exitCode = 1;
}
