import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/normalization/item_text_parser.dart';
import 'package:lista_de_compras/ui/add/add_models.dart';
import 'package:lista_de_compras/ui/edit/edit_view_model.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';

AddOptionUi option(String name, [Quantity? quantity]) => AddOptionUi(
  item: ParsedItem(name: name, match: null, quantity: quantity, detail: null),
  name: name,
  quantity: quantity,
);

/// "2 litros de lei" com produtos achados (nome longo, quantidade) e o aviso do último que entrou.
final sampleAddState = AddUiState(
  query: '2 litros de lei',
  found: [
    option('Leite', Quantity(2, QuantityUnit.liter)),
    option('Leite desnatado', Quantity(2, QuantityUnit.liter)),
    option(
      'Leite condensado de caixinha da marca preferida',
      Quantity(2, QuantityUnit.liter),
    ),
  ],
  unknown: option('lei', Quantity(2, QuantityUnit.liter)),
  lastAdded: const AddedUi('Banana'),
);

const sampleAddAddedState = AddUiState(lastAdded: AddedUi('Leite'));

final sampleAdded = [
  ListRowUi(
    id: const ListItemId('milk'),
    name: 'Leite',
    detail: 'desnatado',
    quantity: Quantity(2, QuantityUnit.liter),
  ),
  ListRowUi(
    id: const ListItemId('banana'),
    name: 'Banana',
    quantity: Quantity(6),
  ),
  const ListRowUi(
    id: ListItemId('crackers'),
    name: 'Biscoito de polvilho salgado da padaria da esquina',
  ),
];

final sampleAddRepeatedState = AddUiState(
  query: 'leite',
  repeated: RepeatedUi('leite', option('Leite')),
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
      option('Leite desnatado', Quantity(2, QuantityUnit.liter)),
      option('Banana', Quantity(6)),
      option('Biscoito de polvilho salgado da padaria da esquina'),
      option('Zabumbinha'),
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
      ),
    ),
  ),
);
