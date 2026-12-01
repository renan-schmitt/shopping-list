import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/core/clock.dart';
import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/domain/observe_products.dart';
import 'package:lista_de_compras/src/domain/product_key.dart';
import 'package:lista_de_compras/src/domain/purchase.dart';
import 'package:lista_de_compras/src/domain/remember_section.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';
import 'package:lista_de_compras/src/prediction/purchase_pattern.dart';

/// **Sim, pôr na lista** do "Está faltando?" (plano §1.5, #64) e o toque num produto de "Você costuma
/// comprar" (#65): o produto entra sem quantidade, com o [name] dado (por padrão, o da última compra,
/// que já é o que a pessoa usa), na seção do catálogo (desconhecido, em "Outros") ou na que ela
/// escolheu para ele ([RememberSectionUseCase]).
class AcceptSuggestionUseCase {
  const AcceptSuggestionUseCase(
    this._repository,
    this._rememberSection,
    this._index,
  );

  final ShoppingListRepository _repository;
  final RememberSectionUseCase _rememberSection;
  final CatalogIndex _index;

  /// Devolve o item como entrou na lista.
  Future<ListItem> call(PurchasePattern pattern, {String? name}) async {
    final catalogProduct = pattern.productId == null
        ? null
        : _index.product(pattern.productId!);
    final item = ListItem.create(
      name: name ?? pattern.name,
      productId: catalogProduct?.id ?? pattern.productId,
      sectionId: catalogProduct?.sectionId ?? CatalogSection.otherId,
    );
    final placed = (await _rememberSection.choices()).applyTo(item);
    await _repository.add(placed);
    return placed;
  }
}

/// **Não** do "Está faltando?" (plano §3.4, #64): o produto só volta depois de mais um intervalo
/// inteiro, contado de agora; comprar recomeça a contagem ([ObserveOverdueProductsUseCase]).
class DismissSuggestionUseCase {
  const DismissSuggestionUseCase(this._repository, this._clock);

  final SuggestionDismissalRepository _repository;
  final Clock _clock;

  Future<void> call(OverdueProduct product) =>
      _repository.dismiss(product.pattern.key, _clock.now());
}

/// **Adicionar** num produto de "O que já comprei" (2026-11-29): põe o produto de volta na lista,
/// com o nome e a quantidade daquela compra, na seção do catálogo (desconhecido, em "Outros") ou na
/// que a pessoa escolheu para ele ([RememberSectionUseCase]). Produto que já está na lista, riscado
/// ou não (`productKey`), não entra de novo: um toque duplo não duplica.
class AddPurchasedItemUseCase {
  const AddPurchasedItemUseCase(
    this._repository,
    this._observeList,
    this._rememberSection,
    this._index,
  );

  final ShoppingListRepository _repository;
  final ObserveListUseCase _observeList;
  final RememberSectionUseCase _rememberSection;
  final CatalogIndex _index;

  /// Devolve o item como entrou na lista, ou `null` se ele já estava lá.
  Future<ListItem?> call(PurchasedItem purchased) async {
    final sections = await _observeList().first;
    final key = productKey(purchased.productId, purchased.name, _index);
    final onList = sections
        .expand((section) => section.items)
        .any((item) => productKey(item.productId, item.name, _index) == key);
    if (onList) return null;
    final catalogProduct = purchased.productId == null
        ? null
        : _index.product(purchased.productId!);
    final item = ListItem.create(
      name: purchased.name,
      productId: catalogProduct?.id ?? purchased.productId,
      sectionId: catalogProduct?.sectionId ?? CatalogSection.otherId,
      quantity: purchased.quantity,
    );
    final placed = (await _rememberSection.choices()).applyTo(item);
    await _repository.add(placed);
    return placed;
  }
}
