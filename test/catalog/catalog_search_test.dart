import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/catalog/catalog_search.dart';
import 'package:lista_de_compras/src/catalog/embedded_catalog.g.dart';

/// Busca aproximada com ranking (#43).
void main() {
  final index = CatalogIndex(embeddedCatalog);

  String? firstId(String text) => index.search(text).firstOrNull?.product.id;

  List<String> ids(String text, [Map<String, int> counts = const {}]) => index
      .search(text, purchaseCounts: counts)
      .map((result) => result.product.id)
      .toList();

  test('acha sem acento, no plural e em maiúsculas', () {
    expect(firstId('maca'), 'apple');
    expect(firstId('MAÇÃS'), 'apple');
    expect(firstId('paes franceses'), 'french_bread');
  });

  test('acha com erro de digitação', () {
    expect(firstId('fejao'), 'beans');
    expect(firstId('arros'), 'rice');
    expect(firstId('bananna'), 'banana');
    expect(firstId('mcaa'), 'apple');
    expect(firstId('macaxiera'), 'cassava');
  });

  test('acha enquanto digita', () {
    expect(firstId('macax'), 'cassava');
    expect(ids('arr'), contains('rice'));
    expect(ids('carne moi'), contains('ground_beef'));
    expect(ids('moid'), contains('ground_beef'));
  });

  test('acha por sinônimo e regionalismo e diz qual termo', () {
    final result = index.search('aipim').first;
    expect(result.product.id, 'cassava');
    expect(result.term?.term, 'aipim');
    expect(result.kind, MatchKind.exact);
    expect(firstId('Cacetinho'), 'french_bread');
  });

  test('exato vem antes de prefixo e prefixo antes de aproximado', () {
    final results = index.search('arroz');
    expect(results.first.product.id, 'rice');
    expect(results.first.kind, MatchKind.exact);
    final kinds = results.map((result) => result.kind.index).toList();
    expect(kinds, [...kinds]..sort());
    expect(results.any((result) => result.kind == MatchKind.prefix), isTrue);
  });

  test('cada produto aparece uma vez', () {
    for (final text in ['maca', 'aipim', 'feijao', 'pao', 'leite']) {
      final found = ids(text);
      expect(found, found.toSet().toList(), reason: text);
    }
  });

  test('os mais comprados desempatam', () {
    final withoutHistory = ids('feijao');
    expect(withoutHistory.first, 'beans');
    expect(withoutHistory.indexOf('black_beans'), greaterThan(1));
    final withHistory = ids('feijao', {'black_beans': 5, 'carioca_beans': 2});
    expect(withHistory.take(3), ['beans', 'black_beans', 'carioca_beans']);
  });

  test('texto curto não aceita erro', () {
    expect(
      index.search('pa').every((result) => result.kind != MatchKind.approx),
      isTrue,
    );
    expect(index.search('qz'), isEmpty);
  });

  test('texto desconhecido ou em branco não acha nada', () {
    expect(index.search('xyzzy'), isEmpty);
    expect(index.search(''), isEmpty);
    expect(index.search('   '), isEmpty);
  });

  test('respeita o limite', () {
    expect(index.search('a', limit: 3), hasLength(3));
    expect(index.search('arroz', limit: 0), isEmpty);
    expect(
      index.search('a').length,
      lessThanOrEqualTo(CatalogIndex.defaultSearchLimit),
    );
  });

  test('regras de ranking num catálogo pequeno', () {
    CatalogProduct product(String id, String name) =>
        CatalogProduct(id, name, 'produce', 1, null, null);
    final small = CatalogIndex(
      Catalog(
        sections: const [
          CatalogSection('produce', 'Hortifrúti', 1, FluentIcon('Leafy green')),
        ],
        products: [
          product('melon', 'Melão'),
          product('melancia', 'Melancia'),
          product('mel', 'Mel'),
          product('bread', 'Pão de mel'),
        ],
        terms: const [CatalogTerm('melaço', 'mel', {})],
        replacements: const {},
        retiredProductIds: const {},
      ),
    );
    List<(String, MatchKind)> found(
      String text, [
      Map<String, int> counts = const {},
    ]) => small
        .search(text, purchaseCounts: counts)
        .map((result) => (result.product.id, result.kind))
        .toList();

    expect(found('mel'), [
      ('mel', MatchKind.exact),
      ('melon', MatchKind.prefix),
      ('melancia', MatchKind.prefix),
      ('bread', MatchKind.wordPrefix),
    ]);
    expect(found('mel', {'melancia': 3})[1].$1, 'melancia');
    expect(found('mela'), [
      ('melon', MatchKind.prefix),
      ('melancia', MatchKind.prefix),
      ('mel', MatchKind.prefix),
      ('bread', MatchKind.approx),
    ]);
  });

  test('a busca é rápida no catálogo todo', () {
    final texts = [
      'a',
      'ma',
      'maca',
      'fejao',
      'arros',
      'macaxiera',
      'carne moi',
      'xyzzy',
      'bananna', //
      for (final product in index.catalog.products)
        product.name.substring(
          0,
          product.name.length < 4 ? product.name.length : 4,
        ),
    ].take(200).toList();
    for (var i = 0; i < 3; i++) {
      for (final text in texts) {
        index.search(text);
      }
    }
    final times = <Duration>[];
    for (final text in texts) {
      final watch = Stopwatch()..start();
      index.search(text);
      times.add(watch.elapsed);
    }
    times.sort();
    final median = times[times.length ~/ 2];
    // 10× abaixo dos 50 ms pedidos, para sobrar folga em aparelho de entrada.
    expect(
      median,
      lessThan(const Duration(milliseconds: 5)),
      reason: 'Mediana de $median por busca',
    );
  });
}
