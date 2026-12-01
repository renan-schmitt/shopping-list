import 'package:flutter/material.dart';

/// Contorno que não ocupa espaço (como o `border` do Compose): é desenhado por cima, na borda de
/// dentro, e o [child] mede a partir da borda de fora.
class Outlined extends StatelessWidget {
  const Outlined({
    required this.color,
    required this.width,
    required this.radius,
    required this.child,
    super.key,
  });

  final Color color;
  final double width;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: ShapeDecoration(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: color, width: width),
      ),
    ),
    child: child,
  );
}
