import 'dart:async';

import 'package:lista_de_compras/src/core/mutex.dart';
import 'package:lista_de_compras/src/premium/billing_store.dart';
import 'package:lista_de_compras/src/premium/premium_repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [PremiumRepository] sobre a [BillingStore] do celular, com a última resposta guardada nas
/// preferências (plano §4.3), para funcionar sem internet e não piscar ao abrir. Como no app Mente
/// Alerta:
/// - toda compra paga é confirmada à loja (sem isso o Google devolve o dinheiro em 3 dias); se a
///   confirmação falhar, tenta de novo na próxima vez que o app abrir;
/// - pagamento pendente (Pix) só libera quando a loja confirma;
/// - a versão completa só sai quando a loja responde que a conta não tem a compra (reembolso, outra
///   conta); sem resposta da loja, vale o que ficou guardado.
class StorePremiumRepository implements PremiumRepository {
  StorePremiumRepository(this._store, this._preferences)
    : _isPremium = BehaviorSubject.seeded(
        _preferences.getBool(_premiumOwned) ?? false,
      );

  static const _premiumOwned = 'premium_owned';

  final BillingStore _store;
  final SharedPreferencesWithCache _preferences;
  final BehaviorSubject<bool> _isPremium;
  final Mutex _mutex = Mutex();
  bool _started = false;

  @override
  ValueStream<bool> get isPremium => _isPremium.stream;

  @override
  void start() {
    if (_started) return;
    _started = true;
    _store.updates.listen(
      (purchases) => _mutex.withLock(() => _apply(purchases)),
    );
    unawaited(restore());
  }

  @override
  Future<String?> price() => _store.price();

  @override
  Future<PurchaseResult> buy() async {
    switch (await _store.purchase()) {
      case StoreSuccess(:final purchases):
        final state = await _mutex.withLock(() => _apply(purchases));
        return switch (state) {
          StorePurchaseState.purchased => PurchaseResult.purchased,
          StorePurchaseState.pending => PurchaseResult.pending,
          null => PurchaseResult.failed,
        };
      // A loja diz que já é dela: busca a compra para confirmar e guardar.
      case StoreAlreadyOwned():
        return switch (await restore()) {
          RestoreResult.restored => PurchaseResult.purchased,
          RestoreResult.pending => PurchaseResult.pending,
          RestoreResult.unavailable => PurchaseResult.unavailable,
          RestoreResult.nothingToRestore ||
          RestoreResult.failed => PurchaseResult.failed,
        };
      case StoreCancelled():
        return PurchaseResult.cancelled;
      case StoreUnavailable():
        return PurchaseResult.unavailable;
      case StoreFailed():
        return PurchaseResult.failed;
    }
  }

  @override
  Future<RestoreResult> restore() async {
    switch (await _store.queryPurchases()) {
      case StoreSuccess(:final purchases):
        return _mutex.withLock(() async {
          switch (await _apply(purchases)) {
            case StorePurchaseState.purchased:
              return RestoreResult.restored;
            case StorePurchaseState.pending:
              await _setPremium(owned: false);
              return RestoreResult.pending;
            case null:
              await _setPremium(owned: false);
              return RestoreResult.nothingToRestore;
          }
        });
      case StoreUnavailable():
        return RestoreResult.unavailable;
      case StoreCancelled() || StoreAlreadyOwned() || StoreFailed():
        return RestoreResult.failed;
    }
  }

  /// Libera a versão completa se houver uma compra paga, confirmando à loja as que faltam. Devolve o
  /// melhor estado encontrado (paga antes de pendente), ou `null` sem compra nenhuma. Não tira a
  /// versão completa: só quem consultou todas as compras da conta ([restore]) pode fazer isso.
  Future<StorePurchaseState?> _apply(List<StorePurchase> purchases) async {
    final paid = purchases
        .where((purchase) => purchase.state == StorePurchaseState.purchased)
        .toList();
    if (paid.isNotEmpty) {
      await _setPremium(owned: true);
      for (final purchase in paid.where((purchase) => !purchase.acknowledged)) {
        await _store.acknowledge(purchase.token);
      }
      return StorePurchaseState.purchased;
    }
    return purchases.isNotEmpty ? StorePurchaseState.pending : null;
  }

  Future<void> _setPremium({required bool owned}) async {
    await _preferences.setBool(_premiumOwned, owned);
    _isPremium.add(owned);
  }
}
