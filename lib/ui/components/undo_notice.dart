import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/ui/components/buttons.dart';
import 'package:lista_de_compras/ui/components/comic_box.dart';
import 'package:lista_de_compras/ui/components/modal_overlay.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

/// Quanto tempo o aviso fica na tela: 15 s, 50% a mais que o `Long` do Material (#59, público 60+).
const undoNoticeDuration = Duration(seconds: 15);

/// Como o aviso saiu da tela.
enum NoticeResult {
  /// A pessoa tocou na ação (**Desfazer** ou a outra ação do aviso).
  action,

  /// A pessoa tocou em **Certo**.
  dismissed,

  /// O aviso sumiu sozinho, outro tomou o lugar dele ou a pessoa abriu outra tela.
  closed,
}

class _Notice {
  _Notice(
    this.message,
    this.actionText,
    this.dismissText,
    this.closesOnOutsideTap,
    this.completer,
  );

  final String message;
  final String? actionText;
  final String? dismissText;
  final bool closesOnOutsideTap;
  final Completer<NoticeResult> completer;
  Timer? timer;
}

/// Mostra um aviso por vez no meio da tela, com **Desfazer** e **Certo** (guia de linguagem,
/// 2026-11-23). Ex.: "Feijão saiu da lista." · **Desfazer** · **Certo**. O mesmo aviso serve para outra
/// ação no lugar do **Desfazer** (ex.: **Conhecer a versão completa**, #89). Um aviso que já estava na
/// tela sai na hora, sem fila: o novo é o que vale.
///
/// Uso: `UndoNoticeHost(controller)` na tela, mostrando o aviso com [showUndo] ou [show].
class NoticeController extends ChangeNotifier {
  _Notice? _current;

  /// Se há um aviso na tela.
  bool get isShowing => _current != null;

  /// Mostra o aviso com **Desfazer** e **Certo** por [undoNoticeDuration] e diz como ele saiu.
  Future<NoticeResult> showUndo(String message) => show(
    message: message,
    timeout: undoNoticeDuration,
    closesOnOutsideTap: true,
  );

  /// Mostra o aviso com [actionText] (`null`: **Desfazer**) e [dismissText] (`null`: **Certo**). Sem
  /// [timeout], fica até a pessoa tocar num botão ou outro aviso tomar o lugar. Com
  /// [closesOnOutsideTap], tocar fora da caixa vale como **Certo**.
  Future<NoticeResult> show({
    required String message,
    String? actionText,
    String? dismissText,
    Duration? timeout,
    bool closesOnOutsideTap = false,
  }) {
    dismissCurrent();
    final notice = _Notice(
      message,
      actionText,
      dismissText,
      closesOnOutsideTap,
      Completer<NoticeResult>(),
    );
    _current = notice;
    if (timeout != null) {
      notice.timer = Timer(timeout, () => _finish(notice, NoticeResult.closed));
    }
    notifyListeners();
    return notice.completer.future;
  }

  /// Fecha o aviso da tela, se houver, sem ser a pessoa (abrir outra tela, outro aviso).
  void dismissCurrent() {
    final notice = _current;
    if (notice != null) _finish(notice, NoticeResult.closed);
  }

  void _performAction() {
    final notice = _current;
    if (notice != null) _finish(notice, NoticeResult.action);
  }

  void _dismissByPerson() {
    final notice = _current;
    if (notice != null) _finish(notice, NoticeResult.dismissed);
  }

  void _finish(_Notice notice, NoticeResult result) {
    if (_current != notice) return;
    notice.timer?.cancel();
    _current = null;
    notifyListeners();
    notice.completer.complete(result);
  }

  @override
  void dispose() {
    dismissCurrent();
    super.dispose();
  }
}

/// Aviso no meio da tela, com o fundo escurecido e desfocado ([ModalOverlay]); nada atrás responde ao
/// toque enquanto ele está na tela. Tocar fora da caixa ou no voltar do celular vale como **Certo**; no
/// aviso que espera a pessoa responder ([NoticeController.show] sem `closesOnOutsideTap`, ex.: o do
/// fim da primeira semana), tocar fora não faz nada.
class UndoNoticeHost extends StatelessWidget {
  const UndoNoticeHost({
    required this.controller,
    this.avoidKeyboard = false,
    super.key,
  });

  final NoticeController controller;

  /// Sobe a caixa acima do teclado (tela de adicionar).
  final bool avoidKeyboard;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final notice = controller._current;
      if (notice == null) return const SizedBox.shrink();
      return Positioned.fill(
        child: ModalOverlay(
          onDismiss: controller._dismissByPerson,
          dismissOnOutsideTap: notice.closesOnOutsideTap,
          bottomInset: avoidKeyboard
              ? MediaQuery.viewInsetsOf(context).bottom
              : 0,
          child: UndoNotice(
            message: notice.message,
            actionText: notice.actionText,
            dismissText: notice.dismissText,
            onUndo: controller._performAction,
            onDismiss: controller._dismissByPerson,
          ),
        ),
      );
    },
  );
}

/// A mensagem fica em caixa normal (pode ter mais de uma linha, guia, princípio 9) e os botões vão
/// embaixo dela, um embaixo do outro e em largura total: [actionText] (por padrão **Desfazer**) e
/// [dismissText] (por padrão **Certo**).
class UndoNotice extends StatelessWidget {
  const UndoNotice({
    required this.message,
    required this.onUndo,
    required this.onDismiss,
    this.actionText,
    this.dismissText,
    super.key,
  });

  final String message;
  final String? actionText;
  final String? dismissText;
  final VoidCallback onUndo;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ComicBox(
        shape: ComicShapes.mediumShape,
        background: comic.colors.surface,
        outline: comic.colors.outline,
        outlineWidth: comic.tokens.thickOutline,
        shadow: comic.tokens.largeShadow,
        shadowColor: comic.colors.shadow,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Text(
                message,
                style: comic.text.bodyLarge.copyWith(
                  color: comic.colors.onSurface,
                ),
              ),
              // Um embaixo do outro, em largura total: lado a lado, "Desfazer" partia a palavra com a
              // fonte em 200%.
              SecondaryButton(
                text: actionText ?? strings.undo,
                onPressed: onUndo,
              ),
              PrimaryButton(
                text: dismissText ?? strings.noticeDismiss,
                onPressed: onDismiss,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
