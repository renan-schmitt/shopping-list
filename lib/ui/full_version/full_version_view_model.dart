import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/src/di/providers.dart';
import 'package:lista_de_compras/src/premium/premium_repository.dart';

/// Estado da tela "Versão completa". [price] é o preço formatado pela loja (`null` enquanto ela não
/// responde, ou se não respondeu). Com [busy], a janela da loja está aberta ou o "Já comprei" está
/// procurando: os botões ficam desativados, para um toque duplo não abrir a loja duas vezes.
class FullVersionUiState {
  const FullVersionUiState({
    required this.isComplete,
    this.price,
    this.busy = false,
    this.message,
  });

  final bool isComplete;
  final String? price;
  final bool busy;
  final FullVersionMessage? message;
}

/// Recado que fica na tela depois de comprar ou do "Já comprei", até a próxima tentativa.
enum FullVersionMessage {
  /// Pix ou boleto esperando: libera sozinha quando a loja confirmar.
  pending,

  /// Sem internet ou sem loja.
  unavailable,

  /// Outro erro da loja.
  failed,

  /// O "Já comprei" não achou a compra nesta conta.
  nothingToRestore,
}

/// "Versão completa" (#88, plano §5): explica o que vem, sem pressão, e compra ou restaura pela loja.
/// Comprar ou restaurar com sucesso troca a tela para o agradecimento, porque
/// [FullVersionUiState.isComplete] segue a compra liberada; desistir na janela da loja não mostra recado.
class FullVersionViewModel extends Notifier<FullVersionUiState> {
  String? _price;
  bool _busy = false;
  FullVersionMessage? _message;
  bool _isComplete = false;

  @override
  FullVersionUiState build() {
    final premium = ref.watch(observePremiumUseCaseProvider)();
    _isComplete = premium.value;
    _price = null;
    _busy = false;
    _message = null;
    final subscription = premium.listen((owned) {
      _isComplete = owned;
      _publish();
    });
    ref.onDispose(subscription.cancel);
    unawaited(_loadPrice());
    return FullVersionUiState(isComplete: _isComplete);
  }

  Future<void> _loadPrice() async {
    final price = await ref.read(getPremiumPriceUseCaseProvider)();
    _price = price;
    _publish();
  }

  void _publish() {
    state = FullVersionUiState(
      isComplete: _isComplete,
      price: _price,
      busy: _busy,
      message: _isComplete ? null : _message,
    );
  }

  /// "Comprar a versão completa": abre a janela de pagamento da loja.
  Future<void> onBuy() => _launchStoreAction(() async {
    return switch (await ref.read(buyPremiumUseCaseProvider)()) {
      PurchaseResult.purchased || PurchaseResult.cancelled => null,
      PurchaseResult.pending => FullVersionMessage.pending,
      PurchaseResult.unavailable => FullVersionMessage.unavailable,
      PurchaseResult.failed => FullVersionMessage.failed,
    };
  });

  /// "Já comprei": procura a compra na conta da loja.
  Future<void> onRestore() => _launchStoreAction(() async {
    return switch (await ref.read(restorePremiumUseCaseProvider)()) {
      RestoreResult.restored => null,
      RestoreResult.pending => FullVersionMessage.pending,
      RestoreResult.nothingToRestore => FullVersionMessage.nothingToRestore,
      RestoreResult.unavailable => FullVersionMessage.unavailable,
      RestoreResult.failed => FullVersionMessage.failed,
    };
  });

  /// Roda [action] uma vez por vez; o recado anterior sai quando a pessoa tenta de novo.
  Future<void> _launchStoreAction(
    Future<FullVersionMessage?> Function() action,
  ) async {
    if (_busy) return;
    _busy = true;
    _message = null;
    _publish();
    final message = await action();
    _busy = false;
    _message = message;
    _publish();
  }
}

final fullVersionViewModelProvider =
    NotifierProvider.autoDispose<FullVersionViewModel, FullVersionUiState>(
      FullVersionViewModel.new,
    );
