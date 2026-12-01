import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';

/// Ícone de botão (os traços grossos de `assets/icons/`), pintado com [color]; sem [color], mantém
/// as cores do arquivo. Sempre decorativo: o nome do botão vem ao lado (CLAUDE.md).
class AppIcon extends StatelessWidget {
  const AppIcon(String name, {this.color, this.size = 30, super.key})
    : path = 'assets/icons/$name.svg';

  /// Ícone de qualquer SVG dos assets, que mantém as cores dele.
  const AppIcon.asset(this.path, {this.size = 30, super.key}) : color = null;

  /// Caminho do SVG nos assets.
  final String path;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    path,
    width: size,
    height: size,
    colorFilter: color == null
        ? null
        : ColorFilter.mode(color!, BlendMode.srcIn),
  );
}

/// Ícone do produto ou da seção do catálogo (plano §4.4), dos SVG de `catalog/`. Decorativo: o nome
/// do produto vem ao lado.
class CatalogIconImage extends StatelessWidget {
  const CatalogIconImage(
    this.icon, {
    required this.size,
    this.opacity = 1,
    super.key,
  });

  final CatalogIcon icon;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final path = switch (icon) {
      FluentIcon(:final name) => 'catalog/fluent-svg/$name.svg',
      OwnIcon(:final id) => 'catalog/own-icons/$id.svg',
    };
    final image = SvgPicture.asset(path, width: size, height: size);
    return opacity == 1 ? image : Opacity(opacity: opacity, child: image);
  }
}
