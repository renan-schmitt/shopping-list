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

/// Ícone da seção do catálogo (plano §4.4), dos SVG Fluent de `catalog/fluent-svg/`. Decorativo: o
/// nome da seção vem ao lado. Os produtos não têm imagem (2026-12-06).
class SectionIconImage extends StatelessWidget {
  const SectionIconImage(this.icon, {required this.size, super.key});

  /// Pasta do ícone Fluent ([CatalogSection.icon]).
  final String icon;
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'catalog/fluent-svg/$icon.svg',
    width: size,
    height: size,
  );
}
