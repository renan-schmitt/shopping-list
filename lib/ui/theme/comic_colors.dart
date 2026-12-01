import 'dart:ui';

/// Paleta do estilo quadrinhos (plano §4.8).
///
/// O verde-folha é a única cor de destaque. Estado nunca é indicado só por cor:
/// o riscado também usa traço e marca com ✓.
abstract final class ComicColors {
  /// Papel creme das superfícies (cartões, lista). Sem branco puro.
  static const paper = Color(0xFFFBF3DC);

  /// Fundo da tela, um tom abaixo do papel, onde vai a retícula.
  static const background = Color(0xFFF4E7C2);

  /// Tinta quase preta: texto, contornos e sombras.
  static const ink = Color(0xFF141414);

  /// Texto de produto riscado.
  static const crossedOut = Color(0xFF66625A);

  /// Linhas divisórias discretas entre produtos.
  static const divider = Color(0xFFE2D5B3);

  /// Verde-folha: topo, botões principais e marca de riscado.
  static const leafGreen = Color(0xFF2E6B3A);

  /// Texto sobre o verde-folha.
  static const onLeafGreen = Color(0xFFFFFFFF);
}

/// Paleta escura "papel invertido" (plano §4.8, decidida na #9): papel carvão sobre fundo quase preto
/// quente, tinta creme no texto e nos contornos. O verde-folha clareado segue como única cor de
/// destaque.
abstract final class ComicColorsDark {
  /// Papel carvão das superfícies.
  static const paper = Color(0xFF26231E);

  /// Fundo quase preto quente, onde vai a retícula.
  static const background = Color(0xFF14120F);

  /// Tinta creme: texto e contornos.
  static const ink = Color(0xFFF4EBD3);

  /// Sombra sólida em preto, mais escura que o fundo: dá profundidade sem parecer brilho.
  static const shadow = Color(0xFF000000);

  /// Texto de produto riscado.
  static const crossedOut = Color(0xFFA9A291);

  /// Linhas divisórias discretas entre produtos.
  static const divider = Color(0xFF433E35);

  /// Verde-folha clareado: topo, botões principais e marca de riscado.
  static const leafGreen = Color(0xFF7CC08A);

  /// Texto sobre o verde-folha clareado.
  static const onLeafGreen = Color(0xFF141414);
}
