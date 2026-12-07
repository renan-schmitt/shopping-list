import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';

ListRowUi _row(
  String id,
  String name, {
  Quantity? quantity,
  String? detail,
  bool checked = false,
}) => ListRowUi(
  id: ListItemId(id),
  name: name,
  quantity: quantity,
  detail: detail,
  checked: checked,
);

final _banana = _row('banana', 'Banana', quantity: Quantity(6));
final _bread = _row('bread', 'Pão francês', quantity: Quantity(10));

/// Lista de exemplo antes de riscar o primeiro produto: nomes curtos e longos, detalhe e quantidades.
final sampleListStateNotShopping = ListContentState([
  SectionUi('produce', 'Hortifrúti', [
    _banana,
    _row('tomato', 'Tomate'),
    _row('lettuce', 'Alface'),
  ]),
  SectionUi('bakery', 'Padaria', [_bread]),
  SectionUi('butcher', 'Açougue', [
    _row(
      'meat',
      'Carne moída',
      quantity: Quantity(0.5, QuantityUnit.kilogram),
      detail: 'de patinho',
    ),
  ]),
  SectionUi('grocery', 'Mercearia', [
    _row('rice', 'Arroz', quantity: Quantity(5, QuantityUnit.kilogram)),
    _row('coffee', 'Café'),
    _row(
      'milk',
      'Leite',
      quantity: Quantity(2, QuantityUnit.liter),
      detail: 'desnatado',
    ),
    _row(
      'crackers',
      'Biscoito de polvilho salgado da padaria da esquina',
      quantity: Quantity(3, QuantityUnit.package),
    ),
  ]),
]);

/// A mesma lista comprando: banana e pão riscados, em "Já peguei" no fim.
final sampleListState = ListContentState([
  for (final section in sampleListStateNotShopping.sections)
    if (section.rows.where((row) => row != _banana && row != _bread).isNotEmpty)
      SectionUi(
        section.id,
        section.name,
        section.rows.where((row) => row != _banana && row != _bread).toList(),
      ),
  SectionUi.bought([
    ListRowUi(
      id: _banana.id,
      name: _banana.name,
      quantity: _banana.quantity,
      checked: true,
    ),
    ListRowUi(
      id: _bread.id,
      name: _bread.name,
      quantity: _bread.quantity,
      checked: true,
    ),
  ]),
]);
