import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/catalog/embedded_catalog.g.dart';
import 'package:lista_de_compras/src/core/clock.dart';
import 'package:lista_de_compras/src/data/database/app_database.dart';
import 'package:lista_de_compras/src/data/drift_learned_repositories.dart';
import 'package:lista_de_compras/src/data/drift_purchase_history_repository.dart';
import 'package:lista_de_compras/src/data/drift_shopping_list_repository.dart';
import 'package:lista_de_compras/src/domain/list_actions.dart';
import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/domain/undo.dart';

class _StepClock implements Clock {
  DateTime _now = DateTime.utc(2026, 11, 20, 10);

  @override
  DateTime now() => _now = _now.add(const Duration(seconds: 1));
}

/// A lista no banco de verdade (SQLite em memória): entrar, riscar, "Terminei", jogar fora e "Desfazer".
void main() {
  late AppDatabase database;
  late DriftShoppingListRepository repository;
  late UndoStack undo;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftShoppingListRepository(
      database,
      CatalogIndex(embeddedCatalog),
      _StepClock(),
    );
    undo = UndoStack();
  });

  tearDown(() => database.close());

  ListItem item(
    String name, {
    String? productId,
    String section = 'pantry',
    Quantity? quantity,
  }) => ListItem.create(
    name: name,
    productId: productId,
    sectionId: section,
    quantity: quantity,
  );

  Future<List<String>> names() async =>
      (await repository.observeSections().first)
          .expand((section) => section.items)
          .map((it) => it.name)
          .toList();

  test(
    'agrupa por seção na ordem do mercado e mantém a ordem de entrada',
    () async {
      await repository.add(item('Arroz', productId: 'rice'));
      await repository.add(
        item('Banana', productId: 'banana', section: 'produce'),
      );
      await repository.add(item('Café', productId: 'coffee'));
      final sections = await repository.observeSections().first;
      expect(sections.map((section) => section.section.id), [
        'produce',
        'pantry',
      ]);
      expect(await names(), ['Banana', 'Arroz', 'Café']);
    },
  );

  test('riscar e desfazer', () async {
    final milk = item('Leite', quantity: Quantity(2, QuantityUnit.liter));
    await repository.add(milk);
    final setChecked = SetItemCheckedUseCase(repository, undo);
    expect(await setChecked(milk.id, checked: true), isTrue);
    expect(await setChecked(milk.id, checked: true), isFalse);
    expect(
      (await repository.observeSections().first).single.items.single.checked,
      isTrue,
    );
    await UndoLastActionUseCase(repository, undo)();
    expect(
      (await repository.observeSections().first).single.items.single.checked,
      isFalse,
    );
  });

  test(
    '"Terminei" grava a compra, tira os riscados e o "Desfazer" devolve tudo',
    () async {
      final rice = item(
        'Arroz',
        productId: 'rice',
        quantity: Quantity(5, QuantityUnit.kilogram),
      );
      final beans = item('Feijão', productId: 'beans');
      await repository.add(rice);
      await repository.add(beans);
      await SetItemCheckedUseCase(repository, undo)(rice.id, checked: true);

      final finished = await FinishShoppingUseCase(repository, undo)();
      expect(finished?.bought, 1);
      expect(finished?.remaining, 1);
      expect(await names(), ['Feijão']);
      final history = DriftPurchaseHistoryRepository(database);
      final purchases = await history.observePurchases().first;
      expect(purchases.single.items.single.name, 'Arroz');
      expect(
        purchases.single.items.single.quantity,
        Quantity(5, QuantityUnit.kilogram),
      );
      expect(
        await history.observeHasPurchasesBefore(DateTime.utc(2027)).first,
        isTrue,
      );
      expect(
        await history.observeHasPurchasesBefore(DateTime.utc(2020)).first,
        isFalse,
      );

      await UndoLastActionUseCase(repository, undo)();
      expect(await names(), ['Arroz', 'Feijão']);
      expect(await history.observePurchases().first, isEmpty);
    },
  );

  test('jogar a lista fora e desfazer devolve no mesmo lugar', () async {
    for (final name in ['Um', 'Dois', 'Três']) {
      await repository.add(item(name));
    }
    expect(await ClearListUseCase(repository, undo)(), isTrue);
    expect(await names(), isEmpty);
    expect(await ClearListUseCase(repository, undo)(), isFalse);
    await UndoLastActionUseCase(repository, undo)();
    expect(await names(), ['Um', 'Dois', 'Três']);
  });

  test('o que a pessoa aprende fica guardado', () async {
    final terms = DriftPreferredTermRepository(database);
    await terms.learn('french_bread', 'cacetinho');
    await terms.learn('french_bread', 'pão de sal');
    expect(await terms.preferredTerms(['french_bread', 'milk']), {
      'french_bread': 'pão de sal',
    });

    final sections = DriftSectionChoiceRepository(database);
    await sections.learn('sabao de coco', 'cleaning');
    expect(await sections.choices(), {'sabao de coco': 'cleaning'});

    final dismissals = DriftSuggestionDismissalRepository(database);
    final at = DateTime.utc(2026, 11, 25, 8);
    await dismissals.dismiss('coffee', at);
    expect(await dismissals.observeDismissals().first, {'coffee': at});
  });
}
