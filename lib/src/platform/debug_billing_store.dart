import 'package:lista_de_compras/src/ads/ads.dart';
import 'package:lista_de_compras/src/premium/billing_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loja falsa do build debug, como a do app Mente Alerta: comprar libera na hora, sem janela de
/// pagamento. A compra fica guardada, para valer depois de fechar o app; limpar os dados do app volta
/// para a versão grátis. O produto só existe para um app enviado às lojas (faixa de teste); o build
/// release usa o `InAppBillingStore` (docs/configurar-compras.md).
class DebugBillingStore implements BillingStore {
  DebugBillingStore(this._preferences);

  static const _owned = 'debug_billing_owned';
  static const _purchase = StorePurchase(
    token: 'debug',
    state: StorePurchaseState.purchased,
    acknowledged: true,
  );

  final SharedPreferencesWithCache _preferences;

  @override
  Stream<List<StorePurchase>> get updates => const Stream.empty();

  @override
  Future<String?> price() async => 'R\$ 0,00 (teste)';

  @override
  Future<StoreResponse> queryPurchases() async => StoreSuccess(
    _preferences.getBool(_owned) ?? false ? const [_purchase] : const [],
  );

  @override
  Future<StoreResponse> purchase() async {
    await _preferences.setBool(_owned, true);
    return const StoreSuccess([_purchase]);
  }

  @override
  Future<bool> acknowledge(String token) async => true;
}

/// Build debug: cada minuto conta como um dia, para ver o aviso do fim da primeira semana e os
/// anúncios de teste sem esperar uma semana. No release, dias do calendário.
class DebugAdDays implements AdDays {
  const DebugAdDays();

  @override
  int dayOf(DateTime instant) =>
      instant.millisecondsSinceEpoch ~/ Duration.millisecondsPerMinute;
}
