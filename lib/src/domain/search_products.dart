import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/catalog/catalog_search.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';
import 'package:lista_de_compras/src/normalization/item_text_parser.dart';

/// Opções da tela de adicionar para o texto digitado, prontas para o `AddItemsUseCase`.
class ProductOptions {
  const ProductOptions({
    required this.found,
    required this.unknown,
    this.unknownFirst = false,
  });

  static const none = ProductOptions(found: [], unknown: null);

  /// Produtos do catálogo, do mais provável ao menos provável.
  final List<ParsedItem> found;

  /// O texto como a pessoa escreveu, sem produto do catálogo (#49); `null` quando o texto já é um produto.
  final ParsedItem? unknown;

  /// O [unknown] vem antes do [found] (2026-11-23): nenhum nome do catálogo começa com o que foi
  /// digitado, só há batidas aproximadas ("nescau" → Nescafé); o mais provável é a pessoa querer o
  /// texto como está.
  final bool unknownFirst;

  bool get isEmpty => found.isEmpty && unknown == null;

  /// A opção que entra na lista pela tecla "pronto" do teclado: a que aparece primeiro.
  ParsedItem? first() =>
      unknownFirst ? unknown : (found.firstOrNull ?? unknown);
}

/// Busca enquanto a pessoa digita (#53, plano §1.2). O texto passa pelo [ItemTextParser], então
/// "2 litros de leite" já vem com a quantidade, que vale para todas as opções.
///
/// Ordem das opções:
/// 1. o produto que o texto já nomeia, com o detalhe ("café da marca X");
/// 2. a busca aproximada no catálogo ("maca" → Maçã), sem repetir produto;
/// 3. o produto desconhecido, com o texto todo como nome, quando o texto não é exatamente um nome
///    ou sinônimo do catálogo. Ele sobe para o topo quando só há batidas aproximadas
///    ("nescau" → **Pôr “nescau” na lista** antes de Nescafé; "lei" → Leite continua primeiro).
///
/// Produto do catálogo leva o nome ou o sinônimo do catálogo que bateu, com acento e no singular:
/// "maca" → Maçã, "macaxeiras" → macaxeira (regionalismo de Mandioca). Nas opções da busca
/// aproximada, o termo que a pessoa costuma usar ([PreferredTermRepository], plano §1.3) vem no
/// lugar: quem já pôs "cacetinho" na lista vê "cacetinho" ao digitar "pão". O produto que o texto
/// já nomeia fica com o termo digitado.
class SearchProductsUseCase {
  const SearchProductsUseCase(this._index, this._parser, this._preferredTerms);

  /// Botões grandes: mais que isso vira rolagem demais (a pessoa refina digitando).
  static const maxResults = 10;

  final CatalogIndex _index;
  final ItemTextParser _parser;
  final PreferredTermRepository _preferredTerms;

  Future<ProductOptions> call(String text) async {
    final parsed = _parser.parse(text);
    if (parsed == null) return ProductOptions.none;
    // O texto depois da quantidade: o nome e o detalhe, ou o nome todo do desconhecido.
    final typed = [
      parsed.name,
      if (parsed.detail != null) parsed.detail!,
    ].join(' ');

    final results = _index.search(typed, limit: maxResults);
    final preferredTerms = await _preferredTerms.preferredTerms(
      results.map((result) => result.product.id),
    );
    final found = <ParsedItem>[];
    final match = parsed.match;
    if (match != null) found.add(parsed.copyWith(name: _catalogName(match)));
    for (final result in results) {
      final resultMatch = ProductMatch(result.product, result.term);
      if (found.every((item) => item.match?.product.id != result.product.id)) {
        final name =
            preferredTerms[result.product.id] ?? _catalogName(resultMatch);
        found.add(
          ParsedItem(
            name: name,
            match: resultMatch,
            quantity: parsed.quantity,
            detail: null,
          ),
        );
      }
    }

    final isExactProduct = parsed.match != null && parsed.detail == null;
    final unknown = isExactProduct
        ? null
        : ParsedItem(
            name: typed,
            match: null,
            quantity: parsed.quantity,
            detail: null,
          );
    // Com produto no texto ("café da marca X"), ele continua primeiro.
    final unknownFirst =
        unknown != null &&
        parsed.match == null &&
        results.every((result) => result.kind == MatchKind.approx);
    return ProductOptions(
      found: found.take(maxResults).toList(),
      unknown: unknown,
      unknownFirst: unknownFirst,
    );
  }

  String _catalogName(ProductMatch match) =>
      match.term?.term ?? match.product.name;
}
