import 'package:flutter/material.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/ui/components/buttons.dart';
import 'package:lista_de_compras/ui/components/comic_card.dart';
import 'package:lista_de_compras/ui/components/modal_overlay.dart';
import 'package:lista_de_compras/ui/components/uppercase_text.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

/// Confirmação do "Jogar a lista fora" (#58), a única ação do app que pergunta antes (guia de
/// linguagem): "Jogar a lista fora? Os 12 produtos serão tirados." · **Sim, jogar fora** · **Não**.
/// Tocar fora da caixa ou no voltar do celular é o mesmo que "Não". O fundo fica escurecido e
/// desfocado, como nos avisos (2026-11-25).
class ClearListDialog extends StatelessWidget {
  const ClearListDialog({
    required this.total,
    required this.onConfirm,
    required this.onDismiss,
    super.key,
  });

  final int total;
  final VoidCallback onConfirm;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) => ModalOverlay(
    onDismiss: onDismiss,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: ClearListQuestion(
        total: total,
        onConfirm: onConfirm,
        onDismiss: onDismiss,
      ),
    ),
  );
}

/// Conteúdo da confirmação: título, quantos produtos saem e os dois botões empilhados em largura total.
/// Rola quando a fonte grande não cabe na tela.
class ClearListQuestion extends StatelessWidget {
  const ClearListQuestion({
    required this.total,
    required this.onConfirm,
    required this.onDismiss,
    super.key,
  });

  final int total;
  final VoidCallback onConfirm;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: ComicCard(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              UppercaseText(
                text: strings.listClearQuestion,
                style: comic.text.titleLarge,
                color: comic.colors.onSurface,
                textAlign: TextAlign.start,
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  strings.listClearCount(total),
                  style: comic.text.bodyMedium.copyWith(
                    color: comic.colors.onSurface,
                  ),
                ),
              ),
              PrimaryButton(text: strings.listClearYes, onPressed: onConfirm),
              SecondaryButton(text: strings.listClearNo, onPressed: onDismiss),
            ],
          ),
        ),
      ),
    );
  }
}
