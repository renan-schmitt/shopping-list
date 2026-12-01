import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/normalization/item_text_parser.dart';
import 'package:lista_de_compras/ui/add/add_models.dart';
import 'package:lista_de_compras/ui/edit/edit_view_model.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';

AddOptionUi option(String name, CatalogIcon icon, [Quantity? quantity]) =>
    AddOptionUi(
      item: ParsedItem(
        name: name,
        match: null,
        quantity: quantity,
        detail: null,
      ),
      name: name,
      quantity: quantity,
      icon: icon,
    );

const _milkIcon = FluentIcon('Glass of milk');
const _cart = FluentIcon('Shopping cart');
const _banana = FluentIcon('Banana');
const _cracker = FluentIcon('Rice cracker');

/// "2 litros de lei" com produtos achados (nome longo, quantidade) e o aviso do último que entrou.
final sampleAddState = AddUiState(
  query: '2 litros de lei',
  found: [
    option('Leite', _milkIcon, Quantity(2, QuantityUnit.liter)),
    option('Leite desnatado', _milkIcon, Quantity(2, QuantityUnit.liter)),
    option(
      'Leite condensado de caixinha da marca preferida',
      _milkIcon,
      Quantity(2, QuantityUnit.liter),
    ),
  ],
  unknown: option('lei', _cart, Quantity(2, QuantityUnit.liter)),
  lastAdded: const AddedUi('Banana'),
);

const sampleAddAddedState = AddUiState(lastAdded: AddedUi('Leite'));

final sampleAdded = [
  ListRowUi(
    id: const ListItemId('milk'),
    name: 'Leite',
    detail: 'desnatado',
    quantity: Quantity(2, QuantityUnit.liter),
    icon: _milkIcon,
  ),
  ListRowUi(
    id: const ListItemId('banana'),
    name: 'Banana',
    quantity: Quantity(6),
    icon: _banana,
  ),
  const ListRowUi(
    id: ListItemId('crackers'),
    name: 'Biscoito de polvilho salgado da padaria da esquina',
    icon: _cracker,
  ),
];

final sampleAddRepeatedState = AddUiState(
  query: 'leite',
  repeated: RepeatedUi('leite', option('Leite', _milkIcon)),
);

const sampleAddVoiceNoticeState = AddUiState(voice: VoiceNotice());

const sampleAddListeningState = AddUiState(
  voice: VoiceListening(
    heard: ['arroz feijão e dois litros de leite', 'biscoito água e sal'],
    partial: 'meio quilo de carne',
  ),
);

final sampleAddReviewState = AddUiState(
  review: ReviewUi(
    items: [
      option('Leite desnatado', _milkIcon, Quantity(2, QuantityUnit.liter)),
      option('Banana', _banana, Quantity(6)),
      option('Biscoito de polvilho salgado da padaria da esquina', _cracker),
      option('Zabumbinha', _cart),
    ],
    alreadyOnList: const ['Arroz', 'Feijão'],
  ),
);

final sampleAddReviewEditingState = AddUiState(
  review: sampleAddReviewState.review!.copyWith(
    editing: () => ReviewEditing(
      3,
      EditEditing(
        name: 'Zabumbinha de goiabada',
        detail: '',
        quantity: Quantity(2),
        canDecrease: true,
        icon: _cart,
      ),
    ),
  ),
);
