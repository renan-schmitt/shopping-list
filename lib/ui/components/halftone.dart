import 'package:flutter/material.dart';

/// Raio do pontinho em proporção ao espaço entre eles (1,4px em 12px no protótipo).
const _dotRadiusRatio = 0.12;

/// Fundo com retícula de pontinhos do estilo quadrinhos (plano §4.8), desenhada por trás do
/// conteúdo. [color] já vem com a opacidade discreta (`ComicPalette.halftoneDot`).
class Halftone extends StatelessWidget {
  const Halftone({
    required this.color,
    required this.spacing,
    required this.child,
    super.key,
  });

  final Color color;
  final double spacing;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _HalftonePainter(color, spacing), child: child);
}

class _HalftonePainter extends CustomPainter {
  const _HalftonePainter(this.color, this.spacing);

  final Color color;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = spacing * _dotRadiusRatio;
    final paint = Paint()..color = color;
    for (var y = spacing / 2; y < size.height; y += spacing) {
      for (var x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_HalftonePainter old) =>
      old.color != color || old.spacing != spacing;
}
