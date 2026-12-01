import 'package:equatable/equatable.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';

/// Compra do histórico, gravada a cada "Terminei": a data e o que foi comprado.
class Purchase extends Equatable {
  Purchase({required this.id, required this.date, required this.items}) {
    if (items.isEmpty) throw ArgumentError('Compra sem produtos');
  }

  /// Compra nova, com `id` novo, a partir dos itens riscados.
  factory Purchase.create({
    required DateTime date,
    required List<ListItem> items,
  }) => Purchase(
    id: PurchaseId.random(),
    date: date,
    items: items.map((item) => item.toPurchasedItem()).toList(),
  );

  final PurchaseId id;
  final DateTime date;
  final List<PurchasedItem> items;

  @override
  List<Object?> get props => [id.value, date, items];
}

/// Produto comprado, copiado do item no momento da compra. A previsão usa [productId] (ou [name],
/// para produto desconhecido); a quantidade fica gravada para uso futuro (plano §1.5).
class PurchasedItem extends Equatable {
  PurchasedItem({
    required this.productId,
    required this.name,
    required this.quantity,
  }) {
    if (name.trim().isEmpty) throw ArgumentError('Produto comprado sem nome');
  }

  final String? productId;
  final String name;
  final Quantity? quantity;

  @override
  List<Object?> get props => [productId, name, quantity];
}
