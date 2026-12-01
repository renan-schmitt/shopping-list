import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lista_de_compras/ui/components/uppercase_text.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

/// Inclinação da faixa, como no protótipo (graus).
const _bannerTiltDegrees = -1.5;

/// Título de seção ("Hortifrúti", "Limpeza"): faixa preta levemente inclinada, letra Bangers clara
/// em caixa alta (plano §4.8). Nomes longos quebram a linha.
class SectionTitle extends StatelessWidget {
  const SectionTitle({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    return Transform.rotate(
      angle: _bannerTiltDegrees * math.pi / 180,
      child: ColoredBox(
        color: colors.inverseSurface,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          // Menor que os nomes dos produtos (2026-11-29): a faixa organiza, não compete com a lista.
          child: UppercaseText(
            text: text,
            style: comic.text.titleLarge.copyWith(
              fontSize: 24,
              height: 26 / 24,
            ),
            color: colors.inverseOnSurface,
            textAlign: TextAlign.start,
          ),
        ),
      ),
    );
  }
}
