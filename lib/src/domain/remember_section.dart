import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/domain/product_key.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';

/// Lembra a seção que a pessoa escolheu para um produto (plano §1.4, #56). A escolha vale para o
/// produto do catálogo (pelo `id`, qualquer que seja o nome usado: "aipim" e "mandioca" juntos) ou,
/// para produto desconhecido, para o nome normalizado ("Sabões de coco" = "sabão de coco").
class RememberSectionUseCase {
  const RememberSectionUseCase(this._index, this._repository);

  final CatalogIndex _index;
  final SectionChoiceRepository _repository;

  /// Guarda a seção do [item] como a escolha da pessoa para o produto dele.
  Future<void> learn(ListItem item) =>
      _repository.learn(_sectionChoiceKey(item, _index), item.sectionId);

  /// As escolhas guardadas, para aplicar nos itens que entram ou mudam de produto.
  Future<SectionChoices> choices() async =>
      SectionChoices(await _repository.choices(), _index);
}

/// As seções escolhidas pela pessoa, já carregadas do banco ([RememberSectionUseCase.choices]).
class SectionChoices {
  const SectionChoices(this._choices, this._index);

  /// Nenhuma escolha (ex.: antes de carregar do banco).
  factory SectionChoices.none(CatalogIndex index) =>
      SectionChoices(const {}, index);

  final Map<String, String> _choices;
  final CatalogIndex _index;

  /// O [item] na seção escolhida para o produto dele, se houver; senão, como veio. Escolha de uma
  /// seção que o catálogo não tem mais é ignorada.
  ListItem applyTo(ListItem item) {
    final sectionId = _choices[_sectionChoiceKey(item, _index)];
    if (sectionId == null || _index.section(sectionId) == null) return item;
    return item.copyWith(sectionId: sectionId);
  }

  /// Se [a] e [b] são o mesmo produto para a escolha da seção.
  bool sameProduct(ListItem a, ListItem b) =>
      _sectionChoiceKey(a, _index) == _sectionChoiceKey(b, _index);
}

/// Chave da escolha: a mesma da previsão (`productKey`).
String _sectionChoiceKey(ListItem item, CatalogIndex index) =>
    productKey(item.productId, item.name, index);
