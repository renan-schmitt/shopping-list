import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';
import 'package:lista_de_compras/src/normalization/item_text_parser.dart';
import 'package:lista_de_compras/src/normalization/search_key.dart';

/// Produto repetido não duplica (#54, plano §1.1): acha na lista o item que já é o produto que a
/// pessoa quer pôr, para perguntar "Leite já está na lista. Quer mais um?".
///
/// É o mesmo item quando:
/// - é o mesmo produto do catálogo, mesmo com outro nome ("aipim" e "mandioca"); produto
///   desconhecido compara o nome normalizado ("Pão de queijo" = "paes de queijo");
/// - o detalhe é igual, normalizado ("leite desnatado" ≠ "leite da marca X" ≠ "leite");
/// - o item da lista não está riscado: riscado já está no carrinho, então o novo entra como outra
///   linha, para não esconder que ainda falta comprar.
class FindSameItemUseCase {
  const FindSameItemUseCase(this._repository);

  final ShoppingListRepository _repository;

  /// O item da lista que é o mesmo que [parsed], ou `null` se ele ainda não está na lista.
  Future<ListItem?> call(ParsedItem parsed) async {
    final productId = parsed.match?.product.id;
    final name = searchKey(parsed.name);
    final detail = _detailKey(parsed.detail);
    final sections = await _repository.observeSections().first;
    for (final section in sections) {
      for (final item in section.items) {
        final sameProduct = productId != null
            ? item.productId == productId
            : item.productId == null && searchKey(item.name) == name;
        if (sameProduct && !item.checked && _detailKey(item.detail) == detail) {
          return item;
        }
      }
    }
    return null;
  }

  String? _detailKey(String? detail) {
    if (detail == null) return null;
    final key = searchKey(detail);
    return key.isEmpty ? null : key;
  }
}
