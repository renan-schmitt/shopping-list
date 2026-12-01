import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';

part 'app_database.g.dart';

/// Datas em milissegundos desde 1970 (UTC), como no banco do app Kotlin.
class EpochMillisConverter extends TypeConverter<DateTime, int> {
  const EpochMillisConverter();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.millisecondsSinceEpoch;
}

/// A unidade da quantidade grava o nome (não a posição).
class QuantityUnitConverter extends TypeConverter<QuantityUnit, String> {
  const QuantityUnitConverter();

  @override
  QuantityUnit fromSql(String fromDb) => QuantityUnit.values.byName(fromDb);

  @override
  String toSql(QuantityUnit value) => value.name;
}

/// Item da lista de compras.
///
/// A quantidade fica em duas colunas, as duas nulas quando a pessoa não informou. [addedAt] dá a
/// ordem dentro da seção: o item que volta com o "Desfazer" mantém a data e volta para o lugar.
@DataClassName('ListItemRow')
class ListItems extends Table {
  @override
  String get tableName => 'list_item';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get productId => text().nullable().named('product_id')();
  TextColumn get sectionId => text().named('section_id')();
  RealColumn get quantityAmount => real().nullable().named('quantity_amount')();
  TextColumn get quantityUnit => text()
      .map(const QuantityUnitConverter())
      .nullable()
      .named('quantity_unit')();
  TextColumn get detail => text().nullable()();
  BoolColumn get checked => boolean()();
  IntColumn get addedAt =>
      integer().map(const EpochMillisConverter()).named('added_at')();

  @override
  Set<Column> get primaryKey => {id};
}

/// Compra do histórico, gravada a cada "Terminei".
@DataClassName('PurchaseRow')
class Purchases extends Table {
  @override
  String get tableName => 'purchase';

  TextColumn get id => text()();
  IntColumn get date => integer().map(const EpochMillisConverter())();

  @override
  Set<Column> get primaryKey => {id};
}

/// Produto de uma compra. Sai junto com a compra (`CASCADE`); `position` guarda a ordem dos itens.
/// O índice em `product_id` serve à previsão, que busca as compras de cada produto.
@DataClassName('PurchasedItemRow')
@TableIndex(name: 'index_purchased_item_purchase_id', columns: {#purchaseId})
@TableIndex(name: 'index_purchased_item_product_id', columns: {#productId})
class PurchasedItems extends Table {
  @override
  String get tableName => 'purchased_item';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get purchaseId => text()
      .named('purchase_id')
      .references(Purchases, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get productId => text().nullable().named('product_id')();
  TextColumn get name => text()();
  RealColumn get quantityAmount => real().nullable().named('quantity_amount')();
  TextColumn get quantityUnit => text()
      .map(const QuantityUnitConverter())
      .nullable()
      .named('quantity_unit')();
}

/// Termo que a pessoa usa para um produto do catálogo (ex.: `cassava` → "aipim").
@DataClassName('PreferredTermRow')
class PreferredTerms extends Table {
  @override
  String get tableName => 'preferred_term';

  TextColumn get productId => text().named('product_id')();
  TextColumn get term => text()();

  @override
  Set<Column> get primaryKey => {productId};
}

/// Seção que a pessoa escolheu para um produto (plano §1.4).
@DataClassName('SectionChoiceRow')
class SectionChoices extends Table {
  @override
  String get tableName => 'section_choice';

  TextColumn get productKey => text().named('product_key')();
  TextColumn get sectionId => text().named('section_id')();

  @override
  Set<Column> get primaryKey => {productKey};
}

/// "Não" que a pessoa respondeu ao "Está faltando?" (plano §3.4, #64), o último de cada produto.
@DataClassName('SuggestionDismissalRow')
class SuggestionDismissals extends Table {
  @override
  String get tableName => 'suggestion_dismissal';

  TextColumn get productKey => text().named('product_key')();
  IntColumn get dismissedAt =>
      integer().map(const EpochMillisConverter()).named('dismissed_at')();

  @override
  Set<Column> get primaryKey => {productKey};
}

/// Banco local do app (plano §4.3): lista, histórico e o que o app aprende. Fica só no celular.
///
/// Mudou alguma tabela? Suba [schemaVersion] e escreva a migração em [migration], com teste. Nunca
/// apagar os dados da pessoa para migrar.
@DriftDatabase(
  tables: [
    ListItems,
    Purchases,
    PurchasedItems,
    PreferredTerms,
    SectionChoices,
    SuggestionDismissals,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: databaseName,
              // Na pasta de arquivos do app: é onde o backup automático do Android procura (plano §1.8).
              native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
              ),
            ),
      );

  /// Nome do arquivo do banco (sem a extensão). Mudou? Atualize as regras de backup em `android/`.
  static const databaseName = 'shopping-list';

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
