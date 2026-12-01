import 'package:flutter/material.dart';
import 'package:lista_de_compras/ui/components/comic_box.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

/// Cartão do estilo quadrinhos: papel creme, contorno grosso e sombra sólida grande (plano §4.8).
/// Base da folha da lista e de painéis.
class ComicCard extends StatelessWidget {
  const ComicCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    return ComicBox(
      shape: ComicShapes.largeShape,
      background: comic.colors.surface,
      outline: comic.colors.outline,
      outlineWidth: comic.tokens.thickOutline,
      shadow: comic.tokens.largeShadow,
      shadowColor: comic.colors.shadow,
      child: child,
    );
  }
}
