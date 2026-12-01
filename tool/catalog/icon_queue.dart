import 'csv.dart';
import 'validator.dart';

const _queue = 'own-icons-queue.csv';
const _queueColumns = ['icon_id', 'name', 'priority', 'products', 'notes'];
final _iconIdPattern = RegExp(r'^[a-z][a-z0-9_]*$');
const _alreadyDrawn =
    'já existe em own-icons/; ligue os produtos na planilha e tire da fila';

/// Um desenho da fila do complemento próprio: um ícone que ainda falta e os produtos que ele vai cobrir.
class QueuedIcon {
  const QueuedIcon(
    this.id,
    this.name,
    this.priority,
    this.productIds,
    this.notes,
  );

  /// `id` do futuro `own-icons/<id>.svg`.
  final String id;
  final String name;

  /// 1 = compra de toda semana ou todo mês; 2 = compra comum; 3 = ocasional ou regional.
  final int priority;
  final List<String> productIds;
  final String notes;
}

/// Resultado da leitura da fila: os desenhos e os erros encontrados.
class IconQueue {
  const IconQueue(this.icons, this.errors);

  final List<QueuedIcon> icons;
  final List<String> errors;
}

/// Lê e confere `catalog/own-icons-queue.csv` contra o [catalog] já validado e os [ownIcons] existentes.
///
/// Um desenho já feito sai da fila, e um produto com ícone fiel não precisa dela; os dois casos são erro,
/// para a fila não ficar velha.
IconQueue parseIconQueue(String csv, Catalog catalog, Set<String> ownIcons) {
  final table = parseCsv(_queue, csv, _queueColumns);
  final errors = [...table.errors];
  final products = {
    for (final product in catalog.products) product.id: product,
  };
  final seenIcons = <String>{};
  final seenProducts = <String>{};
  final icons = <QueuedIcon>[];
  for (final row in table.rows) {
    final at = '$_queue:${row.line}';
    final id = row['icon_id'];
    final priority = int.tryParse(row['priority']);
    final productIds = row['products']
        .split(';')
        .map((it) => it.trim())
        .where((it) => it.isNotEmpty)
        .toList();
    final rowErrors = <String>[];
    if (!_iconIdPattern.hasMatch(id)) {
      rowErrors.add(
        '$at: icon_id "$id" fora do padrão (minúsculas, números e _)',
      );
    }
    if (!seenIcons.add(id)) rowErrors.add('$at: icon_id "$id" repetido');
    if (ownIcons.contains(id)) rowErrors.add('$at: "$id" $_alreadyDrawn');
    if (row['name'].isEmpty) rowErrors.add('$at: name vazio');
    if (priority == null || priority < 1 || priority > 3) {
      rowErrors.add('$at: priority deve ser 1, 2 ou 3');
    }
    if (productIds.isEmpty) rowErrors.add('$at: products vazio');
    for (final productId in productIds) {
      final product = products[productId];
      if (product == null) {
        rowErrors.add('$at: produto "$productId" não existe ou não está ativo');
      } else if (product.iconFit == 'exact') {
        rowErrors.add('$at: "$productId" já tem ícone fiel; tire da fila');
      } else if (!seenProducts.add(productId)) {
        rowErrors.add('$at: produto "$productId" já está em outro desenho');
      }
    }
    errors.addAll(rowErrors);
    if (rowErrors.isEmpty && priority != null) {
      icons.add(
        QueuedIcon(id, row['name'], priority, productIds, row['notes']),
      );
    }
  }
  return IconQueue(icons, errors);
}
