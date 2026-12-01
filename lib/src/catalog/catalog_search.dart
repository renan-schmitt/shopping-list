import 'package:equatable/equatable.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/normalization/edit_distance.dart';

/// Produto achado pela busca, por onde bateu e quão forte foi a batida.
class SearchResult extends Equatable {
  const SearchResult(this.product, this.term, this.kind);

  final CatalogProduct product;

  /// Sinônimo ou regionalismo que bateu; `null` quando bateu pelo nome do produto.
  final CatalogTerm? term;
  final MatchKind kind;

  @override
  List<Object?> get props => [product, term, kind];
}

/// Como o texto procurado bateu, da batida mais forte para a mais fraca (é a ordem do resultado).
enum MatchKind {
  /// Mesma chave: "macas" → Maçã.
  exact,

  /// A chave começa com o texto: "arr" → Arroz.
  prefix,

  /// Outra palavra da chave começa com o texto: "moid" → Carne moída.
  wordPrefix,

  /// Com erro de digitação: "fejao" → Feijão, "macax" → Mandioca (pelo termo "macaxeira").
  approx,
}

/// Busca aproximada no catálogo (plano §1.2 e §4.3), sobre as chaves de nomes e termos.
///
/// Ordem do resultado: tipo da batida ([MatchKind]) → menos erros → mais comprados → nome antes de
/// termo → chave mais curta → ordem do catálogo. Cada produto aparece uma vez, pela melhor batida.
class CatalogSearch {
  CatalogSearch(
    List<CatalogProduct> products,
    List<CatalogTerm> terms,
    Map<String, CatalogProduct> productsById,
    this._key,
  ) {
    for (final product in products) {
      _entries.add(_Entry(product, null, _key(product.name)));
    }
    for (final term in terms) {
      final product = productsById[term.productId];
      if (product != null) _entries.add(_Entry(product, term, _key(term.term)));
    }
    _entries.removeWhere((entry) => entry.key.isEmpty);
    for (var i = 0; i < products.length; i++) {
      _catalogOrder[products[i].id] = i;
    }
  }

  final String Function(String) _key;
  final List<_Entry> _entries = [];
  final Map<String, int> _catalogOrder = {};

  static const _oneErrorLength = 3;
  static const _twoErrorsLength = 6;

  /// Texto curto não aceita erro (senão "pa" acharia meio catálogo); depois 1 erro e, a partir de 6 letras, 2.
  static int _maxErrorsFor(String typed) {
    if (typed.length < _oneErrorLength) return 0;
    if (typed.length < _twoErrorsLength) return 1;
    return 2;
  }

  List<SearchResult> search(
    String text,
    Map<String, int> purchaseCounts,
    int limit,
  ) {
    final typed = _key(text);
    if (typed.isEmpty || limit <= 0) return const [];
    final maxErrors = _maxErrorsFor(typed);

    final best = <String, _Hit>{};
    for (final entry in _entries) {
      final hit = entry.match(typed, maxErrors);
      if (hit == null) continue;
      final current = best[entry.product.id];
      if (current == null || hit.rank < current.rank) {
        best[entry.product.id] = hit;
      }
    }
    final sorted = best.values.toList()
      ..sort((a, b) {
        var c = a.kind.index.compareTo(b.kind.index);
        if (c != 0) return c;
        c = a.errors.compareTo(b.errors);
        if (c != 0) return c;
        c = (purchaseCounts[b.entry.product.id] ?? 0).compareTo(
          purchaseCounts[a.entry.product.id] ?? 0,
        );
        if (c != 0) return c;
        c = (a.entry.term != null ? 1 : 0).compareTo(
          b.entry.term != null ? 1 : 0,
        );
        if (c != 0) return c;
        c = a.entry.key.length.compareTo(b.entry.key.length);
        if (c != 0) return c;
        return (_catalogOrder[a.entry.product.id] ?? 1 << 30).compareTo(
          _catalogOrder[b.entry.product.id] ?? 1 << 30,
        );
      });
    return sorted
        .take(limit)
        .map((hit) => SearchResult(hit.entry.product, hit.entry.term, hit.kind))
        .toList();
  }
}

const _wordSeparators = {' ', '-'};
const _rankStep = 10;

class _Entry {
  _Entry(this.product, this.term, this.key) {
    for (var i = 1; i < key.length; i++) {
      if (_wordSeparators.contains(key[i - 1])) laterWordStarts.add(i);
    }
  }

  final CatalogProduct product;
  final CatalogTerm? term;
  final String key;

  /// Onde começa cada palavra da chave depois da primeira.
  final List<int> laterWordStarts = [];

  _Hit? match(String typed, int maxErrors) {
    if (key == typed) return _Hit(this, MatchKind.exact, 0);
    if (key.startsWith(typed)) return _Hit(this, MatchKind.prefix, 0);
    if (laterWordStarts.any((start) => key.startsWith(typed, start))) {
      return _Hit(this, MatchKind.wordPrefix, 0);
    }
    if (maxErrors == 0) return null;
    final errors = _approxErrors(typed, maxErrors);
    return errors <= maxErrors ? _Hit(this, MatchKind.approx, errors) : null;
  }

  int _approxErrors(String typed, int maxErrors) {
    var errors = editDistance(typed, key, maxErrors, prefix: true);
    for (final start in laterWordStarts) {
      if (errors == 1) break;
      final other = editDistance(
        typed,
        key,
        maxErrors,
        prefix: true,
        targetStart: start,
      );
      if (other < errors) errors = other;
    }
    return errors;
  }
}

class _Hit {
  _Hit(this.entry, this.kind, this.errors);

  final _Entry entry;
  final MatchKind kind;
  final int errors;

  /// Para escolher a melhor batida de um produto: tipo, erros, nome antes de termo.
  int get rank =>
      (kind.index * _rankStep + errors) * 2 + (entry.term == null ? 0 : 1);
}
