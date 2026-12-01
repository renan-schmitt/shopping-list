import 'dart:io';

import 'package:path/path.dart' as p;

import 'validator.dart';

/// Pasta `catalog/` do repositório, a partir da raiz [root].
class CatalogFiles {
  CatalogFiles(this.root);

  final String root;

  String get catalogDir => p.join(root, 'catalog');
  String get sections => p.join(catalogDir, 'sections.csv');
  String get products => p.join(catalogDir, 'products.csv');
  String get terms => p.join(catalogDir, 'terms.csv');
  String get fluentIcons => p.join(catalogDir, 'fluent-icons.txt');
  String get fluentSvgDir => p.join(catalogDir, 'fluent-svg');
  String get ownIconsDir => p.join(catalogDir, 'own-icons');
  String get ownIconsQueue => p.join(catalogDir, 'own-icons-queue.csv');
  String get embeddedCatalog =>
      p.join(root, 'lib', 'src', 'catalog', 'embedded_catalog.g.dart');
  String get iconsPage => p.join(root, 'docs', 'prototipos', 'icones.html');

  /// Lê a planilha mestre e o que existe de ícones.
  CatalogSource readSource() => CatalogSource(
    sectionsCsv: File(sections).readAsStringSync(),
    productsCsv: File(products).readAsStringSync(),
    termsCsv: File(terms).readAsStringSync(),
    fluentIcons: parseFluentIconsFile(File(fluentIcons).readAsLinesSync()),
    ownIcons: svgNames(ownIconsDir),
    fluentSvgs: svgNames(fluentSvgDir),
  );
}

/// Nome (sem extensão) dos arquivos `.svg` da pasta [dir].
Set<String> svgNames(String dir) {
  final directory = Directory(dir);
  if (!directory.existsSync()) return {};
  return {
    for (final file in directory.listSync().whereType<File>())
      if (p.extension(file.path) == '.svg')
        p.basenameWithoutExtension(file.path),
  };
}

/// Lê `catalog/fluent-icons.txt`, sem comentários e linhas vazias.
Set<String> parseFluentIconsFile(List<String> lines) => {
  for (final line in lines.map((line) => line.trim()))
    if (line.isNotEmpty && !line.startsWith('#')) line,
};
