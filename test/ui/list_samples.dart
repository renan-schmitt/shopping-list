import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';

ListRowUi _row(
  String id,
  String name,
  CatalogIcon icon, {
  Quantity? quantity,
  String? detail,
  bool checked = false,
}) => ListRowUi(
  id: ListItemId(id),
  name: name,
  icon: icon,
  quantity: quantity,
  detail: detail,
  checked: checked,
);

final _banana = _row(
  'banana',
  'Banana',
  const FluentIcon('Banana'),
  quantity: Quantity(6),
);
final _bread = _row(
  'bread',
  'Pão francês',
  const FluentIcon('Baguette bread'),
  quantity: Quantity(10),
);

/// Lista de exemplo antes de riscar o primeiro produto: nomes curtos e longos, detalhe e quantidades.
final sampleListStateNotShopping = ListContentState([
  SectionUi('produce', 'Hortifrúti', [
    _banana,
    _row('tomato', 'Tomate', const FluentIcon('Tomato')),
    _row('lettuce', 'Alface', const FluentIcon('Leafy green')),
  ]),
  SectionUi('bakery', 'Padaria', [_bread]),
  SectionUi('butcher', 'Açougue', [
    _row(
      'meat',
      'Carne moída',
      const FluentIcon('Cut of meat'),
      quantity: Quantity(0.5, QuantityUnit.kilogram),
      detail: 'de patinho',
    ),
  ]),
  SectionUi('grocery', 'Mercearia', [
    _row(
      'rice',
      'Arroz',
      const OwnIcon('rice_package'),
      quantity: Quantity(5, QuantityUnit.kilogram),
    ),
    _row('coffee', 'Café', const OwnIcon('coffee_package')),
    _row(
      'milk',
      'Leite',
      const OwnIcon('milk_carton'),
      quantity: Quantity(2, QuantityUnit.liter),
      detail: 'desnatado',
    ),
    _row(
      'crackers',
      'Biscoito de polvilho salgado da padaria da esquina',
      const FluentIcon('Rice cracker'),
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
      icon: _banana.icon,
      quantity: _banana.quantity,
      checked: true,
    ),
    ListRowUi(
      id: _bread.id,
      name: _bread.name,
      icon: _bread.icon,
      quantity: _bread.quantity,
      checked: true,
    ),
  ]),
]);
