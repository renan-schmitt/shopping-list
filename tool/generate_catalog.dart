// Valida a planilha mestre (os CSV de `catalog/`) e gera `lib/src/catalog/embedded_catalog.g.dart`.
//
// Uso: dart run tool/generate_catalog.dart [--check]
// Com --check, só confere se o arquivo gerado está em dia (usado pela CI e pelo teste).
import 'dart:io';

import 'catalog/catalog_files.dart';
import 'catalog/code_generator.dart';
import 'catalog/validator.dart';

void main(List<String> args) {
  final files = CatalogFiles(Directory.current.path);
  final result = validateCatalog(files.readSource());
  switch (result) {
    case Invalid(:final errors):
      stderr.writeln('Planilha do catálogo com ${errors.length} erro(s):');
      for (final error in errors) {
        stderr.writeln('  - catalog/$error');
      }
      exit(1);
    case Valid(:final catalog):
      final code = generateCatalogCode(catalog);
      final file = File(files.embeddedCatalog);
      if (args.contains('--check')) {
        if (!file.existsSync() || file.readAsStringSync() != code) {
          stderr.writeln(
            'O catálogo embarcado está desatualizado: rode dart run tool/generate_catalog.dart',
          );
          exit(1);
        }
        stdout.writeln('Catálogo embarcado em dia.');
        return;
      }
      file.createSync(recursive: true);
      file.writeAsStringSync(code);
      stdout.writeln(
        'Catálogo gerado: ${catalog.products.length} produtos, ${catalog.terms.length} termos.',
      );
  }
}
