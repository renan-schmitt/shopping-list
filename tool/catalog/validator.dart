import 'csv.dart';

const fluentPrefix = 'fluent:';
const ownPrefix = 'own:';

/// Conteúdo dos arquivos da planilha mestre (`catalog/`) e o que existe de ícones.
class CatalogSource {
  const CatalogSource({
    required this.sectionsCsv,
    required this.productsCsv,
    required this.termsCsv,
    required this.fluentIcons,
    required this.ownIcons,
    required this.fluentSvgs,
  });

  final String sectionsCsv;
  final String productsCsv;
  final String termsCsv;

  /// Pastas do Fluent Emoji que têm SVG da variação Color.
  final Set<String> fluentIcons;

  /// `id` dos ícones do complemento próprio.
  final Set<String> ownIcons;

  /// Pastas do Fluent Emoji com o SVG já baixado em `catalog/fluent-svg/`.
  final Set<String> fluentSvgs;
}

class Section {
  const Section(this.id, this.name, this.order, this.fluentIcon);

  final String id;
  final String name;
  final int order;
  final String fluentIcon;
}

class Product {
  const Product(
    this.id,
    this.name,
    this.sectionId,
    this.order,
    this.icon,
    this.iconFit,
  );

  final String id;
  final String name;
  final String sectionId;
  final int order;

  /// `fluent:<pasta>` ou `own:<id>`; `null` usa o ícone da seção.
  final String? icon;

  /// `exact` ou `approx`; `null` quando não há ícone.
  final String? iconFit;
}

class Term {
  const Term(this.term, this.productId, this.regions);

  final String term;
  final String productId;
  final List<String> regions;
}

/// Catálogo já validado, só com o que vai para o app.
class Catalog {
  const Catalog({
    required this.sections,
    required this.products,
    required this.terms,
    required this.replacements,
    required this.retiredProductIds,
  });

  /// Na ordem do mercado.
  final List<Section> sections;

  /// Só os ativos, na ordem da seção e depois na ordem dentro da seção.
  final List<Product> products;

  /// Só os termos que entram no app (ver `catalog/README.md`), na ordem do arquivo.
  final List<Term> terms;

  /// Produto antigo → produto que o absorveu.
  final Map<String, String> replacements;

  /// Todos os produtos antigos, com ou sem substituto.
  final Set<String> retiredProductIds;
}

sealed class ValidationResult {
  const ValidationResult();
}

class Valid extends ValidationResult {
  const Valid(this.catalog);

  final Catalog catalog;
}

class Invalid extends ValidationResult {
  const Invalid(this.errors);

  final List<String> errors;
}

const _sections = 'sections.csv';
const _products = 'products.csv';
const _terms = 'terms.csv';
const _otherSection = 'other';
const _downloadHint = 'rode dart run tool/download_fluent_icons.dart';

const sectionColumns = ['id', 'name', 'order', 'fluent_icon'];
const productColumns = [
  'id',
  'name',
  'section',
  'order',
  'icon',
  'icon_fit',
  'status',
  'replaced_by',
  'notes',
];
const _termColumns = [
  'product_id',
  'term',
  'regions',
  'status',
  'ambiguous',
  'evidence',
  'notes',
];

final _idPattern = RegExp(r'^[a-z][a-z0-9_]*$');
const _iconFits = {'exact', 'approx'};
const _productStatuses = {'active', 'retired'};
const _termStatuses = {'to_confirm', 'confirmed', 'rejected'};
const _ambiguousValues = {'yes', 'no'};
const _regions = {'north', 'northeast', 'central_southeast', 'south'};

/// Valida a planilha mestre com as regras de `catalog/README.md` e devolve o catálogo que vai
/// para o app. Junta todos os erros em vez de parar no primeiro.
ValidationResult validateCatalog(CatalogSource source) {
  final errors = <String>[];
  final sectionTable = parseCsv(_sections, source.sectionsCsv, sectionColumns);
  final productTable = parseCsv(_products, source.productsCsv, productColumns);
  final termTable = parseCsv(_terms, source.termsCsv, _termColumns);
  errors
    ..addAll(sectionTable.errors)
    ..addAll(productTable.errors)
    ..addAll(termTable.errors);

  final sections = _validateSections(sectionTable.rows, source, errors);
  final products = _validateProducts(
    productTable.rows,
    sections,
    source,
    errors,
  );
  final terms = _validateTerms(termTable.rows, products, errors);

  if (errors.isNotEmpty) return Invalid(errors);

  final sectionOrder = {
    for (final section in sections) section.id: section.order,
  };
  final active = products.where((row) => row.status == 'active').toList()
    ..sort((a, b) {
      final bySection = sectionOrder[a.product.sectionId]!.compareTo(
        sectionOrder[b.product.sectionId]!,
      );
      return bySection != 0
          ? bySection
          : a.product.order.compareTo(b.product.order);
    });
  final retired = products.where((row) => row.status == 'retired').toList();
  return Valid(
    Catalog(
      sections: [...sections]..sort((a, b) => a.order.compareTo(b.order)),
      products: active.map((row) => row.product).toList(),
      terms: terms,
      replacements: {
        for (final row in retired)
          if (row.replacedBy != null) row.product.id: row.replacedBy!,
      },
      retiredProductIds: retired.map((row) => row.product.id).toSet(),
    ),
  );
}

List<Section> _validateSections(
  List<CsvRow> rows,
  CatalogSource source,
  List<String> errors,
) {
  final seenIds = <String>{};
  final seenOrders = <int>{};
  final sections = <Section>[];
  for (final row in rows) {
    final where = '$_sections:${row.line}';
    final id = row['id'];
    final order = int.tryParse(row['order']);
    final icon = row['fluent_icon'];
    _checkId(id, where, errors);
    if (!seenIds.add(id)) errors.add('$where: seção "$id" repetida');
    if (row['name'].isEmpty) errors.add('$where: seção "$id" sem nome');
    if (order == null) {
      errors.add('$where: order "${row['order']}" não é um número');
    } else if (!seenOrders.add(order)) {
      errors.add('$where: order $order repetida em outra seção');
    }
    _checkFluentIcon(icon, where, source, errors);
    if (order != null) sections.add(Section(id, row['name'], order, icon));
  }
  final other = sections
      .where((section) => section.id == _otherSection)
      .firstOrNull;
  if (other == null) {
    errors.add('$_sections: falta a seção "$_otherSection" (Outros)');
  } else if (sections.any((section) => section.order > other.order)) {
    errors.add(
      '$_sections: a seção "$_otherSection" (Outros) precisa ser a última',
    );
  }
  return sections;
}

class _ProductRow {
  const _ProductRow(this.line, this.product, this.status, this.replacedBy);

  final int line;
  final Product product;
  final String status;
  final String? replacedBy;
}

List<_ProductRow> _validateProducts(
  List<CsvRow> rows,
  List<Section> sections,
  CatalogSource source,
  List<String> errors,
) {
  final sectionIds = sections.map((section) => section.id).toSet();
  final seenIds = <String>{};
  final seenOrders = <(String, int), String>{};
  final products = <_ProductRow>[];
  for (final row in rows) {
    final where = '$_products:${row.line}';
    final id = row['id'];
    final section = row['section'];
    final status = row['status'];
    _checkId(id, where, errors);
    if (!seenIds.add(id)) errors.add('$where: produto "$id" repetido');
    if (row['name'].isEmpty) errors.add('$where: produto "$id" sem nome');
    if (!sectionIds.contains(section)) {
      errors.add('$where: seção "$section" não existe em $_sections');
    }
    final order = int.tryParse(row['order']);
    if (order == null) {
      errors.add('$where: order "${row['order']}" não é um número');
    } else if (status == 'active') {
      final previous = seenOrders[(section, order)];
      seenOrders[(section, order)] = id;
      if (previous != null) {
        errors.add(
          '$where: order $order já usada por "$previous" na seção "$section"',
        );
      }
    }
    final icon = row['icon'].isEmpty ? null : row['icon'];
    final iconFit = row['icon_fit'].isEmpty ? null : row['icon_fit'];
    _checkProductIcon(icon, iconFit, where, source, errors);
    if (status == 'active' && icon != null && icon.startsWith(fluentPrefix)) {
      _checkFluentSvg(
        icon.substring(fluentPrefix.length),
        where,
        source,
        errors,
      );
    }
    if (!_productStatuses.contains(status)) {
      errors.add('$where: status "$status" deve ser active ou retired');
    }
    if (order != null) {
      products.add(
        _ProductRow(
          row.line,
          Product(id, row['name'], section, order, icon, iconFit),
          status,
          row['replaced_by'].isEmpty ? null : row['replaced_by'],
        ),
      );
    }
  }
  _checkReplacements(products, errors);
  _checkDuplicateNames(products, errors);
  return products;
}

void _checkProductIcon(
  String? icon,
  String? iconFit,
  String where,
  CatalogSource source,
  List<String> errors,
) {
  if (icon != null) _checkIcon(icon, where, source, errors);
  if (icon == null && iconFit != null) {
    errors.add('$where: icon_fit preenchido sem ícone');
  } else if (icon != null && !_iconFits.contains(iconFit)) {
    errors.add('$where: icon_fit deve ser exact ou approx');
  }
}

void _checkReplacements(List<_ProductRow> products, List<String> errors) {
  final byId = {for (final row in products) row.product.id: row};
  for (final row in products) {
    final where = '$_products:${row.line}';
    final replacedBy = row.replacedBy;
    if (replacedBy == null) continue;
    if (row.status != 'retired') {
      errors.add('$where: replaced_by só vale para produto retired');
    } else if (byId[replacedBy]?.status != 'active') {
      errors.add('$where: replaced_by "$replacedBy" não é um produto active');
    }
  }
}

void _checkDuplicateNames(List<_ProductRow> products, List<String> errors) {
  final seenNames = <String, String>{};
  for (final row in products.where((row) => row.status == 'active')) {
    final key = row.product.name.toLowerCase();
    final previous = seenNames[key];
    seenNames[key] = row.product.id;
    if (previous != null) {
      errors.add(
        '$_products:${row.line}: nome "${row.product.name}" já usado por "$previous"',
      );
    }
  }
}

void _checkIcon(
  String icon,
  String where,
  CatalogSource source,
  List<String> errors,
) {
  if (icon.startsWith(fluentPrefix)) {
    final name = icon.substring(fluentPrefix.length);
    if (!source.fluentIcons.contains(name)) {
      errors.add('$where: ícone Fluent "$name" não existe na variação Color');
    }
  } else if (icon.startsWith(ownPrefix)) {
    final name = icon.substring(ownPrefix.length);
    if (!source.ownIcons.contains(name)) {
      errors.add('$where: ícone próprio "$name" não existe');
    }
  } else {
    errors.add('$where: ícone "$icon" deve começar com fluent: ou own:');
  }
}

/// Ícone de seção: precisa existir no Fluent e estar baixado.
void _checkFluentIcon(
  String icon,
  String where,
  CatalogSource source,
  List<String> errors,
) {
  if (!source.fluentIcons.contains(icon)) {
    errors.add('$where: ícone Fluent "$icon" não existe na variação Color');
  } else {
    _checkFluentSvg(icon, where, source, errors);
  }
}

/// Ícone Fluent que vai para o app precisa do SVG em `catalog/fluent-svg/`.
void _checkFluentSvg(
  String icon,
  String where,
  CatalogSource source,
  List<String> errors,
) {
  if (source.fluentIcons.contains(icon) && !source.fluentSvgs.contains(icon)) {
    errors.add(
      '$where: falta o SVG do ícone Fluent "$icon" em fluent-svg/ ($_downloadHint)',
    );
  }
}

class _TermRow {
  const _TermRow(this.line, this.term, this.entersApp);

  final int line;
  final Term term;
  final bool entersApp;
}

List<Term> _validateTerms(
  List<CsvRow> rows,
  List<_ProductRow> products,
  List<String> errors,
) {
  final statusById = {for (final row in products) row.product.id: row.status};
  final activeNames = products
      .where((row) => row.status == 'active')
      .map((row) => row.product.name.toLowerCase())
      .toSet();
  final termRows = <_TermRow>[];
  for (final row in rows) {
    final where = '$_terms:${row.line}';
    final productId = row['product_id'];
    final term = row['term'];
    final regions = row['regions']
        .split(';')
        .map((region) => region.trim())
        .where((region) => region.isNotEmpty)
        .toList();
    if (!statusById.containsKey(productId)) {
      errors.add('$where: produto "$productId" não existe em $_products');
    }
    _checkTermText(term, activeNames, where, errors);
    for (final region in regions.where(
      (region) => !_regions.contains(region),
    )) {
      errors.add('$where: região "$region" não existe');
    }
    final entersApp = _checkTermStatus(row, regions, where, errors);
    if (entersApp && statusById[productId] == 'retired') {
      errors.add(
        '$where: termo "$term" entra no app mas aponta para produto retired',
      );
    }
    termRows.add(_TermRow(row.line, Term(term, productId, regions), entersApp));
  }
  _checkDuplicateTerms(termRows, errors);
  return [
    for (final row in termRows)
      if (row.entersApp) row.term,
  ];
}

void _checkTermText(
  String term,
  Set<String> activeNames,
  String where,
  List<String> errors,
) {
  if (term.isEmpty) errors.add('$where: termo vazio');
  if (term != term.toLowerCase()) {
    errors.add('$where: termo "$term" deve estar em minúsculas');
  }
  if (activeNames.contains(term.toLowerCase())) {
    errors.add('$where: termo "$term" repete o nome de um produto');
  }
}

/// Confere `status`, `ambiguous` e `evidence`; devolve se o termo entra no app.
bool _checkTermStatus(
  CsvRow row,
  List<String> regions,
  String where,
  List<String> errors,
) {
  final status = row['status'];
  final ambiguous = row['ambiguous'];
  if (!_termStatuses.contains(status)) {
    errors.add(
      '$where: status "$status" deve ser to_confirm, confirmed ou rejected',
    );
  }
  if (!_ambiguousValues.contains(ambiguous)) {
    errors.add('$where: ambiguous "$ambiguous" deve ser yes ou no');
  }
  if (status == 'confirmed' && regions.isNotEmpty && row['evidence'].isEmpty) {
    errors.add('$where: regionalismo confirmed precisa de evidence');
  }
  return status == 'confirmed' || (status == 'to_confirm' && ambiguous == 'no');
}

void _checkDuplicateTerms(List<_TermRow> termRows, List<String> errors) {
  final seenPairs = <(String, String)>{};
  final seenEntering = <String, _TermRow>{};
  for (final row in termRows) {
    final where = '$_terms:${row.line}';
    if (!seenPairs.add((row.term.term, row.term.productId))) {
      errors.add(
        '$where: termo "${row.term.term}" repetido para "${row.term.productId}"',
      );
    }
    if (row.entersApp) {
      final previous = seenEntering[row.term.term];
      seenEntering[row.term.term] = row;
      if (previous != null) {
        errors.add(
          '$where: termo "${row.term.term}" leva a "${row.term.productId}" e a '
          '"${previous.term.productId}" ($_terms:${previous.line}); só um pode entrar no app',
        );
      }
    }
  }
}

void _checkId(String id, String where, List<String> errors) {
  if (!_idPattern.hasMatch(id)) {
    errors.add('$where: id "$id" deve ter só minúsculas, números e _');
  }
}
