import 'package:rxdart/rxdart.dart';

/// Como terminou a compra da versão completa.
enum PurchaseResult {
  /// Paga: a versão completa já está liberada.
  purchased,

  /// Esperando o pagamento (Pix, boleto): libera sozinha quando a loja confirmar.
  pending,

  /// A pessoa desistiu na janela da loja.
  cancelled,

  /// Sem internet ou sem loja: tentar de novo mais tarde.
  unavailable,

  /// Outro erro da loja.
  failed,
}

/// Como terminou o "Já comprei" (restaurar a compra).
enum RestoreResult {
  /// A compra foi encontrada: a versão completa está liberada.
  restored,

  /// A compra existe, mas o pagamento ainda não foi confirmado.
  pending,

  /// Esta conta da loja não tem a versão completa.
  nothingToRestore,

  /// Sem internet ou sem loja: tentar de novo mais tarde.
  unavailable,

  /// Outro erro da loja.
  failed,
}

/// Se a pessoa tem a versão completa ("Premium para sempre", plano §5), e como comprar e restaurar.
/// Funciona sem internet: guarda a última resposta da loja no celular. Sem servidor, a compra não é
/// conferida fora do celular (plano §4.3).
abstract interface class PremiumRepository {
  /// `true` com a versão completa liberada. Começa com o que ficou guardado no celular.
  ValueStream<bool> get isPremium;

  /// Pergunta à loja, em silêncio, o que a pessoa já comprou e passa a ouvir os pagamentos que chegam
  /// depois. Chamado uma vez, quando o app abre; chamar de novo não faz nada.
  void start();

  /// Preço formatado pela loja, ou `null` se a loja não respondeu.
  Future<String?> price();

  Future<PurchaseResult> buy();

  Future<RestoreResult> restore();
}
