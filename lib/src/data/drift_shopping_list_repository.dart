import 'package:drift/drift.dart';
import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/core/clock.dart';
import 'package:lista_de_compras/src/data/database/app_database.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/domain/list_section.dart';
import 'package:lista_de_compras/src/domain/purchase.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';

/// Lista de compras no banco local (plano §4.3). A ordem dentro da seção vem de quando o item entrou
/// na lista (`added_at`), que só muda ao tirar e pôr de novo.
class DriftShoppingListRepository implements ShoppingListRepository {
  DriftShoppingListRepository(this._database, this._index, this._clock);

  final AppDatabase _database;
  final CatalogIndex _index;
  final Clock _clock;

  @override
  Stream<List<ListSection>> observeSections() {
    final query = _database.select(_database.listItems)
      ..orderBy([
        (t) => OrderingTerm.asc(t.addedAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.watch().map(
      (rows) => _groupBySection(rows.map(_toDomain).toList()),
    );
  }

  @override
  Future<void> add(ListItem item) async {
    await _database
        .into(_database.listItems)
        .insert(
          _toCompanion(item, _clock.now()),
          mode: InsertMode.insertOrReplace,
        );
  }

  @override
  Future<ListItem?> update(ListItem item) => _database.transaction(() async {
    final previous = await _byId(item.id.value);
    if (previous == null) return null;
    await (_database.update(
      _database.listItems,
    )..where((t) => t.id.equals(item.id.value))).write(
      ListItemsCompanion(
        name: Value(item.name),
        productId: Value(item.productId),
        sectionId: Value(item.sectionId),
        quantityAmount: Value(item.quantity?.amount),
        quantityUnit: Value(item.quantity?.unit),
        detail: Value(item.detail),
        checked: Value(item.checked),
      ),
    );
    return _toDomain(previous);
  });

  @override
  Future<ListItem?> setChecked(ListItemId id, {required bool checked}) =>
      _database.transaction(() async {
        final previous = await _byId(id.value);
        if (previous == null || previous.checked == checked) return null;
        await (_database.update(_database.listItems)
              ..where((t) => t.id.equals(id.value)))
            .write(ListItemsCompanion(checked: Value(checked)));
        return _toDomain(previous);
      });

  @override
  Future<RemovedItems> remove(ListItemId id) => _database.transaction(() async {
    final row = await _byId(id.value);
    if (row == null) return RemovedItems.none;
    await (_database.delete(
      _database.listItems,
    )..where((t) => t.id.equals(id.value))).go();
    return _removedItemsOf([row]);
  });

  @override
  Future<RemovedItems> clear() => _database.transaction(() async {
    final rows = await _all();
    await _database.delete(_database.listItems).go();
    return _removedItemsOf(rows);
  });

  @override
  Future<void> restore(RemovedItems removed) async {
    if (removed.isEmpty) return;
    await _database.batch((batch) {
      batch.insertAll(_database.listItems, [
        for (final entry in removed.entries)
          _toCompanion(entry.item, entry.addedAt),
      ], mode: InsertMode.insertOrReplace);
    });
  }

  @override
  Future<FinishedShopping?> finishShopping() => _database.transaction(() async {
    final rows = await _all();
    final checked = rows.where((row) => row.checked).toList();
    final unchecked = rows.where((row) => !row.checked).toList();
    if (checked.isEmpty) return null;
    final purchase = Purchase.create(
      date: _clock.now(),
      items: checked.map(_toDomain).toList(),
    );
    await _database
        .into(_database.purchases)
        .insert(
          PurchasesCompanion.insert(id: purchase.id.value, date: purchase.date),
        );
    await _database.batch((batch) {
      batch.insertAll(_database.purchasedItems, [
        for (final (position, item) in purchase.items.indexed)
          PurchasedItemsCompanion.insert(
            purchaseId: purchase.id.value,
            position: position,
            productId: Value(item.productId),
            name: item.name,
            quantityAmount: Value(item.quantity?.amount),
            quantityUnit: Value(item.quantity?.unit),
          ),
      ]);
    });
    await (_database.delete(
      _database.listItems,
    )..where((t) => t.checked.equals(true))).go();
    return FinishedShopping(
      purchase,
      _removedItemsOf(checked),
      unchecked.length,
    );
  });

  @override
  Future<void> undoFinishShopping(FinishedShopping finished) =>
      _database.transaction(() async {
        await (_database.delete(
          _database.purchases,
        )..where((t) => t.id.equals(finished.purchase.id.value))).go();
        await restore(finished.removed);
      });

  Future<ListItemRow?> _byId(String id) => (_database.select(
    _database.listItems,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<ListItemRow>> _all() =>
      (_database.select(_database.listItems)..orderBy([
            (t) => OrderingTerm.asc(t.addedAt),
            (t) => OrderingTerm.asc(t.id),
          ]))
          .get();

  /// Agrupa na ordem das seções do catálogo; seção que o catálogo não tem vai para "Outros".
  List<ListSection> _groupBySection(List<ListItem> items) {
    final sections = _index.catalog.sections;
    final knownIds = sections.map((section) => section.id).toSet();
    final itemsBySection = <String, List<ListItem>>{};
    for (final item in items) {
      final sectionId = knownIds.contains(item.sectionId)
          ? item.sectionId
          : CatalogSection.otherId;
      itemsBySection.putIfAbsent(sectionId, () => []).add(item);
    }
    return [
      for (final section in sections)
        if (itemsBySection[section.id] case final sectionItems?)
          ListSection(section, sectionItems),
    ];
  }

  RemovedItems _removedItemsOf(List<ListItemRow> rows) => RemovedItems([
    for (final row in rows) RemovedEntry(_toDomain(row), row.addedAt),
  ]);
}

ListItem _toDomain(ListItemRow row) => ListItem(
  id: ListItemId(row.id),
  name: row.name,
  productId: row.productId,
  sectionId: row.sectionId,
  quantity: _quantityOf(row.quantityAmount, row.quantityUnit),
  detail: row.detail,
  checked: row.checked,
);

ListItemsCompanion _toCompanion(ListItem item, DateTime addedAt) =>
    ListItemsCompanion.insert(
      id: item.id.value,
      name: item.name,
      productId: Value(item.productId),
      sectionId: item.sectionId,
      quantityAmount: Value(item.quantity?.amount),
      quantityUnit: Value(item.quantity?.unit),
      detail: Value(item.detail),
      checked: item.checked,
      addedAt: addedAt,
    );

Quantity? _quantityOf(double? amount, QuantityUnit? unit) =>
    amount != null && unit != null ? Quantity(amount, unit) : null;
