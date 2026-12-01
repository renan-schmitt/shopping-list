import 'package:flutter/material.dart';

/// Contorno da letra em proporção ao tamanho da fonte (1,5px em 38px no protótipo).
const _letterOutlineRatio = 0.08;

/// Sombra da letra em proporção ao tamanho da fonte (2px em 38px no protótipo).
const _letterShadowRatio = 0.055;

/// Luminância a partir da qual a letra é considerada clara.
const _lightLetterLuminance = 0.5;

/// Letra clara pede contorno escuro; letra escura dispensa contorno.
Color? letterOutlineFor(Color letter, Color outline) =>
    letter.computeLuminance() > _lightLetterLuminance ? outline : null;

/// Texto curto em caixa alta (plano §4.8; guia, princípio 9). As maiúsculas são só visuais: o texto
/// fica em caixa normal no código.
///
/// Com [letterOutline], a letra ganha contorno e sombra na cor dada (logo e botão principal do
/// protótipo).
class UppercaseText extends StatelessWidget {
  const UppercaseText({
    required this.text,
    required this.style,
    required this.color,
    this.textAlign = TextAlign.center,
    this.letterOutline,
    super.key,
  });

  final String text;
  final TextStyle style;
  final Color color;
  final TextAlign textAlign;
  final Color? letterOutline;

  @override
  Widget build(BuildContext context) {
    final visible = text.toUpperCase();
    final outline = letterOutline;
    return Stack(
      alignment: textAlign == TextAlign.start
          ? AlignmentDirectional.centerStart
          : Alignment.center,
      children: [
        if (outline != null)
          Builder(
            builder: (context) {
              final fontSizePx = MediaQuery.textScalerOf(context)
                  .scale(style.fontSize!);
              return Text(
                visible,
                textAlign: textAlign,
                style: style.copyWith(
                  foreground: Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = fontSizePx * _letterOutlineRatio
                    ..strokeJoin = StrokeJoin.round
                    ..color = outline,
                  shadows: [
                    Shadow(
                      color: outline,
                      offset: Offset(
                        fontSizePx * _letterShadowRatio,
                        fontSizePx * _letterShadowRatio,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        Text(
          visible,
          textAlign: textAlign,
          style: style.copyWith(color: color),
        ),
      ],
    );
  }
}
