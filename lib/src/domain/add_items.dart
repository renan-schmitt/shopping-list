import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/domain/learn_preferred_term.dart';
import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/domain/remember_section.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';
import 'package:lista_de_compras/src/normalization/item_text_parser.dart';

/// Põe na lista os produtos entendidos no texto ou na fala ([ParsedItem]), na ordem em que vieram.
/// Produto desconhecido entra normalmente, em "Outros" (ver [toListItem]). Produto para o qual a
/// pessoa já escolheu a seção entra nela ([RememberSectionUseCase], #56). O nome usado ensina o
/// termo preferido do produto ([LearnPreferredTermUseCase]).
class AddItemsUseCase {
  const AddItemsUseCase(
    this._repository,
    this._learnPreferredTerm,
    this._rememberSection,
  );

  final ShoppingListRepository _repository;
  final LearnPreferredTermUseCase _learnPreferredTerm;
  final RememberSectionUseCase _rememberSection;

  /// Devolve os itens como entraram na lista.
  Future<List<ListItem>> call(List<ParsedItem> parsedItems) async {
    if (parsedItems.isEmpty) return const [];
    final sectionChoices = await _rememberSection.choices();
    final items = <ListItem>[];
    for (final parsed in parsedItems) {
      final item = sectionChoices.applyTo(parsed.toListItem());
      await _repository.add(item);
      await _learnPreferredTerm(item);
      items.add(item);
    }
    return items;
  }
}

/// Item novo da lista, com o nome que a pessoa usou. Produto do catálogo leva o `id` e a seção dele;
/// produto desconhecido fica sem produto e vai para "Outros" ([CatalogSection.otherId]). A seção
/// escolhida pela pessoa ([SectionChoices]) é aplicada por quem põe na lista (plano §1.3 e §1.4).
extension ParsedItemToListItem on ParsedItem {
  ListItem toListItem() => ListItem.create(
    name: name,
    productId: match?.product.id,
    sectionId: match?.product.sectionId ?? CatalogSection.otherId,
    quantity: quantity,
    detail: detail,
  );
}
