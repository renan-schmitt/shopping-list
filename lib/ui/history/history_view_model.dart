import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/core/mutex.dart';
import 'package:lista_de_compras/src/di/providers.dart';
import 'package:lista_de_compras/src/domain/observe_products.dart';
import 'package:lista_de_compras/src/domain/product_key.dart';
import 'package:lista_de_compras/src/domain/purchase.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:rxdart/rxdart.dart';

/// Estado da tela "O que já comprei".
sealed class HistoryUiState {
  const HistoryUiState();
}

/// O banco ainda não respondeu.
class HistoryLoading extends HistoryUiState {
  const HistoryLoading();
}

/// Nenhuma compra nos dias que a versão mostra. Com [hasOlder], há compras mais antigas que só a
/// versão completa mostra (#90).
class HistoryEmpty extends HistoryUiState {
  const HistoryEmpty({this.hasOlder = false});

  final bool hasOlder;
}

/// Compras da mais recente para a mais antiga. Com [hasOlder], há compras mais antigas que só a
/// versão completa mostra (#90).
class HistoryPurchases extends HistoryUiState {
  const HistoryPurchases(this.purchases, {this.hasOlder = false});

  final List<PurchaseUi> purchases;
  final bool hasOlder;
}

/// Compra feita há [daysAgo] dias (0 é hoje), com os produtos na ordem em que estavam na lista.
class PurchaseUi extends Equatable {
  const PurchaseUi(this.id, this.daysAgo, this.rows);

  final String id;
  final int daysAgo;
  final List<PurchasedRowUi> rows;

  @override
  List<Object?> get props => [id, daysAgo, rows];
}

/// Produto comprado: nome, quantidade (se a pessoa informou) e ícone. Com [onList], o produto já está
/// na lista de agora, e o botão **Adicionar** vira "Na lista".
class PurchasedRowUi extends Equatable {
  const PurchasedRowUi({
    required this.name,
    required this.quantity,
    required this.icon,
    this.onList = false,
  });

  final String name;
  final Quantity? quantity;
  final CatalogIcon icon;
  final bool onList;

  @override
  List<Object?> get props => [name, quantity, icon, onList];
}

/// "O que já comprei" (#66, plano §1.5): o histórico gravado pelo "Terminei". Na versão grátis, os
/// últimos 30 dias, com o recado da versão completa quando há compras mais antigas; na versão
/// completa, tudo (#90, `ObservePurchaseHistoryUseCase`). Cada produto tem o **Adicionar**
/// ([onAdd], 2026-11-29), que o põe de volta na lista; o que já está na lista aparece como "Na lista".
class HistoryViewModel {
  HistoryViewModel(this._ref);

  final Ref _ref;

  /// As compras da última emissão, para achar o produto do **Adicionar**.
  Map<String, PastPurchase> _purchases = const {};

  /// Um **Adicionar** por vez: dois toques seguidos não põem o produto duas vezes.
  final Mutex _addMutex = Mutex();

  Stream<HistoryUiState> get uiState {
    final index = _ref.read(catalogIndexProvider);
    return Rx.combineLatest2(
      _ref.read(observePurchaseHistoryUseCaseProvider)(),
      _ref.read(observeListUseCaseProvider)(),
      (PurchaseHistory history, sections) {
        _purchases = {
          for (final purchase in history.purchases)
            purchase.purchase.id.value: purchase,
        };
        final onList = {
          for (final section in sections)
            for (final item in section.items)
              productKey(item.productId, item.name, index),
        };
        if (history.purchases.isEmpty) {
          return HistoryEmpty(hasOlder: history.hasOlder);
        }
        return HistoryPurchases([
          for (final purchase in history.purchases) _toUi(purchase, onList),
        ], hasOlder: history.hasOlder);
      },
    );
  }

  /// **Adicionar**: põe o produto da posição [position] da compra [purchaseId] de volta na lista.
  Future<void> onAdd(String purchaseId, int position) async {
    final items = _purchases[purchaseId]?.purchase.items;
    if (items == null || position < 0 || position >= items.length) return;
    final item = items[position];
    await _addMutex.withLock(
      () => _ref.read(addPurchasedItemUseCaseProvider)(item),
    );
  }

  PurchaseUi _toUi(PastPurchase past, Set<String> onList) => PurchaseUi(
    past.purchase.id.value,
    past.daysAgo,
    [for (final item in past.purchase.items) _toRow(item, onList)],
  );

  /// A compra não guarda a seção: produto desconhecido fica com o ícone de "Outros".
  PurchasedRowUi _toRow(PurchasedItem item, Set<String> onList) {
    final index = _ref.read(catalogIndexProvider);
    return PurchasedRowUi(
      name: item.name,
      quantity: item.quantity,
      icon: index.icon(item.productId, CatalogSection.otherId),
      onList: onList.contains(productKey(item.productId, item.name, index)),
    );
  }
}

final historyViewModelProvider = Provider.autoDispose(
  (ref) => HistoryViewModel(ref),
);

final historyUiStateProvider = StreamProvider.autoDispose<HistoryUiState>(
  (ref) => ref.watch(historyViewModelProvider).uiState,
);
