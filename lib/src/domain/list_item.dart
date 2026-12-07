import 'package:equatable/equatable.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/purchase.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';

/// Produto na lista de compras.
///
/// Mostra sempre o nome que a pessoa usou ([name], ex.: "aipim") e aponta para o produto canônico do
/// catálogo ([productId], ex.: `cassava`), que dá a seção e o histórico.
class ListItem extends Equatable {
  ListItem({
    required this.id,
    required this.name,
    required this.productId,
    required this.sectionId,
    this.quantity,
    this.detail,
    this.checked = false,
  }) {
    if (name.trim().isEmpty || name != name.trim()) {
      throw ArgumentError('Nome vazio ou com espaços nas pontas');
    }
    final detail = this.detail;
    if (detail != null && (detail.trim().isEmpty || detail != detail.trim())) {
      throw ArgumentError('Detalhe vazio ou com espaços nas pontas');
    }
    if (sectionId.trim().isEmpty) throw ArgumentError('Item sem seção');
  }

  /// Item novo, ainda não riscado, com `id` novo. Tira os espaços das pontas do nome e do
  /// detalhe; detalhe em branco vira `null`.
  factory ListItem.create({
    required String name,
    required String? productId,
    required String sectionId,
    Quantity? quantity,
    String? detail,
  }) {
    final trimmedDetail = detail?.trim();
    return ListItem(
      id: ListItemId.random(),
      name: name.trim(),
      productId: productId,
      sectionId: sectionId,
      quantity: quantity,
      detail: trimmedDetail == null || trimmedDetail.isEmpty
          ? null
          : trimmedDetail,
    );
  }

  final ListItemId id;

  /// Nome como a pessoa escreveu ou falou, sem espaços nas pontas.
  final String name;

  /// `id` do produto no catálogo; `null` para produto que o app não reconhece.
  final String? productId;

  /// Seção onde o item aparece. Fica no item porque a pessoa pode trocar (#56).
  final String sectionId;

  /// `null` quando a pessoa não informou quantidade.
  final Quantity? quantity;

  /// Detalhe livre junto ao nome ("desnatado", "da marca X"); `null` quando não há.
  final String? detail;

  /// Riscado (já está no carrinho).
  final bool checked;

  /// Cópia com campos trocados. [quantity] e [detail] aceitam `null` de propósito: passe uma função
  /// que devolve o novo valor (`() => null` apaga).
  ListItem copyWith({
    ListItemId? id,
    String? name,
    String? productId,
    String? sectionId,
    Quantity? Function()? quantity,
    String? Function()? detail,
    bool? checked,
  }) => ListItem(
    id: id ?? this.id,
    name: name ?? this.name,
    productId: productId ?? this.productId,
    sectionId: sectionId ?? this.sectionId,
    quantity: quantity != null ? quantity() : this.quantity,
    detail: detail != null ? detail() : this.detail,
    checked: checked ?? this.checked,
  );

  /// Risca o item.
  ListItem check() => copyWith(checked: true);

  /// Tira o risco do item.
  ListItem uncheck() => copyWith(checked: false);

  /// "Sim, mais um" (#54): soma na quantidade o que a pessoa pediu de novo ([more]). Sem quantidade,
  /// o item conta como 1 unidade. Se [more] está em outra unidade (ou não veio), soma 1 na unidade
  /// do item: "leite" → 2 leites; "2 pacotes" + "3 pacotes" → 5 pacotes; "1 kg" + "2 latas" → 2 kg.
  ListItem addMore(Quantity? more) {
    final current = quantity ?? Quantity(1);
    final added = more != null && more.unit == current.unit ? more.amount : 1.0;
    return copyWith(
      quantity: () => Quantity(current.amount + added, current.unit),
    );
  }

  /// O botão "−" da edição (#55) tem efeito: sem quantidade, o item conta como 1 e não diminui.
  bool get canDecreaseQuantity => (quantity?.amount ?? 1.0) > 1.0;

  /// Botão "+" da edição (#55): soma 1 na unidade do item; sem quantidade, o item conta como 1 e vai
  /// a 2. Menos de 1 (ex.: ½ kg) sobe para 1.
  ListItem increaseQuantity() {
    final current = quantity ?? Quantity(1);
    final amount = current.amount < 1.0 ? 1.0 : current.amount + 1.0;
    return copyWith(quantity: () => Quantity(amount, current.unit));
  }

  /// Botão "−" da edição (#55): tira 1, só acima de 1 ([canDecreaseQuantity]). Voltar a 1 numa
  /// contagem simples apaga a quantidade, porque o "1" sozinho não aparece na lista; "2 kg" vai a "1 kg".
  ListItem decreaseQuantity() {
    final current = quantity;
    if (current == null || !canDecreaseQuantity) return this;
    final amount = current.amount - 1.0;
    final single = amount == 1.0 && current.unit == QuantityUnit.unit;
    return copyWith(
      quantity: () => single ? null : Quantity(amount, current.unit),
    );
  }

  /// Cópia do item para gravar no histórico.
  PurchasedItem toPurchasedItem() =>
      PurchasedItem(productId: productId, name: name, quantity: quantity);

  @override
  List<Object?> get props => [
    id.value,
    name,
    productId,
    sectionId,
    quantity,
    detail,
    checked,
  ];
}
