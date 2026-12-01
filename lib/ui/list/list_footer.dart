import 'package:flutter/material.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/ui/components/buttons.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Largura a partir da qual "Adicionar" e "Terminei" ficam lado a lado (2026-11-29), com a letra a
/// 100%. Cresce junto com a letra do sistema, para o nome nunca quebrar no meio da palavra (#140).
const _sideBySideMinWidth = 560.0;

/// Rodapé que se adapta (#52, plano §1.1). Antes de riscar: só o botão grande "Adicionar". Depois do
/// primeiro risco: "Adicionar" menor em cima e o "Terminei" grande embaixo, perto do polegar, com
/// quantos faltam. No celular em pé, os dois empilhados em largura total (plano §2, item 12); com
/// [_sideBySideMinWidth] ou mais (tablet, celular deitado), lado a lado, na mesma altura, com o
/// "Terminei" à direita (2026-11-29).
class ListFooter extends StatelessWidget {
  const ListFooter({
    required this.isShopping,
    required this.remaining,
    required this.onAdd,
    required this.onFinish,
    super.key,
  });

  final bool isShopping;
  final int remaining;
  final VoidCallback onAdd;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    const addIcon = StrokeIcon('ic_add');
    final addText = strings.listAdd;
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 4,
        bottom: MediaQuery.paddingOf(context).bottom + 16,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (!isShopping) {
            return SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                text: addText,
                onPressed: onAdd,
                icon: addIcon,
              ),
            );
          }
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final minWidth =
              _sideBySideMinWidth * (textScale < 1 ? 1 : textScale);
          if (constraints.maxWidth >= minWidth) {
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  Expanded(
                    child: SecondaryButton(
                      text: addText,
                      onPressed: onAdd,
                      icon: addIcon,
                    ),
                  ),
                  Expanded(
                    child: _FinishButton(
                      remaining: remaining,
                      onFinish: onFinish,
                    ),
                  ),
                ],
              ),
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              SecondaryButton(text: addText, onPressed: onAdd, icon: addIcon),
              _FinishButton(remaining: remaining, onFinish: onFinish),
            ],
          );
        },
      ),
    );
  }
}

class _FinishButton extends StatelessWidget {
  const _FinishButton({required this.remaining, required this.onFinish});

  final int remaining;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return PrimaryButton(
      text: strings.listFinish,
      supportingText: remaining == 0
          ? strings.listNothingRemaining
          : strings.listRemaining(remaining),
      onPressed: onFinish,
    );
  }
}

/// Mantém a tela acesa enquanto está na árvore (plano §1.7): só enquanto a janela mostra esta tela.
class KeepScreenOn extends StatefulWidget {
  const KeepScreenOn({required this.child, super.key});

  final Widget child;

  @override
  State<KeepScreenOn> createState() => _KeepScreenOnState();
}

class _KeepScreenOnState extends State<KeepScreenOn> {
  @override
  void initState() {
    super.initState();
    // Sem o plugin (ex.: nos testes), a tela só não fica acesa.
    WakelockPlus.enable().ignore();
  }

  @override
  void dispose() {
    WakelockPlus.disable().ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
