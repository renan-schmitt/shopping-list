import 'package:equatable/equatable.dart';

/// Id do produto da versão completa ("Premium para sempre") na loja: compra única, não consumível (plano §5).
const fullVersionProductId = 'versao_completa';

enum StorePurchaseState {
  /// Paga: libera a versão completa.
  purchased,

  /// Esperando o pagamento (Pix, boleto): ainda não libera.
  pending,
}

/// Uma compra da versão completa, do jeito que a loja informa.
class StorePurchase extends Equatable {
  const StorePurchase({
    required this.token,
    required this.state,
    required this.acknowledged,
  });

  /// Identifica a compra na loja; é o que se manda para confirmar.
  final String token;
  final StorePurchaseState state;

  /// Se a compra já foi confirmada à loja. Sem a confirmação, o Google devolve o dinheiro em 3 dias.
  final bool acknowledged;

  @override
  List<Object?> get props => [token, state, acknowledged];
}

/// O que a loja respondeu a um pedido.
sealed class StoreResponse {
  const StoreResponse();
}

/// A loja respondeu; [purchases] traz só as compras da versão completa (pode vir vazio).
class StoreSuccess extends StoreResponse {
  const StoreSuccess(this.purchases);

  final List<StorePurchase> purchases;
}

/// A pessoa fechou a janela de pagamento.
class StoreCancelled extends StoreResponse {
  const StoreCancelled();
}

/// A loja diz que a pessoa já tem a versão completa.
class StoreAlreadyOwned extends StoreResponse {
  const StoreAlreadyOwned();
}

/// Sem internet, sem loja ou loja fora do ar: tentar de novo mais tarde.
class StoreUnavailable extends StoreResponse {
  const StoreUnavailable();
}

/// Qualquer outro erro da loja.
class StoreFailed extends StoreResponse {
  const StoreFailed();
}

/// A loja do celular (Google Play Billing no Android; StoreKit no iPhone). Só fala com a loja:
/// guardar a compra, confirmar e decidir o que libera fica no `PremiumRepository`.
abstract interface class BillingStore {
  /// Preço da versão completa já formatado pela loja ("R$ 19,90"), ou `null` se a loja não respondeu.
  Future<String?> price();

  /// As compras da versão completa que a conta da loja já tem (celular novo, app reinstalado).
  Future<StoreResponse> queryPurchases();

  /// Abre a janela de pagamento da loja e espera a pessoa terminar.
  Future<StoreResponse> purchase();

  /// Confirma a compra à loja. `false` se não deu (tenta de novo na próxima vez que o app abrir).
  Future<bool> acknowledge(String token);

  /// Compras que chegam fora de um [purchase] em andamento, como um Pix que foi pago depois, com o
  /// app aberto.
  Stream<List<StorePurchase>> get updates;
}
