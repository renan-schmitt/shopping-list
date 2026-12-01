// Confere a fila do complemento próprio (`catalog/own-icons-queue.csv`) e regrava
// `docs/prototipos/icones.html` com a cobertura de ícones do catálogo. Roda à mão, nunca no build.
//
// Uso: dart tool/generate_icons_page.dart
import 'dart:io';

import 'catalog/catalog_files.dart';
import 'catalog/icon_queue.dart';
import 'catalog/icons_page.dart';
import 'catalog/validator.dart';

void main() {
  final files = CatalogFiles(Directory.current.path);
  final source = files.readSource();
  final result = validateCatalog(source);
  if (result is! Valid) {
    stderr.writeln(
      'Planilha do catálogo com erro; rode dart tool/generate_catalog.dart para ver a lista',
    );
    exit(1);
  }
  final queue = parseIconQueue(
    File(files.ownIconsQueue).readAsStringSync(),
    result.catalog,
    source.ownIcons,
  );
  if (queue.errors.isNotEmpty) {
    stderr.writeln(
      'Fila do complemento próprio com ${queue.errors.length} erro(s):',
    );
    for (final error in queue.errors) {
      stderr.writeln('  - catalog/$error');
    }
    exit(1);
  }
  File(files.iconsPage)
      .writeAsStringSync(generateIconsPage(result.catalog, queue.icons));
  stdout.writeln(
    'Página de ícones gerada: ${queue.icons.length} desenhos na fila.',
  );
}
