// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ListItemsTable extends ListItems
    with TableInfo<$ListItemsTable, ListItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityAmountMeta = const VerificationMeta(
    'quantityAmount',
  );
  @override
  late final GeneratedColumn<double> quantityAmount = GeneratedColumn<double>(
    'quantity_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<QuantityUnit?, String>
  quantityUnit = GeneratedColumn<String>(
    'quantity_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<QuantityUnit?>($ListItemsTable.$converterquantityUnitn);
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkedMeta = const VerificationMeta(
    'checked',
  );
  @override
  late final GeneratedColumn<bool> checked = GeneratedColumn<bool>(
    'checked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("checked" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> addedAt =
      GeneratedColumn<int>(
        'added_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ListItemsTable.$converteraddedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    productId,
    sectionId,
    quantityAmount,
    quantityUnit,
    detail,
    checked,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'list_item';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionIdMeta);
    }
    if (data.containsKey('quantity_amount')) {
      context.handle(
        _quantityAmountMeta,
        quantityAmount.isAcceptableOrUnknown(
          data['quantity_amount']!,
          _quantityAmountMeta,
        ),
      );
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('checked')) {
      context.handle(
        _checkedMeta,
        checked.isAcceptableOrUnknown(data['checked']!, _checkedMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ListItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      )!,
      quantityAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity_amount'],
      ),
      quantityUnit: $ListItemsTable.$converterquantityUnitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}quantity_unit'],
        ),
      ),
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
      checked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}checked'],
      )!,
      addedAt: $ListItemsTable.$converteraddedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}added_at'],
        )!,
      ),
    );
  }

  @override
  $ListItemsTable createAlias(String alias) {
    return $ListItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<QuantityUnit, String> $converterquantityUnit =
      const QuantityUnitConverter();
  static TypeConverter<QuantityUnit?, String?> $converterquantityUnitn =
      NullAwareTypeConverter.wrap($converterquantityUnit);
  static TypeConverter<DateTime, int> $converteraddedAt =
      const EpochMillisConverter();
}

class ListItemRow extends DataClass implements Insertable<ListItemRow> {
  final String id;
  final String name;
  final String? productId;
  final String sectionId;
  final double? quantityAmount;
  final QuantityUnit? quantityUnit;
  final String? detail;
  final bool checked;
  final DateTime addedAt;
  const ListItemRow({
    required this.id,
    required this.name,
    this.productId,
    required this.sectionId,
    this.quantityAmount,
    this.quantityUnit,
    this.detail,
    required this.checked,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    map['section_id'] = Variable<String>(sectionId);
    if (!nullToAbsent || quantityAmount != null) {
      map['quantity_amount'] = Variable<double>(quantityAmount);
    }
    if (!nullToAbsent || quantityUnit != null) {
      map['quantity_unit'] = Variable<String>(
        $ListItemsTable.$converterquantityUnitn.toSql(quantityUnit),
      );
    }
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    map['checked'] = Variable<bool>(checked);
    {
      map['added_at'] = Variable<int>(
        $ListItemsTable.$converteraddedAt.toSql(addedAt),
      );
    }
    return map;
  }

  ListItemsCompanion toCompanion(bool nullToAbsent) {
    return ListItemsCompanion(
      id: Value(id),
      name: Value(name),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      sectionId: Value(sectionId),
      quantityAmount: quantityAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityAmount),
      quantityUnit: quantityUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityUnit),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
      checked: Value(checked),
      addedAt: Value(addedAt),
    );
  }

  factory ListItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListItemRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      productId: serializer.fromJson<String?>(json['productId']),
      sectionId: serializer.fromJson<String>(json['sectionId']),
      quantityAmount: serializer.fromJson<double?>(json['quantityAmount']),
      quantityUnit: serializer.fromJson<QuantityUnit?>(json['quantityUnit']),
      detail: serializer.fromJson<String?>(json['detail']),
      checked: serializer.fromJson<bool>(json['checked']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'productId': serializer.toJson<String?>(productId),
      'sectionId': serializer.toJson<String>(sectionId),
      'quantityAmount': serializer.toJson<double?>(quantityAmount),
      'quantityUnit': serializer.toJson<QuantityUnit?>(quantityUnit),
      'detail': serializer.toJson<String?>(detail),
      'checked': serializer.toJson<bool>(checked),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  ListItemRow copyWith({
    String? id,
    String? name,
    Value<String?> productId = const Value.absent(),
    String? sectionId,
    Value<double?> quantityAmount = const Value.absent(),
    Value<QuantityUnit?> quantityUnit = const Value.absent(),
    Value<String?> detail = const Value.absent(),
    bool? checked,
    DateTime? addedAt,
  }) => ListItemRow(
    id: id ?? this.id,
    name: name ?? this.name,
    productId: productId.present ? productId.value : this.productId,
    sectionId: sectionId ?? this.sectionId,
    quantityAmount: quantityAmount.present
        ? quantityAmount.value
        : this.quantityAmount,
    quantityUnit: quantityUnit.present ? quantityUnit.value : this.quantityUnit,
    detail: detail.present ? detail.value : this.detail,
    checked: checked ?? this.checked,
    addedAt: addedAt ?? this.addedAt,
  );
  ListItemRow copyWithCompanion(ListItemsCompanion data) {
    return ListItemRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      productId: data.productId.present ? data.productId.value : this.productId,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      quantityAmount: data.quantityAmount.present
          ? data.quantityAmount.value
          : this.quantityAmount,
      quantityUnit: data.quantityUnit.present
          ? data.quantityUnit.value
          : this.quantityUnit,
      detail: data.detail.present ? data.detail.value : this.detail,
      checked: data.checked.present ? data.checked.value : this.checked,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListItemRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('productId: $productId, ')
          ..write('sectionId: $sectionId, ')
          ..write('quantityAmount: $quantityAmount, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('detail: $detail, ')
          ..write('checked: $checked, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    productId,
    sectionId,
    quantityAmount,
    quantityUnit,
    detail,
    checked,
    addedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListItemRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.productId == this.productId &&
          other.sectionId == this.sectionId &&
          other.quantityAmount == this.quantityAmount &&
          other.quantityUnit == this.quantityUnit &&
          other.detail == this.detail &&
          other.checked == this.checked &&
          other.addedAt == this.addedAt);
}

class ListItemsCompanion extends UpdateCompanion<ListItemRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> productId;
  final Value<String> sectionId;
  final Value<double?> quantityAmount;
  final Value<QuantityUnit?> quantityUnit;
  final Value<String?> detail;
  final Value<bool> checked;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const ListItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.productId = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.quantityAmount = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.detail = const Value.absent(),
    this.checked = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ListItemsCompanion.insert({
    required String id,
    required String name,
    this.productId = const Value.absent(),
    required String sectionId,
    this.quantityAmount = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.detail = const Value.absent(),
    required bool checked,
    required DateTime addedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       sectionId = Value(sectionId),
       checked = Value(checked),
       addedAt = Value(addedAt);
  static Insertable<ListItemRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? productId,
    Expression<String>? sectionId,
    Expression<double>? quantityAmount,
    Expression<String>? quantityUnit,
    Expression<String>? detail,
    Expression<bool>? checked,
    Expression<int>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (productId != null) 'product_id': productId,
      if (sectionId != null) 'section_id': sectionId,
      if (quantityAmount != null) 'quantity_amount': quantityAmount,
      if (quantityUnit != null) 'quantity_unit': quantityUnit,
      if (detail != null) 'detail': detail,
      if (checked != null) 'checked': checked,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ListItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? productId,
    Value<String>? sectionId,
    Value<double?>? quantityAmount,
    Value<QuantityUnit?>? quantityUnit,
    Value<String?>? detail,
    Value<bool>? checked,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return ListItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      productId: productId ?? this.productId,
      sectionId: sectionId ?? this.sectionId,
      quantityAmount: quantityAmount ?? this.quantityAmount,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      detail: detail ?? this.detail,
      checked: checked ?? this.checked,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (quantityAmount.present) {
      map['quantity_amount'] = Variable<double>(quantityAmount.value);
    }
    if (quantityUnit.present) {
      map['quantity_unit'] = Variable<String>(
        $ListItemsTable.$converterquantityUnitn.toSql(quantityUnit.value),
      );
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (checked.present) {
      map['checked'] = Variable<bool>(checked.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(
        $ListItemsTable.$converteraddedAt.toSql(addedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('productId: $productId, ')
          ..write('sectionId: $sectionId, ')
          ..write('quantityAmount: $quantityAmount, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('detail: $detail, ')
          ..write('checked: $checked, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PurchasesTable extends Purchases
    with TableInfo<$PurchasesTable, PurchaseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PurchasesTable.$converterdate);
  @override
  List<GeneratedColumn> get $columns => [id, date];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchase';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchaseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchaseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: $PurchasesTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
    );
  }

  @override
  $PurchasesTable createAlias(String alias) {
    return $PurchasesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdate =
      const EpochMillisConverter();
}

class PurchaseRow extends DataClass implements Insertable<PurchaseRow> {
  final String id;
  final DateTime date;
  const PurchaseRow({required this.id, required this.date});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['date'] = Variable<int>($PurchasesTable.$converterdate.toSql(date));
    }
    return map;
  }

  PurchasesCompanion toCompanion(bool nullToAbsent) {
    return PurchasesCompanion(id: Value(id), date: Value(date));
  }

  factory PurchaseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseRow(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  PurchaseRow copyWith({String? id, DateTime? date}) =>
      PurchaseRow(id: id ?? this.id, date: date ?? this.date);
  PurchaseRow copyWithCompanion(PurchasesCompanion data) {
    return PurchaseRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseRow(')
          ..write('id: $id, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseRow && other.id == this.id && other.date == this.date);
}

class PurchasesCompanion extends UpdateCompanion<PurchaseRow> {
  final Value<String> id;
  final Value<DateTime> date;
  final Value<int> rowid;
  const PurchasesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PurchasesCompanion.insert({
    required String id,
    required DateTime date,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date);
  static Insertable<PurchaseRow> custom({
    Expression<String>? id,
    Expression<int>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PurchasesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return PurchasesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(
        $PurchasesTable.$converterdate.toSql(date.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchasesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PurchasedItemsTable extends PurchasedItems
    with TableInfo<$PurchasedItemsTable, PurchasedItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchasedItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _purchaseIdMeta = const VerificationMeta(
    'purchaseId',
  );
  @override
  late final GeneratedColumn<String> purchaseId = GeneratedColumn<String>(
    'purchase_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES purchase (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityAmountMeta = const VerificationMeta(
    'quantityAmount',
  );
  @override
  late final GeneratedColumn<double> quantityAmount = GeneratedColumn<double>(
    'quantity_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<QuantityUnit?, String>
  quantityUnit = GeneratedColumn<String>(
    'quantity_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<QuantityUnit?>($PurchasedItemsTable.$converterquantityUnitn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    purchaseId,
    position,
    productId,
    name,
    quantityAmount,
    quantityUnit,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchased_item';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchasedItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('purchase_id')) {
      context.handle(
        _purchaseIdMeta,
        purchaseId.isAcceptableOrUnknown(data['purchase_id']!, _purchaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_purchaseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('quantity_amount')) {
      context.handle(
        _quantityAmountMeta,
        quantityAmount.isAcceptableOrUnknown(
          data['quantity_amount']!,
          _quantityAmountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchasedItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchasedItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      purchaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantityAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity_amount'],
      ),
      quantityUnit: $PurchasedItemsTable.$converterquantityUnitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}quantity_unit'],
        ),
      ),
    );
  }

  @override
  $PurchasedItemsTable createAlias(String alias) {
    return $PurchasedItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<QuantityUnit, String> $converterquantityUnit =
      const QuantityUnitConverter();
  static TypeConverter<QuantityUnit?, String?> $converterquantityUnitn =
      NullAwareTypeConverter.wrap($converterquantityUnit);
}

class PurchasedItemRow extends DataClass
    implements Insertable<PurchasedItemRow> {
  final int id;
  final String purchaseId;
  final int position;
  final String? productId;
  final String name;
  final double? quantityAmount;
  final QuantityUnit? quantityUnit;
  const PurchasedItemRow({
    required this.id,
    required this.purchaseId,
    required this.position,
    this.productId,
    required this.name,
    this.quantityAmount,
    this.quantityUnit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['purchase_id'] = Variable<String>(purchaseId);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || quantityAmount != null) {
      map['quantity_amount'] = Variable<double>(quantityAmount);
    }
    if (!nullToAbsent || quantityUnit != null) {
      map['quantity_unit'] = Variable<String>(
        $PurchasedItemsTable.$converterquantityUnitn.toSql(quantityUnit),
      );
    }
    return map;
  }

  PurchasedItemsCompanion toCompanion(bool nullToAbsent) {
    return PurchasedItemsCompanion(
      id: Value(id),
      purchaseId: Value(purchaseId),
      position: Value(position),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      name: Value(name),
      quantityAmount: quantityAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityAmount),
      quantityUnit: quantityUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityUnit),
    );
  }

  factory PurchasedItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchasedItemRow(
      id: serializer.fromJson<int>(json['id']),
      purchaseId: serializer.fromJson<String>(json['purchaseId']),
      position: serializer.fromJson<int>(json['position']),
      productId: serializer.fromJson<String?>(json['productId']),
      name: serializer.fromJson<String>(json['name']),
      quantityAmount: serializer.fromJson<double?>(json['quantityAmount']),
      quantityUnit: serializer.fromJson<QuantityUnit?>(json['quantityUnit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'purchaseId': serializer.toJson<String>(purchaseId),
      'position': serializer.toJson<int>(position),
      'productId': serializer.toJson<String?>(productId),
      'name': serializer.toJson<String>(name),
      'quantityAmount': serializer.toJson<double?>(quantityAmount),
      'quantityUnit': serializer.toJson<QuantityUnit?>(quantityUnit),
    };
  }

  PurchasedItemRow copyWith({
    int? id,
    String? purchaseId,
    int? position,
    Value<String?> productId = const Value.absent(),
    String? name,
    Value<double?> quantityAmount = const Value.absent(),
    Value<QuantityUnit?> quantityUnit = const Value.absent(),
  }) => PurchasedItemRow(
    id: id ?? this.id,
    purchaseId: purchaseId ?? this.purchaseId,
    position: position ?? this.position,
    productId: productId.present ? productId.value : this.productId,
    name: name ?? this.name,
    quantityAmount: quantityAmount.present
        ? quantityAmount.value
        : this.quantityAmount,
    quantityUnit: quantityUnit.present ? quantityUnit.value : this.quantityUnit,
  );
  PurchasedItemRow copyWithCompanion(PurchasedItemsCompanion data) {
    return PurchasedItemRow(
      id: data.id.present ? data.id.value : this.id,
      purchaseId: data.purchaseId.present
          ? data.purchaseId.value
          : this.purchaseId,
      position: data.position.present ? data.position.value : this.position,
      productId: data.productId.present ? data.productId.value : this.productId,
      name: data.name.present ? data.name.value : this.name,
      quantityAmount: data.quantityAmount.present
          ? data.quantityAmount.value
          : this.quantityAmount,
      quantityUnit: data.quantityUnit.present
          ? data.quantityUnit.value
          : this.quantityUnit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchasedItemRow(')
          ..write('id: $id, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('position: $position, ')
          ..write('productId: $productId, ')
          ..write('name: $name, ')
          ..write('quantityAmount: $quantityAmount, ')
          ..write('quantityUnit: $quantityUnit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    purchaseId,
    position,
    productId,
    name,
    quantityAmount,
    quantityUnit,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchasedItemRow &&
          other.id == this.id &&
          other.purchaseId == this.purchaseId &&
          other.position == this.position &&
          other.productId == this.productId &&
          other.name == this.name &&
          other.quantityAmount == this.quantityAmount &&
          other.quantityUnit == this.quantityUnit);
}

class PurchasedItemsCompanion extends UpdateCompanion<PurchasedItemRow> {
  final Value<int> id;
  final Value<String> purchaseId;
  final Value<int> position;
  final Value<String?> productId;
  final Value<String> name;
  final Value<double?> quantityAmount;
  final Value<QuantityUnit?> quantityUnit;
  const PurchasedItemsCompanion({
    this.id = const Value.absent(),
    this.purchaseId = const Value.absent(),
    this.position = const Value.absent(),
    this.productId = const Value.absent(),
    this.name = const Value.absent(),
    this.quantityAmount = const Value.absent(),
    this.quantityUnit = const Value.absent(),
  });
  PurchasedItemsCompanion.insert({
    this.id = const Value.absent(),
    required String purchaseId,
    required int position,
    this.productId = const Value.absent(),
    required String name,
    this.quantityAmount = const Value.absent(),
    this.quantityUnit = const Value.absent(),
  }) : purchaseId = Value(purchaseId),
       position = Value(position),
       name = Value(name);
  static Insertable<PurchasedItemRow> custom({
    Expression<int>? id,
    Expression<String>? purchaseId,
    Expression<int>? position,
    Expression<String>? productId,
    Expression<String>? name,
    Expression<double>? quantityAmount,
    Expression<String>? quantityUnit,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (purchaseId != null) 'purchase_id': purchaseId,
      if (position != null) 'position': position,
      if (productId != null) 'product_id': productId,
      if (name != null) 'name': name,
      if (quantityAmount != null) 'quantity_amount': quantityAmount,
      if (quantityUnit != null) 'quantity_unit': quantityUnit,
    });
  }

  PurchasedItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? purchaseId,
    Value<int>? position,
    Value<String?>? productId,
    Value<String>? name,
    Value<double?>? quantityAmount,
    Value<QuantityUnit?>? quantityUnit,
  }) {
    return PurchasedItemsCompanion(
      id: id ?? this.id,
      purchaseId: purchaseId ?? this.purchaseId,
      position: position ?? this.position,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      quantityAmount: quantityAmount ?? this.quantityAmount,
      quantityUnit: quantityUnit ?? this.quantityUnit,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (purchaseId.present) {
      map['purchase_id'] = Variable<String>(purchaseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantityAmount.present) {
      map['quantity_amount'] = Variable<double>(quantityAmount.value);
    }
    if (quantityUnit.present) {
      map['quantity_unit'] = Variable<String>(
        $PurchasedItemsTable.$converterquantityUnitn.toSql(quantityUnit.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchasedItemsCompanion(')
          ..write('id: $id, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('position: $position, ')
          ..write('productId: $productId, ')
          ..write('name: $name, ')
          ..write('quantityAmount: $quantityAmount, ')
          ..write('quantityUnit: $quantityUnit')
          ..write(')'))
        .toString();
  }
}

class $PreferredTermsTable extends PreferredTerms
    with TableInfo<$PreferredTermsTable, PreferredTermRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferredTermsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  @override
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
    'term',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [productId, term];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferred_term';
  @override
  VerificationContext validateIntegrity(
    Insertable<PreferredTermRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('term')) {
      context.handle(
        _termMeta,
        term.isAcceptableOrUnknown(data['term']!, _termMeta),
      );
    } else if (isInserting) {
      context.missing(_termMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {productId};
  @override
  PreferredTermRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PreferredTermRow(
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      term: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term'],
      )!,
    );
  }

  @override
  $PreferredTermsTable createAlias(String alias) {
    return $PreferredTermsTable(attachedDatabase, alias);
  }
}

class PreferredTermRow extends DataClass
    implements Insertable<PreferredTermRow> {
  final String productId;
  final String term;
  const PreferredTermRow({required this.productId, required this.term});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['product_id'] = Variable<String>(productId);
    map['term'] = Variable<String>(term);
    return map;
  }

  PreferredTermsCompanion toCompanion(bool nullToAbsent) {
    return PreferredTermsCompanion(
      productId: Value(productId),
      term: Value(term),
    );
  }

  factory PreferredTermRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PreferredTermRow(
      productId: serializer.fromJson<String>(json['productId']),
      term: serializer.fromJson<String>(json['term']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'productId': serializer.toJson<String>(productId),
      'term': serializer.toJson<String>(term),
    };
  }

  PreferredTermRow copyWith({String? productId, String? term}) =>
      PreferredTermRow(
        productId: productId ?? this.productId,
        term: term ?? this.term,
      );
  PreferredTermRow copyWithCompanion(PreferredTermsCompanion data) {
    return PreferredTermRow(
      productId: data.productId.present ? data.productId.value : this.productId,
      term: data.term.present ? data.term.value : this.term,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PreferredTermRow(')
          ..write('productId: $productId, ')
          ..write('term: $term')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(productId, term);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PreferredTermRow &&
          other.productId == this.productId &&
          other.term == this.term);
}

class PreferredTermsCompanion extends UpdateCompanion<PreferredTermRow> {
  final Value<String> productId;
  final Value<String> term;
  final Value<int> rowid;
  const PreferredTermsCompanion({
    this.productId = const Value.absent(),
    this.term = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferredTermsCompanion.insert({
    required String productId,
    required String term,
    this.rowid = const Value.absent(),
  }) : productId = Value(productId),
       term = Value(term);
  static Insertable<PreferredTermRow> custom({
    Expression<String>? productId,
    Expression<String>? term,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (productId != null) 'product_id': productId,
      if (term != null) 'term': term,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferredTermsCompanion copyWith({
    Value<String>? productId,
    Value<String>? term,
    Value<int>? rowid,
  }) {
    return PreferredTermsCompanion(
      productId: productId ?? this.productId,
      term: term ?? this.term,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferredTermsCompanion(')
          ..write('productId: $productId, ')
          ..write('term: $term, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SectionChoicesTable extends SectionChoices
    with TableInfo<$SectionChoicesTable, SectionChoiceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SectionChoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _productKeyMeta = const VerificationMeta(
    'productKey',
  );
  @override
  late final GeneratedColumn<String> productKey = GeneratedColumn<String>(
    'product_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [productKey, sectionId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'section_choice';
  @override
  VerificationContext validateIntegrity(
    Insertable<SectionChoiceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('product_key')) {
      context.handle(
        _productKeyMeta,
        productKey.isAcceptableOrUnknown(data['product_key']!, _productKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_productKeyMeta);
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {productKey};
  @override
  SectionChoiceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SectionChoiceRow(
      productKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_key'],
      )!,
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      )!,
    );
  }

  @override
  $SectionChoicesTable createAlias(String alias) {
    return $SectionChoicesTable(attachedDatabase, alias);
  }
}

class SectionChoiceRow extends DataClass
    implements Insertable<SectionChoiceRow> {
  final String productKey;
  final String sectionId;
  const SectionChoiceRow({required this.productKey, required this.sectionId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['product_key'] = Variable<String>(productKey);
    map['section_id'] = Variable<String>(sectionId);
    return map;
  }

  SectionChoicesCompanion toCompanion(bool nullToAbsent) {
    return SectionChoicesCompanion(
      productKey: Value(productKey),
      sectionId: Value(sectionId),
    );
  }

  factory SectionChoiceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SectionChoiceRow(
      productKey: serializer.fromJson<String>(json['productKey']),
      sectionId: serializer.fromJson<String>(json['sectionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'productKey': serializer.toJson<String>(productKey),
      'sectionId': serializer.toJson<String>(sectionId),
    };
  }

  SectionChoiceRow copyWith({String? productKey, String? sectionId}) =>
      SectionChoiceRow(
        productKey: productKey ?? this.productKey,
        sectionId: sectionId ?? this.sectionId,
      );
  SectionChoiceRow copyWithCompanion(SectionChoicesCompanion data) {
    return SectionChoiceRow(
      productKey: data.productKey.present
          ? data.productKey.value
          : this.productKey,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SectionChoiceRow(')
          ..write('productKey: $productKey, ')
          ..write('sectionId: $sectionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(productKey, sectionId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SectionChoiceRow &&
          other.productKey == this.productKey &&
          other.sectionId == this.sectionId);
}

class SectionChoicesCompanion extends UpdateCompanion<SectionChoiceRow> {
  final Value<String> productKey;
  final Value<String> sectionId;
  final Value<int> rowid;
  const SectionChoicesCompanion({
    this.productKey = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SectionChoicesCompanion.insert({
    required String productKey,
    required String sectionId,
    this.rowid = const Value.absent(),
  }) : productKey = Value(productKey),
       sectionId = Value(sectionId);
  static Insertable<SectionChoiceRow> custom({
    Expression<String>? productKey,
    Expression<String>? sectionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (productKey != null) 'product_key': productKey,
      if (sectionId != null) 'section_id': sectionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SectionChoicesCompanion copyWith({
    Value<String>? productKey,
    Value<String>? sectionId,
    Value<int>? rowid,
  }) {
    return SectionChoicesCompanion(
      productKey: productKey ?? this.productKey,
      sectionId: sectionId ?? this.sectionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (productKey.present) {
      map['product_key'] = Variable<String>(productKey.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SectionChoicesCompanion(')
          ..write('productKey: $productKey, ')
          ..write('sectionId: $sectionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SuggestionDismissalsTable extends SuggestionDismissals
    with TableInfo<$SuggestionDismissalsTable, SuggestionDismissalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SuggestionDismissalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _productKeyMeta = const VerificationMeta(
    'productKey',
  );
  @override
  late final GeneratedColumn<String> productKey = GeneratedColumn<String>(
    'product_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dismissedAt =
      GeneratedColumn<int>(
        'dismissed_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $SuggestionDismissalsTable.$converterdismissedAt,
      );
  @override
  List<GeneratedColumn> get $columns => [productKey, dismissedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suggestion_dismissal';
  @override
  VerificationContext validateIntegrity(
    Insertable<SuggestionDismissalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('product_key')) {
      context.handle(
        _productKeyMeta,
        productKey.isAcceptableOrUnknown(data['product_key']!, _productKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_productKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {productKey};
  @override
  SuggestionDismissalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SuggestionDismissalRow(
      productKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_key'],
      )!,
      dismissedAt: $SuggestionDismissalsTable.$converterdismissedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dismissed_at'],
        )!,
      ),
    );
  }

  @override
  $SuggestionDismissalsTable createAlias(String alias) {
    return $SuggestionDismissalsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdismissedAt =
      const EpochMillisConverter();
}

class SuggestionDismissalRow extends DataClass
    implements Insertable<SuggestionDismissalRow> {
  final String productKey;
  final DateTime dismissedAt;
  const SuggestionDismissalRow({
    required this.productKey,
    required this.dismissedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['product_key'] = Variable<String>(productKey);
    {
      map['dismissed_at'] = Variable<int>(
        $SuggestionDismissalsTable.$converterdismissedAt.toSql(dismissedAt),
      );
    }
    return map;
  }

  SuggestionDismissalsCompanion toCompanion(bool nullToAbsent) {
    return SuggestionDismissalsCompanion(
      productKey: Value(productKey),
      dismissedAt: Value(dismissedAt),
    );
  }

  factory SuggestionDismissalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SuggestionDismissalRow(
      productKey: serializer.fromJson<String>(json['productKey']),
      dismissedAt: serializer.fromJson<DateTime>(json['dismissedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'productKey': serializer.toJson<String>(productKey),
      'dismissedAt': serializer.toJson<DateTime>(dismissedAt),
    };
  }

  SuggestionDismissalRow copyWith({
    String? productKey,
    DateTime? dismissedAt,
  }) => SuggestionDismissalRow(
    productKey: productKey ?? this.productKey,
    dismissedAt: dismissedAt ?? this.dismissedAt,
  );
  SuggestionDismissalRow copyWithCompanion(SuggestionDismissalsCompanion data) {
    return SuggestionDismissalRow(
      productKey: data.productKey.present
          ? data.productKey.value
          : this.productKey,
      dismissedAt: data.dismissedAt.present
          ? data.dismissedAt.value
          : this.dismissedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SuggestionDismissalRow(')
          ..write('productKey: $productKey, ')
          ..write('dismissedAt: $dismissedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(productKey, dismissedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SuggestionDismissalRow &&
          other.productKey == this.productKey &&
          other.dismissedAt == this.dismissedAt);
}

class SuggestionDismissalsCompanion
    extends UpdateCompanion<SuggestionDismissalRow> {
  final Value<String> productKey;
  final Value<DateTime> dismissedAt;
  final Value<int> rowid;
  const SuggestionDismissalsCompanion({
    this.productKey = const Value.absent(),
    this.dismissedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SuggestionDismissalsCompanion.insert({
    required String productKey,
    required DateTime dismissedAt,
    this.rowid = const Value.absent(),
  }) : productKey = Value(productKey),
       dismissedAt = Value(dismissedAt);
  static Insertable<SuggestionDismissalRow> custom({
    Expression<String>? productKey,
    Expression<int>? dismissedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (productKey != null) 'product_key': productKey,
      if (dismissedAt != null) 'dismissed_at': dismissedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SuggestionDismissalsCompanion copyWith({
    Value<String>? productKey,
    Value<DateTime>? dismissedAt,
    Value<int>? rowid,
  }) {
    return SuggestionDismissalsCompanion(
      productKey: productKey ?? this.productKey,
      dismissedAt: dismissedAt ?? this.dismissedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (productKey.present) {
      map['product_key'] = Variable<String>(productKey.value);
    }
    if (dismissedAt.present) {
      map['dismissed_at'] = Variable<int>(
        $SuggestionDismissalsTable.$converterdismissedAt.toSql(
          dismissedAt.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SuggestionDismissalsCompanion(')
          ..write('productKey: $productKey, ')
          ..write('dismissedAt: $dismissedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ListItemsTable listItems = $ListItemsTable(this);
  late final $PurchasesTable purchases = $PurchasesTable(this);
  late final $PurchasedItemsTable purchasedItems = $PurchasedItemsTable(this);
  late final $PreferredTermsTable preferredTerms = $PreferredTermsTable(this);
  late final $SectionChoicesTable sectionChoices = $SectionChoicesTable(this);
  late final $SuggestionDismissalsTable suggestionDismissals =
      $SuggestionDismissalsTable(this);
  late final Index indexPurchasedItemPurchaseId = Index(
    'index_purchased_item_purchase_id',
    'CREATE INDEX index_purchased_item_purchase_id ON purchased_item (purchase_id)',
  );
  late final Index indexPurchasedItemProductId = Index(
    'index_purchased_item_product_id',
    'CREATE INDEX index_purchased_item_product_id ON purchased_item (product_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    listItems,
    purchases,
    purchasedItems,
    preferredTerms,
    sectionChoices,
    suggestionDismissals,
    indexPurchasedItemPurchaseId,
    indexPurchasedItemProductId,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'purchase',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('purchased_item', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ListItemsTableCreateCompanionBuilder = ListItemsCompanion Function({
  required String id,
  required String name,
  Value<String?> productId,
  required String sectionId,
  Value<double?> quantityAmount,
  Value<QuantityUnit?> quantityUnit,
  Value<String?> detail,
  required bool checked,
  required DateTime addedAt,
  Value<int> rowid,
});
typedef $$ListItemsTableUpdateCompanionBuilder = ListItemsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> productId,
  Value<String> sectionId,
  Value<double?> quantityAmount,
  Value<QuantityUnit?> quantityUnit,
  Value<String?> detail,
  Value<bool> checked,
  Value<DateTime> addedAt,
  Value<int> rowid,
});

class $$ListItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ListItemsTable> {
  $$ListItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantityAmount => $composableBuilder(
    column: $table.quantityAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<QuantityUnit?, QuantityUnit, String>
  get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get addedAt =>
      $composableBuilder(
        column: $table.addedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$ListItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ListItemsTable> {
  $$ListItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantityAmount => $composableBuilder(
    column: $table.quantityAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ListItemsTable> {
  $$ListItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get sectionId =>
      $composableBuilder(column: $table.sectionId, builder: (column) => column);

  GeneratedColumn<double> get quantityAmount => $composableBuilder(
    column: $table.quantityAmount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<QuantityUnit?, String> get quantityUnit =>
      $composableBuilder(
        column: $table.quantityUnit,
        builder: (column) => column,
      );

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<bool> get checked =>
      $composableBuilder(column: $table.checked, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$ListItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ListItemsTable,
          ListItemRow,
          $$ListItemsTableFilterComposer,
          $$ListItemsTableOrderingComposer,
          $$ListItemsTableAnnotationComposer,
          $$ListItemsTableCreateCompanionBuilder,
          $$ListItemsTableUpdateCompanionBuilder,
          (
            ListItemRow,
            BaseReferences<_$AppDatabase, $ListItemsTable, ListItemRow>,
          ),
          ListItemRow,
          PrefetchHooks Function()
        > {
  $$ListItemsTableTableManager(_$AppDatabase db, $ListItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String> sectionId = const Value.absent(),
                Value<double?> quantityAmount = const Value.absent(),
                Value<QuantityUnit?> quantityUnit = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<bool> checked = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListItemsCompanion(
                id: id,
                name: name,
                productId: productId,
                sectionId: sectionId,
                quantityAmount: quantityAmount,
                quantityUnit: quantityUnit,
                detail: detail,
                checked: checked,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> productId = const Value.absent(),
                required String sectionId,
                Value<double?> quantityAmount = const Value.absent(),
                Value<QuantityUnit?> quantityUnit = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                required bool checked,
                required DateTime addedAt,
                Value<int> rowid = const Value.absent(),
              }) => ListItemsCompanion.insert(
                id: id,
                name: name,
                productId: productId,
                sectionId: sectionId,
                quantityAmount: quantityAmount,
                quantityUnit: quantityUnit,
                detail: detail,
                checked: checked,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListItemsTable, ListItemRow>(table),
                  BaseReferences<_$AppDatabase, $ListItemsTable, ListItemRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ListItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ListItemsTable,
      ListItemRow,
      $$ListItemsTableFilterComposer,
      $$ListItemsTableOrderingComposer,
      $$ListItemsTableAnnotationComposer,
      $$ListItemsTableCreateCompanionBuilder,
      $$ListItemsTableUpdateCompanionBuilder,
      (
        ListItemRow,
        BaseReferences<_$AppDatabase, $ListItemsTable, ListItemRow>,
      ),
      ListItemRow,
      PrefetchHooks Function()
    >;
typedef $$PurchasesTableCreateCompanionBuilder = PurchasesCompanion Function({
  required String id,
  required DateTime date,
  Value<int> rowid,
});
typedef $$PurchasesTableUpdateCompanionBuilder = PurchasesCompanion Function({
  Value<String> id,
  Value<DateTime> date,
  Value<int> rowid,
});

final class $$PurchasesTableReferences
    extends BaseReferences<_$AppDatabase, $PurchasesTable, PurchaseRow> {
  $$PurchasesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PurchasedItemsTable, List<PurchasedItemRow>>
  _purchasedItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.purchasedItems,
    aliasName: 'purchase__id__purchased_item__purchase_id',
  );

  $$PurchasedItemsTableProcessedTableManager get purchasedItemsRefs {
    final manager = $$PurchasedItemsTableTableManager(
      $_db,
      $_db.purchasedItems,
    ).filter((f) => f.purchaseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_purchasedItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PurchasesTableFilterComposer
    extends Composer<_$AppDatabase, $PurchasesTable> {
  $$PurchasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> purchasedItemsRefs(
    Expression<bool> Function($$PurchasedItemsTableFilterComposer f) f,
  ) {
    final $$PurchasedItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchasedItems,
      getReferencedColumn: (t) => t.purchaseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasedItemsTableFilterComposer(
            $db: $db,
            $table: $db.purchasedItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PurchasesTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchasesTable> {
  $$PurchasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PurchasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchasesTable> {
  $$PurchasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  Expression<T> purchasedItemsRefs<T extends Object>(
    Expression<T> Function($$PurchasedItemsTableAnnotationComposer a) f,
  ) {
    final $$PurchasedItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchasedItems,
      getReferencedColumn: (t) => t.purchaseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasedItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.purchasedItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PurchasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PurchasesTable,
          PurchaseRow,
          $$PurchasesTableFilterComposer,
          $$PurchasesTableOrderingComposer,
          $$PurchasesTableAnnotationComposer,
          $$PurchasesTableCreateCompanionBuilder,
          $$PurchasesTableUpdateCompanionBuilder,
          (PurchaseRow, $$PurchasesTableReferences),
          PurchaseRow,
          PrefetchHooks Function({bool purchasedItemsRefs})
        > {
  $$PurchasesTableTableManager(_$AppDatabase db, $PurchasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PurchasesCompanion(id: id, date: date, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required DateTime date,
            Value<int> rowid = const Value.absent(),
          }) => PurchasesCompanion.insert(id: id, date: date, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchasesTable, PurchaseRow>(table),
                  $$PurchasesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({purchasedItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (purchasedItemsRefs) db.purchasedItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (purchasedItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      PurchaseRow,
                      $PurchasesTable,
                      PurchasedItemRow,
                      $PurchasedItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PurchasesTableReferences
                          ._purchasedItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PurchasesTableReferences(
                            db,
                            table,
                            p0,
                          ).purchasedItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'purchase_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PurchasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PurchasesTable,
      PurchaseRow,
      $$PurchasesTableFilterComposer,
      $$PurchasesTableOrderingComposer,
      $$PurchasesTableAnnotationComposer,
      $$PurchasesTableCreateCompanionBuilder,
      $$PurchasesTableUpdateCompanionBuilder,
      (PurchaseRow, $$PurchasesTableReferences),
      PurchaseRow,
      PrefetchHooks Function({bool purchasedItemsRefs})
    >;
typedef $$PurchasedItemsTableCreateCompanionBuilder =
    PurchasedItemsCompanion Function({
      Value<int> id,
      required String purchaseId,
      required int position,
      Value<String?> productId,
      required String name,
      Value<double?> quantityAmount,
      Value<QuantityUnit?> quantityUnit,
    });
typedef $$PurchasedItemsTableUpdateCompanionBuilder =
    PurchasedItemsCompanion Function({
      Value<int> id,
      Value<String> purchaseId,
      Value<int> position,
      Value<String?> productId,
      Value<String> name,
      Value<double?> quantityAmount,
      Value<QuantityUnit?> quantityUnit,
    });

final class $$PurchasedItemsTableReferences
    extends
        BaseReferences<_$AppDatabase, $PurchasedItemsTable, PurchasedItemRow> {
  $$PurchasedItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PurchasesTable _purchaseIdTable(_$AppDatabase db) =>
      db.purchases.createAlias('purchased_item__purchase_id__purchase__id');

  $$PurchasesTableProcessedTableManager get purchaseId {
    final $_column = $_itemColumn<String>('purchase_id')!;

    final manager = $$PurchasesTableTableManager(
      $_db,
      $_db.purchases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_purchaseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PurchasedItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PurchasedItemsTable> {
  $$PurchasedItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantityAmount => $composableBuilder(
    column: $table.quantityAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<QuantityUnit?, QuantityUnit, String>
  get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$PurchasesTableFilterComposer get purchaseId {
    final $$PurchasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.purchases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableFilterComposer(
            $db: $db,
            $table: $db.purchases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchasedItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchasedItemsTable> {
  $$PurchasedItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantityAmount => $composableBuilder(
    column: $table.quantityAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnOrderings(column),
  );

  $$PurchasesTableOrderingComposer get purchaseId {
    final $$PurchasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.purchases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableOrderingComposer(
            $db: $db,
            $table: $db.purchases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchasedItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchasedItemsTable> {
  $$PurchasedItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get quantityAmount => $composableBuilder(
    column: $table.quantityAmount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<QuantityUnit?, String> get quantityUnit =>
      $composableBuilder(
        column: $table.quantityUnit,
        builder: (column) => column,
      );

  $$PurchasesTableAnnotationComposer get purchaseId {
    final $$PurchasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.purchases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableAnnotationComposer(
            $db: $db,
            $table: $db.purchases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchasedItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PurchasedItemsTable,
          PurchasedItemRow,
          $$PurchasedItemsTableFilterComposer,
          $$PurchasedItemsTableOrderingComposer,
          $$PurchasedItemsTableAnnotationComposer,
          $$PurchasedItemsTableCreateCompanionBuilder,
          $$PurchasedItemsTableUpdateCompanionBuilder,
          (PurchasedItemRow, $$PurchasedItemsTableReferences),
          PurchasedItemRow,
          PrefetchHooks Function({bool purchaseId})
        > {
  $$PurchasedItemsTableTableManager(
    _$AppDatabase db,
    $PurchasedItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchasedItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchasedItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchasedItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> purchaseId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> quantityAmount = const Value.absent(),
                Value<QuantityUnit?> quantityUnit = const Value.absent(),
              }) => PurchasedItemsCompanion(
                id: id,
                purchaseId: purchaseId,
                position: position,
                productId: productId,
                name: name,
                quantityAmount: quantityAmount,
                quantityUnit: quantityUnit,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String purchaseId,
                required int position,
                Value<String?> productId = const Value.absent(),
                required String name,
                Value<double?> quantityAmount = const Value.absent(),
                Value<QuantityUnit?> quantityUnit = const Value.absent(),
              }) => PurchasedItemsCompanion.insert(
                id: id,
                purchaseId: purchaseId,
                position: position,
                productId: productId,
                name: name,
                quantityAmount: quantityAmount,
                quantityUnit: quantityUnit,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchasedItemsTable, PurchasedItemRow>(table),
                  $$PurchasedItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({purchaseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (purchaseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.purchaseId,
                        referencedTable: $$PurchasedItemsTableReferences
                            ._purchaseIdTable(db),
                        referencedColumn: $$PurchasedItemsTableReferences
                            ._purchaseIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PurchasedItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PurchasedItemsTable,
      PurchasedItemRow,
      $$PurchasedItemsTableFilterComposer,
      $$PurchasedItemsTableOrderingComposer,
      $$PurchasedItemsTableAnnotationComposer,
      $$PurchasedItemsTableCreateCompanionBuilder,
      $$PurchasedItemsTableUpdateCompanionBuilder,
      (PurchasedItemRow, $$PurchasedItemsTableReferences),
      PurchasedItemRow,
      PrefetchHooks Function({bool purchaseId})
    >;
typedef $$PreferredTermsTableCreateCompanionBuilder =
    PreferredTermsCompanion Function({
      required String productId,
      required String term,
      Value<int> rowid,
    });
typedef $$PreferredTermsTableUpdateCompanionBuilder =
    PreferredTermsCompanion Function({
      Value<String> productId,
      Value<String> term,
      Value<int> rowid,
    });

class $$PreferredTermsTableFilterComposer
    extends Composer<_$AppDatabase, $PreferredTermsTable> {
  $$PreferredTermsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PreferredTermsTableOrderingComposer
    extends Composer<_$AppDatabase, $PreferredTermsTable> {
  $$PreferredTermsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PreferredTermsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PreferredTermsTable> {
  $$PreferredTermsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);
}

class $$PreferredTermsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PreferredTermsTable,
          PreferredTermRow,
          $$PreferredTermsTableFilterComposer,
          $$PreferredTermsTableOrderingComposer,
          $$PreferredTermsTableAnnotationComposer,
          $$PreferredTermsTableCreateCompanionBuilder,
          $$PreferredTermsTableUpdateCompanionBuilder,
          (
            PreferredTermRow,
            BaseReferences<
              _$AppDatabase,
              $PreferredTermsTable,
              PreferredTermRow
            >,
          ),
          PreferredTermRow,
          PrefetchHooks Function()
        > {
  $$PreferredTermsTableTableManager(
    _$AppDatabase db,
    $PreferredTermsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferredTermsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferredTermsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferredTermsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> productId = const Value.absent(),
                Value<String> term = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PreferredTermsCompanion(
                productId: productId,
                term: term,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String productId,
                required String term,
                Value<int> rowid = const Value.absent(),
              }) => PreferredTermsCompanion.insert(
                productId: productId,
                term: term,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferredTermsTable, PreferredTermRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PreferredTermsTable,
                    PreferredTermRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PreferredTermsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PreferredTermsTable,
      PreferredTermRow,
      $$PreferredTermsTableFilterComposer,
      $$PreferredTermsTableOrderingComposer,
      $$PreferredTermsTableAnnotationComposer,
      $$PreferredTermsTableCreateCompanionBuilder,
      $$PreferredTermsTableUpdateCompanionBuilder,
      (
        PreferredTermRow,
        BaseReferences<_$AppDatabase, $PreferredTermsTable, PreferredTermRow>,
      ),
      PreferredTermRow,
      PrefetchHooks Function()
    >;
typedef $$SectionChoicesTableCreateCompanionBuilder =
    SectionChoicesCompanion Function({
      required String productKey,
      required String sectionId,
      Value<int> rowid,
    });
typedef $$SectionChoicesTableUpdateCompanionBuilder =
    SectionChoicesCompanion Function({
      Value<String> productKey,
      Value<String> sectionId,
      Value<int> rowid,
    });

class $$SectionChoicesTableFilterComposer
    extends Composer<_$AppDatabase, $SectionChoicesTable> {
  $$SectionChoicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get productKey => $composableBuilder(
    column: $table.productKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SectionChoicesTableOrderingComposer
    extends Composer<_$AppDatabase, $SectionChoicesTable> {
  $$SectionChoicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get productKey => $composableBuilder(
    column: $table.productKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SectionChoicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SectionChoicesTable> {
  $$SectionChoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get productKey => $composableBuilder(
    column: $table.productKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sectionId =>
      $composableBuilder(column: $table.sectionId, builder: (column) => column);
}

class $$SectionChoicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SectionChoicesTable,
          SectionChoiceRow,
          $$SectionChoicesTableFilterComposer,
          $$SectionChoicesTableOrderingComposer,
          $$SectionChoicesTableAnnotationComposer,
          $$SectionChoicesTableCreateCompanionBuilder,
          $$SectionChoicesTableUpdateCompanionBuilder,
          (
            SectionChoiceRow,
            BaseReferences<
              _$AppDatabase,
              $SectionChoicesTable,
              SectionChoiceRow
            >,
          ),
          SectionChoiceRow,
          PrefetchHooks Function()
        > {
  $$SectionChoicesTableTableManager(
    _$AppDatabase db,
    $SectionChoicesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SectionChoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SectionChoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SectionChoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> productKey = const Value.absent(),
                Value<String> sectionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SectionChoicesCompanion(
                productKey: productKey,
                sectionId: sectionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String productKey,
                required String sectionId,
                Value<int> rowid = const Value.absent(),
              }) => SectionChoicesCompanion.insert(
                productKey: productKey,
                sectionId: sectionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SectionChoicesTable, SectionChoiceRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SectionChoicesTable,
                    SectionChoiceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SectionChoicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SectionChoicesTable,
      SectionChoiceRow,
      $$SectionChoicesTableFilterComposer,
      $$SectionChoicesTableOrderingComposer,
      $$SectionChoicesTableAnnotationComposer,
      $$SectionChoicesTableCreateCompanionBuilder,
      $$SectionChoicesTableUpdateCompanionBuilder,
      (
        SectionChoiceRow,
        BaseReferences<_$AppDatabase, $SectionChoicesTable, SectionChoiceRow>,
      ),
      SectionChoiceRow,
      PrefetchHooks Function()
    >;
typedef $$SuggestionDismissalsTableCreateCompanionBuilder =
    SuggestionDismissalsCompanion Function({
      required String productKey,
      required DateTime dismissedAt,
      Value<int> rowid,
    });
typedef $$SuggestionDismissalsTableUpdateCompanionBuilder =
    SuggestionDismissalsCompanion Function({
      Value<String> productKey,
      Value<DateTime> dismissedAt,
      Value<int> rowid,
    });

class $$SuggestionDismissalsTableFilterComposer
    extends Composer<_$AppDatabase, $SuggestionDismissalsTable> {
  $$SuggestionDismissalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get productKey => $composableBuilder(
    column: $table.productKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get dismissedAt =>
      $composableBuilder(
        column: $table.dismissedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$SuggestionDismissalsTableOrderingComposer
    extends Composer<_$AppDatabase, $SuggestionDismissalsTable> {
  $$SuggestionDismissalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get productKey => $composableBuilder(
    column: $table.productKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SuggestionDismissalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SuggestionDismissalsTable> {
  $$SuggestionDismissalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get productKey => $composableBuilder(
    column: $table.productKey,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get dismissedAt =>
      $composableBuilder(
        column: $table.dismissedAt,
        builder: (column) => column,
      );
}

class $$SuggestionDismissalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SuggestionDismissalsTable,
          SuggestionDismissalRow,
          $$SuggestionDismissalsTableFilterComposer,
          $$SuggestionDismissalsTableOrderingComposer,
          $$SuggestionDismissalsTableAnnotationComposer,
          $$SuggestionDismissalsTableCreateCompanionBuilder,
          $$SuggestionDismissalsTableUpdateCompanionBuilder,
          (
            SuggestionDismissalRow,
            BaseReferences<
              _$AppDatabase,
              $SuggestionDismissalsTable,
              SuggestionDismissalRow
            >,
          ),
          SuggestionDismissalRow,
          PrefetchHooks Function()
        > {
  $$SuggestionDismissalsTableTableManager(
    _$AppDatabase db,
    $SuggestionDismissalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SuggestionDismissalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SuggestionDismissalsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SuggestionDismissalsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> productKey = const Value.absent(),
                Value<DateTime> dismissedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SuggestionDismissalsCompanion(
                productKey: productKey,
                dismissedAt: dismissedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String productKey,
                required DateTime dismissedAt,
                Value<int> rowid = const Value.absent(),
              }) => SuggestionDismissalsCompanion.insert(
                productKey: productKey,
                dismissedAt: dismissedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $SuggestionDismissalsTable,
                    SuggestionDismissalRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SuggestionDismissalsTable,
                    SuggestionDismissalRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SuggestionDismissalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SuggestionDismissalsTable,
      SuggestionDismissalRow,
      $$SuggestionDismissalsTableFilterComposer,
      $$SuggestionDismissalsTableOrderingComposer,
      $$SuggestionDismissalsTableAnnotationComposer,
      $$SuggestionDismissalsTableCreateCompanionBuilder,
      $$SuggestionDismissalsTableUpdateCompanionBuilder,
      (
        SuggestionDismissalRow,
        BaseReferences<
          _$AppDatabase,
          $SuggestionDismissalsTable,
          SuggestionDismissalRow
        >,
      ),
      SuggestionDismissalRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ListItemsTableTableManager get listItems =>
      $$ListItemsTableTableManager(_db, _db.listItems);
  $$PurchasesTableTableManager get purchases =>
      $$PurchasesTableTableManager(_db, _db.purchases);
  $$PurchasedItemsTableTableManager get purchasedItems =>
      $$PurchasedItemsTableTableManager(_db, _db.purchasedItems);
  $$PreferredTermsTableTableManager get preferredTerms =>
      $$PreferredTermsTableTableManager(_db, _db.preferredTerms);
  $$SectionChoicesTableTableManager get sectionChoices =>
      $$SectionChoicesTableTableManager(_db, _db.sectionChoices);
  $$SuggestionDismissalsTableTableManager get suggestionDismissals =>
      $$SuggestionDismissalsTableTableManager(_db, _db.suggestionDismissals);
}
