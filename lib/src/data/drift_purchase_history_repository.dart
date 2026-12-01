import 'package:drift/drift.dart';
import 'package:lista_de_compras/src/data/database/app_database.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/purchase.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';

/// Histórico de compras no banco local (plano §4.3), gravado pelo `finishShopping` da lista.
class DriftPurchaseHistoryRepository implements PurchaseHistoryRepository {
  DriftPurchaseHistoryRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<List<Purchase>> observePurchases({DateTime? since}) {
    final query = _database.select(_database.purchases).join([
      leftOuterJoin(
        _database.purchasedItems,
        _database.purchasedItems.purchaseId.equalsExp(_database.purchases.id),
      ),
    ]);
    if (since != null) {
      query.where(
        _database.purchases.date.isBiggerOrEqualValue(
          since.millisecondsSinceEpoch,
        ),
      );
    }
    query.orderBy([
      OrderingTerm.desc(_database.purchases.date),
      OrderingTerm.asc(_database.purchases.id),
      OrderingTerm.asc(_database.purchasedItems.position),
    ]);
    return query.watch().map((rows) {
      final purchases = <String, PurchaseRow>{};
      final items = <String, List<PurchasedItemRow>>{};
      for (final row in rows) {
        final purchase = row.readTable(_database.purchases);
        purchases.putIfAbsent(purchase.id, () => purchase);
        final item = row.readTableOrNull(_database.purchasedItems);
        final list = items.putIfAbsent(purchase.id, () => []);
        if (item != null) list.add(item);
      }
      return [
        for (final purchase in purchases.values)
          Purchase(
            id: PurchaseId(purchase.id),
            date: purchase.date,
            items: [
              for (final item in items[purchase.id]!)
                PurchasedItem(
                  productId: item.productId,
                  name: item.name,
                  quantity:
                      item.quantityAmount != null && item.quantityUnit != null
                      ? Quantity(item.quantityAmount!, item.quantityUnit!)
                      : null,
                ),
            ],
          ),
      ];
    });
  }

  @override
  Stream<bool> observeHasPurchasesBefore(DateTime before) => _database
      .customSelect(
        'SELECT EXISTS(SELECT 1 FROM purchase WHERE date < ?1) AS found',
        variables: [Variable.withInt(before.millisecondsSinceEpoch)],
        readsFrom: {_database.purchases},
      )
      .watchSingle()
      .map((row) => row.read<int>('found') == 1);
}
