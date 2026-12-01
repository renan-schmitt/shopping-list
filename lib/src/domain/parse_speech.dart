import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/normalization/item_text_parser.dart';
import 'package:lista_de_compras/src/normalization/pasted_list_cleaner.dart';
import 'package:lista_de_compras/src/normalization/search_key.dart';

/// Transforma o que a pessoa falou em produtos (plano §3.3). Cada trecho (o que veio entre duas
/// pausas) é separado por conta própria pelo [ItemTextParser.parseAll]. Das alternativas de um
/// trecho, fica a que tem mais produtos do catálogo; no empate, a mais provável (a primeira).
class ParseSpeechUseCase {
  const ParseSpeechUseCase(this._parser);

  final ItemTextParser _parser;

  /// [segments]: as alternativas de cada trecho, da mais provável para a menos.
  List<ParsedItem> call(List<List<String>> segments) => [
    for (final alternatives in segments) ..._best(alternatives),
  ];

  List<ParsedItem> _best(List<String> alternatives) {
    List<ParsedItem>? best;
    var bestCount = -1;
    for (final alternative in alternatives) {
      final items = _parser.parseAll(alternative);
      final count = items.where((item) => item.match != null).length;
      if (count > bestCount) {
        best = items;
        bestCount = count;
      }
    }
    return best ?? const [];
  }
}

/// Transforma uma lista recebida em texto (WhatsApp, #68, plano §1.6) em produtos, na ordem em que
/// vieram. O texto passa pelo `cleanPastedList` (marcadores, títulos, nomes de seção, quantidade
/// depois do produto) e cada trecho pelo [ItemTextParser.parseAll], o mesmo da voz.
///
/// O mesmo produto escrito duas vezes entra uma vez só, com a primeira quantidade.
class ParsePastedListUseCase {
  ParsePastedListUseCase(this._parser, CatalogIndex index)
    : _headings = {
        for (final name in [
          ...index.catalog.sections.map((section) => section.name),
          ..._titles,
        ])
          searchKey(name),
      };

  final ItemTextParser _parser;
  final Set<String> _headings;

  List<ParsedItem> call(String text) {
    final seen = <(String, String?)>{};
    final result = <ParsedItem>[];
    for (final piece in cleanPastedList(text, _headings)) {
      for (final item in _parser.parseAll(piece)) {
        // Como o FindSameItemUseCase: produto do catálogo pelo id; desconhecido, pelo nome.
        final product = item.match?.product.id ?? '?${searchKey(item.name)}';
        final detail = item.detail == null ? null : searchKey(item.detail!);
        if (seen.add((product, detail))) result.add(item);
      }
    }
    return result;
  }

  /// Títulos comuns de lista, que não são produto.
  static const _titles = [
    'Lista',
    'Lista de compras',
    'Lista de compra',
    'Lista do mercado',
    'Lista de mercado',
    'Lista da feira',
    'Lista do supermercado',
    'Compras',
    'Compras do mês',
    'Mercado',
    'Supermercado',
    'Feira',
  ];
}
