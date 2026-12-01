import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/catalog/embedded_catalog.g.dart';
import 'package:lista_de_compras/src/domain/calendar.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/purchase.dart';
import 'package:lista_de_compras/src/prediction/purchase_pattern.dart';

/// O ritmo de compra de cada produto (#62) e quando ele está faltando (#63).
void main() {
  final index = CatalogIndex(embeddedCatalog);
  const zone = UtcDayZone();

  Purchase buy(int day, List<String> ids) => Purchase(
    id: PurchaseId.random(),
    date: DateTime.utc(2026, 10, day, 12),
    items: [
      for (final id in ids)
        PurchasedItem(productId: id, name: id, quantity: null),
    ],
  );

  List<PurchasePattern> patterns(List<Purchase> purchases) =>
      purchasePatterns(purchases, index, zone);

  test('precisa de pelo menos três compras em dias diferentes', () {
    expect(
      patterns([
        buy(1, ['coffee']),
        buy(11, ['coffee']),
      ]),
      isEmpty,
    );
    expect(
      patterns([
        buy(1, ['coffee']),
        buy(1, ['coffee']),
        buy(11, ['coffee']),
      ]),
      isEmpty,
    );
    expect(
      patterns([
        buy(1, ['coffee']),
        buy(11, ['coffee']),
        buy(21, ['coffee']),
      ]),
      hasLength(1),
    );
  });

  test('o intervalo é a mediana dos últimos intervalos', () {
    final found = patterns([
      buy(1, ['coffee']),
      buy(11, ['coffee']),
      buy(21, ['coffee']),
      buy(23, ['coffee']),
    ]).single;
    expect(found.intervalDays, 10);
    expect(found.lastPurchase, const LocalDate(2026, 10, 23));
  });

  test('pão de todo dia não é sugerido', () {
    expect(
      patterns([
        buy(1, ['milk']),
        buy(2, ['milk']),
        buy(3, ['milk']),
        buy(4, ['milk']),
      ]),
      isEmpty,
    );
  });

  test(
    'está faltando depois de 1,2 × o intervalo e para de sugerir depois de 3 ×',
    () {
      final pattern = patterns([
        buy(1, ['coffee']),
        buy(11, ['coffee']),
        buy(21, ['coffee']),
      ]).single;
      expect(
        pattern.isOverdue(const LocalDate(2026, 11, 2)),
        isFalse,
      ); // 12 dias: ainda é o limite
      expect(
        pattern.isOverdue(const LocalDate(2026, 11, 3)),
        isTrue,
      ); // 13 dias
      expect(
        pattern.isOverdue(const LocalDate(2026, 11, 25)),
        isFalse,
      ); // 35 dias: deixou de usar
      expect(pattern.isActive(const LocalDate(2026, 11, 25)), isFalse);
    },
  );

  test('o "Não" esconde o produto por mais um intervalo', () {
    final pattern = patterns([
      buy(1, ['coffee']),
      buy(11, ['coffee']),
      buy(21, ['coffee']),
    ]).single;
    const today = LocalDate(2026, 11, 3);
    expect(pattern.isOverdue(today, const LocalDate(2026, 11, 1)), isFalse);
    expect(
      pattern.isOverdue(
        const LocalDate(2026, 11, 12),
        const LocalDate(2026, 11, 1),
      ),
      isTrue,
    );
    // Um "Não" de antes da última compra não vale mais.
    expect(pattern.isOverdue(today, const LocalDate(2026, 10, 15)), isTrue);
  });

  test('nomes do mesmo produto se juntam', () {
    final purchases = [
      for (final (day, name) in [
        (1, 'aipim'),
        (11, 'mandioca'),
        (21, 'macaxeira'),
      ])
        Purchase(
          id: PurchaseId.random(),
          date: DateTime.utc(2026, 10, day, 12),
          items: [
            PurchasedItem(productId: 'cassava', name: name, quantity: null),
          ],
        ),
    ];
    final found = patterns(purchases).single;
    expect(found.productId, 'cassava');
    expect(found.name, 'macaxeira');
  });
}
