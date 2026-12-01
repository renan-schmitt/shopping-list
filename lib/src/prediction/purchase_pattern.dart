import 'package:equatable/equatable.dart';
import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/domain/calendar.dart';
import 'package:lista_de_compras/src/domain/product_key.dart';
import 'package:lista_de_compras/src/domain/purchase.dart';

/// De quanto em quanto tempo a pessoa compra um produto (plano §3.4, #62): só a frequência, sem a
/// quantidade, no MVP. Montado por [purchasePatterns] a partir do histórico.
///
/// [key] junta os nomes do mesmo produto (`productKey`); [productId] e [name] são os da compra mais
/// recente, o nome que a pessoa usa ("Faz 12 dias que você comprou aipim"). [intervalDays] é a mediana
/// dos últimos intervalos e pode ter meio dia (mediana de 2 ou 4 intervalos).
class PurchasePattern extends Equatable {
  const PurchasePattern({
    required this.key,
    required this.productId,
    required this.name,
    required this.lastPurchase,
    required this.intervalDays,
  });

  /// Compras do produto (em dias diferentes) antes da primeira sugestão.
  static const minPurchases = 3;

  /// Quantos intervalos, dos mais recentes, entram na mediana.
  static const maxIntervals = 5;

  /// Intervalo mais curto que gera sugestão: pão de todo dia não é sugerido.
  static const minIntervalDays = 2;

  /// Depois de tantos intervalos sem comprar, para de sugerir.
  static const stopFactor = 3;

  /// Folga antes de o produto estar faltando, 20% a mais que o intervalo: 1,2 = 6/5.
  static const _overdueFifths = 6;
  static const _fifths = 5;

  final String key;
  final String? productId;
  final String name;
  final LocalDate lastPurchase;
  final double intervalDays;

  /// Dias do calendário desde a última compra; com o relógio do celular atrasado, 0.
  int daysSinceLastPurchase(LocalDate today) {
    final days = lastPurchase.daysUntil(today);
    return days < 0 ? 0 : days;
  }

  /// Quanto o produto está atrasado: 1 é o intervalo de costume; serve para pôr o mais atrasado antes.
  double overdueRatio(LocalDate today) =>
      daysSinceLastPurchase(today) / intervalDays;

  /// Se a pessoa ainda compra o produto em [today]: não passou de [stopFactor] × o intervalo desde a
  /// última compra. Depois disso ela deixou de usar, e o produto só volta quando ela comprar.
  bool isActive(LocalDate today) =>
      daysSinceLastPurchase(today) <= intervalDays * stopFactor;

  /// Se o produto está faltando em [today]: passou de 1,2 × o intervalo (folga de 20%) desde a última
  /// compra e ainda não de [stopFactor] × (aí a pessoa deixou de usar; volta quando ela comprar).
  ///
  /// Um "Não" em [dismissedOn] esconde o produto até passar mais um intervalo inteiro, contado do
  /// "Não"; um "Não" de antes da última compra não vale mais (comprar recomeça a contagem).
  bool isOverdue(LocalDate today, [LocalDate? dismissedOn]) {
    final days = daysSinceLastPurchase(today);
    // dias > 1,2 × intervalo, em quintos para não cair em erro de arredondamento.
    final overdue =
        days * _fifths > intervalDays * _overdueFifths && isActive(today);
    final dismissal = dismissedOn != null && dismissedOn >= lastPurchase
        ? dismissedOn
        : null;
    return overdue &&
        (dismissal == null || dismissal.daysUntil(today) >= intervalDays);
  }

  @override
  List<Object?> get props => [key, productId, name, lastPurchase, intervalDays];
}

/// O padrão de compra de cada produto do histórico ([purchases], em qualquer ordem), contado em dias
/// do calendário no fuso do celular ([zone]): duas compras do mesmo produto no mesmo dia valem
/// uma. Ficam de fora os produtos com menos de [PurchasePattern.minPurchases] compras e os de
/// intervalo menor que [PurchasePattern.minIntervalDays] dias.
List<PurchasePattern> purchasePatterns(
  List<Purchase> purchases,
  CatalogIndex index,
  DayZone zone,
) {
  final byProduct = <String, List<_DatedItem>>{};
  final sorted = [...purchases]..sort((a, b) => a.date.compareTo(b.date));
  for (final purchase in sorted) {
    final day = zone.dateOf(purchase.date);
    for (final item in purchase.items) {
      byProduct
          .putIfAbsent(productKey(item.productId, item.name, index), () => [])
          .add(_DatedItem(day, item));
    }
  }
  return [
    for (final entry in byProduct.entries) ?_pattern(entry.key, entry.value),
  ];
}

/// Produto comprado com o dia da compra.
class _DatedItem {
  const _DatedItem(this.day, this.item);

  final LocalDate day;
  final PurchasedItem item;
}

/// O padrão do produto [key] a partir das compras dele, da mais antiga para a mais recente.
PurchasePattern? _pattern(String key, List<_DatedItem> items) {
  final days = <LocalDate>[];
  for (final item in items) {
    if (!days.contains(item.day)) days.add(item.day);
  }
  if (days.length < PurchasePattern.minPurchases) return null;
  final intervals = [
    for (var i = 0; i + 1 < days.length; i++) days[i].daysUntil(days[i + 1]),
  ];
  final recent = intervals.length > PurchasePattern.maxIntervals
      ? intervals.sublist(intervals.length - PurchasePattern.maxIntervals)
      : intervals;
  final interval = _median(recent);
  if (interval < PurchasePattern.minIntervalDays) return null;
  final latest = items.last.item;
  return PurchasePattern(
    key: key,
    productId: latest.productId,
    name: latest.name,
    lastPurchase: days.last,
    intervalDays: interval,
  );
}

/// Mediana: o do meio ou, com número par, a média dos dois do meio.
double _median(List<int> values) {
  final sorted = [...values]..sort();
  final middle = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[middle].toDouble()
      : (sorted[middle - 1] + sorted[middle]) / 2.0;
}
