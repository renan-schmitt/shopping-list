import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/normalization/item_text_parser.dart';

/// Troca o nome do item na edição (#55), sem gravar: quem grava é o `EditItemUseCase`.
///
/// O nome fica como a pessoa escreveu. Se o começo dele é outro produto do catálogo ("leite" → "pão
/// francês"), o item passa a apontar para esse produto, com o ícone e a seção dele. Se é o mesmo
/// produto ou um que o app não conhece, produto e seção ficam como estavam (a seção pode ter sido
/// escolhida pela pessoa, #56). Nome em branco não muda nada.
class RenameItemUseCase {
  const RenameItemUseCase(this._parser);

  final ItemTextParser _parser;

  ListItem call(ListItem item, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed == item.name) return item;
    final product = _parser.parse(trimmed)?.match?.product;
    if (product == null || product.id == item.productId) {
      return item.copyWith(name: trimmed);
    }
    return item.copyWith(
      name: trimmed,
      productId: product.id,
      sectionId: product.sectionId,
    );
  }

  /// O mesmo, para um produto da conferência (#136), que ainda não está na lista: outro produto
  /// conhecido troca o produto; o mesmo ou um desconhecido mantém o que o leitor tinha entendido.
  ParsedItem parsed(ParsedItem item, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed == item.name) return item;
    final match = _parser.parse(trimmed)?.match;
    if (match == null || match.product.id == item.match?.product.id) {
      return item.copyWith(name: trimmed);
    }
    return item.copyWith(name: trimmed, match: match);
  }
}
