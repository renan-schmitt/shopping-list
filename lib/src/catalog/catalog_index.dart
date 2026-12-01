import 'package:equatable/equatable.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/catalog/catalog_search.dart';
import 'package:lista_de_compras/src/normalization/search_key.dart';

/// Produto do catálogo achado por um texto e por onde ele bateu.
class ProductMatch extends Equatable {
  const ProductMatch(this.product, this.term);

  final CatalogProduct product;

  /// Sinônimo ou regionalismo que bateu; `null` quando bateu pelo nome do produto.
  final CatalogTerm? term;

  @override
  List<Object?> get props => [product, term];
}

/// Índice em memória do [Catalog], montado uma vez (plano §4.3: o catálogo cabe em memória, sem FTS).
///
/// `key` transforma nomes de produto, termos e o texto procurado na chave de busca. O padrão é a
/// `searchKey` (minúsculas, sem acento, singular); novas etapas entram nela sem mudar o índice.
class CatalogIndex {
  CatalogIndex(this.catalog, {String Function(String)? key})
    : _key = key ?? searchKey,
      _productsById = {
        for (final product in catalog.products) product.id: product,
      },
      _sectionsById = {
        for (final section in catalog.sections) section.id: section,
      } {
    for (final product in catalog.products) {
      _productsBySection.putIfAbsent(product.sectionId, () => []).add(product);
    }
    for (final term in catalog.terms) {
      _termsByProduct.putIfAbsent(term.productId, () => []).add(term);
    }
    for (final product in catalog.products) {
      _addTo(product.name, ProductMatch(product, null));
    }
    for (final term in catalog.terms) {
      final product = _productsById[term.productId];
      if (product != null) _addTo(term.term, ProductMatch(product, term));
    }
    longestKeyWords = _matchesByKey.keys.fold(0, (max, key) {
      final words = key.split(' ').length;
      return words > max ? words : max;
    });
  }

  static const defaultSearchLimit = 20;

  final Catalog catalog;
  final String Function(String) _key;
  final Map<String, CatalogProduct> _productsById;
  final Map<String, CatalogSection> _sectionsById;
  final Map<String, List<CatalogProduct>> _productsBySection = {};
  final Map<String, List<CatalogTerm>> _termsByProduct = {};

  /// Chave → produtos com esse nome ou termo, um por produto; mais de um quando textos diferentes
  /// caem na mesma chave. Quem bate pelo nome vem antes.
  final Map<String, List<ProductMatch>> _matchesByKey = {};

  /// Maior número de palavras de um nome ou termo, já como chave; nenhum texto mais longo bate em [resolve].
  late final int longestKeyWords;

  late final CatalogSearch _catalogSearch = CatalogSearch(
    catalog.products,
    catalog.terms,
    _productsById,
    _key,
  );

  /// Produto pelo `id`; um `id` antigo devolve o produto que o absorveu.
  CatalogProduct? product(String id) =>
      _productsById[catalog.replacements[id] ?? id];

  CatalogSection? section(String id) => _sectionsById[id];

  /// Ícone de um item da lista (plano §4.4): o do produto ou, sem ícone próprio, o da seção do
  /// produto. Produto desconhecido ([productId] `null` ou fora do catálogo) usa o ícone da seção do
  /// item, [sectionId]; em "Outros" é o ícone genérico. Seção que o catálogo não tem vale "Outros".
  CatalogIcon icon(String? productId, String sectionId) {
    final product = productId == null ? null : this.product(productId);
    final section =
        _sectionsById[product?.sectionId ?? sectionId] ??
        _sectionsById[CatalogSection.otherId]!;
    return product?.icon ?? section.icon;
  }

  /// Produtos da seção, na ordem dentro dela.
  List<CatalogProduct> productsIn(String sectionId) =>
      _productsBySection[sectionId] ?? const [];

  /// Sinônimos e regionalismos do produto.
  List<CatalogTerm> termsOf(String productId) =>
      _termsByProduct[productId] ?? const [];

  /// Produtos cujo nome ou termo tem a mesma chave de [text], sem repetir; quem bate pelo nome vem antes.
  List<CatalogProduct> findByKey(String text) =>
      (_matchesByKey[_key(text)] ?? const [])
          .map((match) => match.product)
          .toList();

  /// Produto canônico de [text] pelo nome ou por sinônimo/regionalismo ("Macaxeiras" → Mandioca, pelo
  /// termo "macaxeira"); `null` quando o catálogo não conhece o texto. Se a chave cair em mais de um
  /// produto, vale o primeiro de [findByKey].
  ProductMatch? resolve(String text) => _matchesByKey[_key(text)]?.firstOrNull;

  /// Busca enquanto a pessoa digita, tolerando texto incompleto e erro de digitação ("maca" → Maçã,
  /// "fejao" → Feijão). Ordem: da batida exata à aproximada ([MatchKind]), depois menos erros e
  /// depois os mais comprados, por [purchaseCounts] (`id` do produto → quantas vezes foi comprado).
  /// Cada produto aparece uma vez; texto vazio não acha nada.
  List<SearchResult> search(
    String text, {
    Map<String, int> purchaseCounts = const {},
    int limit = defaultSearchLimit,
  }) => _catalogSearch.search(text, purchaseCounts, limit);

  void _addTo(String text, ProductMatch match) {
    final matches = _matchesByKey.putIfAbsent(_key(text), () => []);
    if (matches.every((existing) => existing.product != match.product)) {
      matches.add(match);
    }
  }
}
