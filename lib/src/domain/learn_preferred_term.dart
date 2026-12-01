import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';

/// Aprende o termo preferido (plano §1.3) a partir do item que a pessoa pôs na lista ou renomeou.
///
/// Só aprende quando o nome do item é exatamente um nome ou sinônimo do catálogo para o produto do
/// item ("macaxeiras" → Mandioca). Grava a grafia do catálogo, com acento e no singular
/// ("macaxeira"). Nome livre ("cacetinho da padaria") e produto desconhecido não ensinam nada. Vale
/// o último termo usado.
class LearnPreferredTermUseCase {
  const LearnPreferredTermUseCase(this._index, this._repository);

  final CatalogIndex _index;
  final PreferredTermRepository _repository;

  Future<void> call(ListItem item) async {
    final productId = item.productId == null
        ? null
        : _index.product(item.productId!)?.id;
    if (productId == null) return;
    final match = _index.resolve(item.name);
    if (match == null || match.product.id != productId) return;
    await _repository.learn(productId, match.term?.term ?? match.product.name);
  }
}
