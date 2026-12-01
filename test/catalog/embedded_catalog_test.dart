import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/catalog/embedded_catalog.g.dart';

import '../../tool/catalog/catalog_files.dart';
import '../../tool/catalog/code_generator.dart';
import '../../tool/catalog/validator.dart';

/// O catálogo embarcado é o das planilhas de `catalog/`: validadas e com o código gerado em dia.
void main() {
  final files = CatalogFiles(Directory.current.path);

  test('a planilha mestre passa nas regras', () {
    final result = validateCatalog(files.readSource());
    expect(
      result,
      isA<Valid>(),
      reason: result is Invalid ? result.errors.join('\n') : null,
    );
  });

  test('o código gerado está em dia com a planilha (dart tool/generate_catalog.dart)', () {
    final result = validateCatalog(files.readSource()) as Valid;
    expect(
      File(files.embeddedCatalog).readAsStringSync(),
      generateCatalogCode(result.catalog),
    );
  });

  test(
    'o catálogo embarcado tem "Outros" por último e todo produto numa seção',
    () {
      final ids = embeddedCatalog.sections
          .map((section) => section.id)
          .toList();
      expect(ids.last, CatalogSection.otherId);
      expect(
        embeddedCatalog.products.every(
          (product) => ids.contains(product.sectionId),
        ),
        isTrue,
      );
      expect(
        embeddedCatalog.products.map((product) => product.id).toSet(),
        hasLength(embeddedCatalog.products.length),
      );
    },
  );

  test('todo ícone do catálogo tem o SVG no repositório', () {
    final fluent = svgNames(files.fluentSvgDir);
    final own = svgNames(files.ownIconsDir);
    final icons = [
      ...embeddedCatalog.sections.map((section) => section.icon),
      ...embeddedCatalog.products.map((product) => product.icon).nonNulls,
    ];
    for (final icon in icons) {
      switch (icon) {
        case FluentIcon(:final name):
          expect(fluent, contains(name));
        case OwnIcon(:final id):
          expect(own, contains(id));
      }
    }
  });
}
