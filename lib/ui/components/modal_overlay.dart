import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:lista_de_compras/ui/components/back_handler.dart';

/// Quanto o fundo escurece atrás de um aviso ou pergunta (2026-11-25).
const backdropDim = 0.5;

/// Quanto o fundo desfoca atrás de um aviso ou pergunta (sigma do desfoque, em px lógicos).
const backdropBlurSigma = 9.7;

/// Aviso ou pergunta que abre por cima da tela (2026-11-25): escurece ([backdropDim]) e desfoca o que
/// está atrás, para a caixa da frente não se misturar com a tela de baixo, e trava o toque em tudo que
/// está atrás. Tocar fora da caixa ([dismissOnOutsideTap]) ou no voltar do celular chama [onDismiss].
/// A caixa fica no meio, em largura total, e rola quando a fonte grande não cabe na tela.
class ModalOverlay extends StatelessWidget {
  const ModalOverlay({
    required this.onDismiss,
    required this.child,
    this.dismissOnOutsideTap = true,
    this.bottomInset = 0,
    super.key,
  });

  final VoidCallback onDismiss;
  final bool dismissOnOutsideTap;

  /// Espaço embaixo para o teclado, quando ele está aberto.
  final double bottomInset;
  final Widget child;

  @override
  Widget build(BuildContext context) => BackHandler(
    onBack: onDismiss,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 150),
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: dismissOnOutsideTap ? onDismiss : null,
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(
                sigmaX: backdropBlurSigma,
                sigmaY: backdropBlurSigma,
              ),
              child: ColoredBox(
                color: Colors.black.withValues(alpha: backdropDim),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(child: child),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
