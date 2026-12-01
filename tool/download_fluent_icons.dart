// Baixa do commit fixo do Fluent Emoji os SVG Color dos ícones usados no catálogo para
// `catalog/fluent-svg/`, apaga os que ninguém usa e regrava `catalog/fluent-icons.txt`.
// Roda à mão, nunca no build: o build usa só o que está no git e funciona sem internet.
//
// Uso: dart tool/download_fluent_icons.dart
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'catalog/catalog_files.dart';
import 'catalog/csv.dart';
import 'catalog/fluent_icons.dart';
import 'catalog/validator.dart';

const _treeUrl =
    'https://api.github.com/repos/microsoft/fluentui-emoji/git/trees/$fluentCommit?recursive=1';
const _rawUrl =
    'https://raw.githubusercontent.com/microsoft/fluentui-emoji/$fluentCommit';

Future<void> main() async {
  final files = CatalogFiles(Directory.current.path);
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 30);
  try {
    final tree = jsonDecode(
      utf8.decode(await _get(client, Uri.parse(_treeUrl))),
    ) as Map<String, Object?>;
    if (tree['truncated'] == true) {
      throw StateError('Árvore do Fluent Emoji veio incompleta');
    }
    final paths = [
      for (final entry in tree['tree']! as List<Object?>)
        (entry! as Map<String, Object?>)['path']! as String,
    ];
    final available = selectColorSvgPaths(paths);
    File(
      files.fluentIcons,
    ).writeAsStringSync(fluentIconsFileContent(fluentCommit, available.keys));

    final used = _usedIcons(files);
    final missing = used.difference(available.keys.toSet());
    if (missing.isNotEmpty) {
      throw StateError(
        'Ícones Fluent sem SVG Color no commit $fluentCommit: ${missing.join(', ')}',
      );
    }

    final dir = Directory(files.fluentSvgDir)..createSync(recursive: true);
    for (final file in dir.listSync().whereType<File>()) {
      if (p.extension(file.path) == '.svg' &&
          !used.contains(p.basenameWithoutExtension(file.path))) {
        file.deleteSync();
        stdout.writeln('Apagado (sem uso): ${p.basename(file.path)}');
      }
    }
    for (final icon in used) {
      final target = File(p.join(dir.path, '$icon.svg'));
      if (target.existsSync()) continue;
      target.writeAsBytesSync(
        await _get(
          client,
          Uri.parse('$_rawUrl/${encodePath(available[icon]!)}'),
        ),
      );
      stdout.writeln('Baixado: $icon');
    }
    stdout.writeln('${used.length} ícones Fluent em catalog/fluent-svg/');
  } finally {
    client.close();
  }
}

/// Os ícones Fluent das seções e dos produtos ativos, lidos direto dos CSV.
Set<String> _usedIcons(CatalogFiles files) {
  final sections = parseCsv(
    'sections.csv',
    File(files.sections).readAsStringSync(),
    sectionColumns,
  ).rows;
  final products = parseCsv(
    'products.csv',
    File(files.products).readAsStringSync(),
    productColumns,
  ).rows;
  return {
    for (final row in sections)
      if (row['fluent_icon'].isNotEmpty) row['fluent_icon'],
    for (final row in products)
      if (row['status'] == 'active' && row['icon'].startsWith(fluentPrefix))
        row['icon'].substring(fluentPrefix.length),
  };
}

Future<List<int>> _get(HttpClient client, Uri uri) async {
  final request = await client.getUrl(uri);
  request.headers.add('User-Agent', 'lista-de-compras-icones');
  final response = await request.close();
  if (response.statusCode != 200) {
    throw StateError('HTTP ${response.statusCode} em $uri');
  }
  return response.fold<List<int>>([], (bytes, chunk) => bytes..addAll(chunk));
}
