import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Identificador do item, em UUID: o "Desfazer" devolve o item com o mesmo `id`.
extension type const ListItemId(String value) {
  factory ListItemId.random() => ListItemId(_uuid.v4());
}

/// Identificador da compra, em UUID.
extension type const PurchaseId(String value) {
  factory PurchaseId.random() => PurchaseId(_uuid.v4());
}
