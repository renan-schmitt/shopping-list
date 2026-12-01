import 'validator.dart';

/// Itens por função gerada, para o arquivo gerado continuar legível e rápido de compilar.
const _chunkSize = 100;

/// Gera o código Dart do catálogo embarcado (`embeddedCatalog`), usando os modelos de
/// `lib/src/catalog/catalog_model.dart`. A saída depende só do [catalog]: mesma planilha, mesmo arquivo.
String generateCatalogCode(Catalog catalog) {
  final out = StringBuffer()
    ..writeln(
      '// Gerado por tool/generate_catalog.dart a partir dos CSV de catalog/. Não editar à mão.',
    )
    ..writeln('// dart format off')
    ..writeln('// ignore_for_file: type=lint')
    ..writeln()
    ..writeln(
      "import 'package:lista_de_compras/src/catalog/catalog_model.dart';",
    )
    ..writeln()
    ..writeln(
      '/// Catálogo embarcado, gerado da planilha mestre em `catalog/`.',
    )
    ..writeln('final Catalog embeddedCatalog = Catalog(')
    ..writeln('  sections: _sections(),')
    ..writeln(
      '  products: ${_chunkCalls('products', catalog.products.length)},',
    )
    ..writeln('  terms: ${_chunkCalls('terms', catalog.terms.length)},')
    ..writeln('  replacements: ${_map(catalog.replacements)},')
    ..writeln(
      '  retiredProductIds: ${_set(catalog.retiredProductIds.toList()..sort())},',
    )
    ..writeln(');');
  _function(
    out,
    'sections',
    'CatalogSection',
    catalog.sections.map(_section).toList(),
  );
  _chunks(catalog.products).indexed.forEach((entry) {
    _function(
      out,
      'products${entry.$1}',
      'CatalogProduct',
      entry.$2.map(_product).toList(),
    );
  });
  _chunks(catalog.terms).indexed.forEach((entry) {
    _function(
      out,
      'terms${entry.$1}',
      'CatalogTerm',
      entry.$2.map(_term).toList(),
    );
  });
  return out.toString();
}

List<List<T>> _chunks<T>(List<T> items) => [
  for (var i = 0; i < items.length; i += _chunkSize)
    items.sublist(
      i,
      i + _chunkSize > items.length ? items.length : i + _chunkSize,
    ),
];

String _chunkCalls(String name, int size) {
  final chunks = (size + _chunkSize - 1) ~/ _chunkSize;
  if (chunks == 0) return 'const []';
  return List.generate(chunks, (i) => '_$name$i()').join(' + ');
}

void _function(StringBuffer out, String name, String type, List<String> items) {
  out
    ..writeln()
    ..writeln('List<$type> _$name() => const [');
  for (final item in items) {
    out.writeln('  $item,');
  }
  out.writeln('];');
}

String _section(Section s) =>
    'CatalogSection(${_str(s.id)}, ${_str(s.name)}, ${s.order}, FluentIcon(${_str(s.fluentIcon)}))';

String _product(Product p) =>
    'CatalogProduct(${_str(p.id)}, ${_str(p.name)}, ${_str(p.sectionId)}, ${p.order}, ${_icon(p.icon)}, ${_iconFit(p.iconFit)})';

String _term(Term t) {
  final regions = t.regions.map(_region).join(', ');
  return 'CatalogTerm(${_str(t.term)}, ${_str(t.productId)}, {$regions})';
}

String _region(String region) =>
    'Region.${switch (region) {
      'north' => 'north',
      'northeast' => 'northeast',
      'central_southeast' => 'centralSoutheast',
      'south' => 'south',
      _ => throw ArgumentError('Região desconhecida: $region'),
    }}';

String _icon(String? icon) {
  if (icon == null) return 'null';
  if (icon.startsWith(fluentPrefix)) {
    return 'FluentIcon(${_str(icon.substring(fluentPrefix.length))})';
  }
  return 'OwnIcon(${_str(icon.substring(ownPrefix.length))})';
}

String _iconFit(String? fit) => fit == null ? 'null' : 'IconFit.$fit';

String _map(Map<String, String> map) {
  if (map.isEmpty) return 'const {}';
  return 'const {${map.entries.map((e) => '${_str(e.key)}: ${_str(e.value)}').join(', ')}}';
}

String _set(List<String> items) =>
    items.isEmpty ? 'const {}' : 'const {${items.map(_str).join(', ')}}';

/// Literal de string Dart, com escape.
String _str(String value) {
  final out = StringBuffer("'");
  for (final unit in value.runes) {
    final c = String.fromCharCode(unit);
    switch (c) {
      case r'\':
        out.write(r'\\');
      case "'":
        out.write(r"\'");
      case r'$':
        out.write(r'\$');
      case '\n':
        out.write(r'\n');
      case '\r':
        out.write(r'\r');
      case '\t':
        out.write(r'\t');
      default:
        out.write(c);
    }
  }
  out.write("'");
  return out.toString();
}
