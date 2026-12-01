import 'package:flutter/material.dart';

/// Visual do estilo quadrinhos (plano §4.8): contorno grosso e sombra sólida deslocada para baixo e
/// para a direita, como o `box-shadow: 5px 5px 0` do protótipo. A sombra tem cor própria
/// ([shadowColor]): no escuro é preta, enquanto o contorno é creme.
///
/// O espaço da sombra é reservado no layout (à direita e embaixo), para ela não ser cortada nem
/// invadir o vizinho. O contorno não ocupa espaço: é desenhado por cima, na borda de dentro, e o
/// conteúdo mede a partir da borda de fora. Com [pressOffset] > 0, a face desce e a sombra visível
/// diminui, como o botão pressionado do protótipo.
class ComicBox extends StatelessWidget {
  const ComicBox({
    required this.shape,
    required this.background,
    required this.outline,
    required this.outlineWidth,
    required this.shadow,
    required this.shadowColor,
    required this.child,
    this.pressOffset = 0,
    super.key,
  });

  final OutlinedBorder shape;
  final Color background;
  final Color outline;
  final double outlineWidth;
  final double shadow;
  final Color shadowColor;
  final double pressOffset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bordered = shape.copyWith(
      side: BorderSide(color: outline, width: outlineWidth),
    );
    Widget face = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(shape: bordered),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: DecoratedBox(
          decoration: ShapeDecoration(color: background, shape: shape),
          child: child,
        ),
      ),
    );
    if (pressOffset != 0) {
      face = Transform.translate(
        offset: Offset(pressOffset, pressOffset),
        child: face,
      );
    }
    if (shadow > 0) {
      face = CustomPaint(
        painter: _ShadowPainter(shape, shadow, shadowColor),
        child: face,
      );
    }
    return Padding(
      padding: EdgeInsets.only(right: shadow, bottom: shadow),
      child: face,
    );
  }
}

class _ShadowPainter extends CustomPainter {
  const _ShadowPainter(this.shape, this.offset, this.color);

  final OutlinedBorder shape;
  final double offset;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).shift(Offset(offset, offset));
    canvas.drawPath(shape.getOuterPath(rect), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ShadowPainter old) =>
      old.shape != shape || old.offset != offset || old.color != color;
}
