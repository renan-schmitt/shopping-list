import 'package:flutter/material.dart';
import 'package:lista_de_compras/src/appearance/appearance.dart';
import 'package:lista_de_compras/ui/theme/comic_colors.dart';
import 'package:lista_de_compras/ui/theme/comic_typography.dart';

/// Cores do tema, com os mesmos nomes de papel do Material 3 que o app usava, mais as do estilo
/// quadrinhos que o Material não tem: a sombra sólida deslocada e os pontinhos da retícula.
@immutable
class ComicPalette {
  const ComicPalette({
    required this.background,
    required this.surface,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.primary,
    required this.onPrimary,
    required this.inverseSurface,
    required this.inverseOnSurface,
    required this.shadow,
    required this.halftoneDot,
    required this.checkMarkBackground,
    required this.scrim,
    required this.brightness,
  });

  /// Fundo da tela, onde vai a retícula.
  final Color background;

  /// Papel das superfícies.
  final Color surface;

  /// Tinta: texto.
  final Color onSurface;

  /// Texto de produto riscado e de apoio.
  final Color onSurfaceVariant;

  /// Contornos.
  final Color outline;

  /// Linhas divisórias discretas.
  final Color outlineVariant;

  /// Verde-folha.
  final Color primary;
  final Color onPrimary;

  /// Faixa dos títulos de seção.
  final Color inverseSurface;
  final Color inverseOnSurface;

  /// Sombra sólida deslocada de botões, cartões e marcas.
  final Color shadow;

  /// Pontinhos da retícula do fundo, já com a opacidade discreta.
  final Color halftoneDot;

  /// Fundo da marca redonda do produto ainda não riscado (branco no claro, 2026-11-29).
  final Color checkMarkBackground;

  /// Cortina atrás dos avisos.
  final Color scrim;
  final Brightness brightness;

  /// A paleta com a cor de destaque escolhida nos Ajustes. O verde é o padrão (plano §4.8); laranja e azul
  /// vêm do protótipo `cores-destaque.html`. No escuro, a cor é clareada e o texto por cima fica escuro,
  /// como no verde; nos dois modos, todo texto sobre o destaque e o destaque sobre o papel passam de 4,5:1.
  static ComicPalette forAccent(AccentChoice accent, {required bool dark}) {
    final base = dark ? ComicPalette.dark : ComicPalette.light;
    final (lightColor, darkColor) = switch (accent) {
      AccentChoice.green => (ComicColors.leafGreen, ComicColorsDark.leafGreen),
      AccentChoice.orange => (const Color(0xFFA8431F), const Color(0xFFEE9A72)),
      AccentChoice.blue => (const Color(0xFF1F4E9C), const Color(0xFF93B6F2)),
    };
    return base.copyWith(primary: dark ? darkColor : lightColor);
  }

  ComicPalette copyWith({Color? primary}) => ComicPalette(
    background: background,
    surface: surface,
    onSurface: onSurface,
    onSurfaceVariant: onSurfaceVariant,
    outline: outline,
    outlineVariant: outlineVariant,
    primary: primary ?? this.primary,
    onPrimary: onPrimary,
    inverseSurface: inverseSurface,
    inverseOnSurface: inverseOnSurface,
    shadow: shadow,
    halftoneDot: halftoneDot,
    checkMarkBackground: checkMarkBackground,
    scrim: scrim,
    brightness: brightness,
  );

  static final light = ComicPalette(
    background: ComicColors.background,
    surface: ComicColors.paper,
    onSurface: ComicColors.ink,
    onSurfaceVariant: ComicColors.crossedOut,
    outline: ComicColors.ink,
    outlineVariant: ComicColors.divider,
    primary: ComicColors.leafGreen,
    onPrimary: ComicColors.onLeafGreen,
    inverseSurface: ComicColors.ink,
    inverseOnSurface: ComicColors.paper,
    shadow: ComicColors.ink,
    halftoneDot: ComicColors.ink.withValues(alpha: 0.13),
    checkMarkBackground: const Color(0xFFFFFFFF),
    scrim: ComicColors.ink,
    brightness: Brightness.light,
  );

  static final dark = ComicPalette(
    background: ComicColorsDark.background,
    surface: ComicColorsDark.paper,
    onSurface: ComicColorsDark.ink,
    onSurfaceVariant: ComicColorsDark.crossedOut,
    outline: ComicColorsDark.ink,
    outlineVariant: ComicColorsDark.divider,
    primary: ComicColorsDark.leafGreen,
    onPrimary: ComicColorsDark.onLeafGreen,
    inverseSurface: ComicColorsDark.ink,
    inverseOnSurface: ComicColorsDark.paper,
    shadow: ComicColorsDark.shadow,
    halftoneDot: const Color(0xFFFFFFFF).withValues(alpha: 0.07),
    checkMarkBackground: ComicColorsDark.paper,
    scrim: ComicColorsDark.shadow,
    brightness: Brightness.dark,
  );
}

/// Medidas do estilo quadrinhos e de acessibilidade (plano §1.7 e §4.8). Usadas pelos componentes base.
@immutable
class ComicTokens {
  const ComicTokens();

  /// Contorno de elementos pequenos (rótulos, marca de riscar).
  final double thinOutline = 3;

  /// Contorno de botões, cartões e faixas.
  final double thickOutline = 4;

  /// Sombra sólida deslocada de elementos pequenos.
  final double smallShadow = 3;

  /// Sombra sólida deslocada de botões.
  final double mediumShadow = 5;

  /// Sombra sólida deslocada da folha da lista.
  final double largeShadow = 8;

  /// Deslocamento do botão ao ser pressionado.
  final double pressedOffset = 3;

  /// Área de toque mínima.
  final double minTouchTarget = 64;

  /// Altura mínima da linha de produto; cresce se o nome quebrar a linha.
  final double minRowHeight = 72;

  /// Altura dos botões principais.
  final double primaryButtonHeight = 88;

  /// Espaço entre os pontinhos da retícula do fundo.
  final double halftoneSpacing = 12;
}

/// Raios de canto do estilo quadrinhos (dp).
abstract final class ComicShapes {
  static const extraSmall = 8.0;
  static const small = 14.0;
  static const medium = 18.0;
  static const large = 28.0;
  static const extraLarge = 32.0;

  static BorderRadius radius(double value) => BorderRadius.circular(value);

  static const mediumShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(medium)),
  );
  static const smallShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(small)),
  );
  static const largeShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(large)),
  );
}

/// Tudo do tema do app: paleta, medidas e tipografia. Acesso por `context.comic`.
@immutable
class ComicTheme extends ThemeExtension<ComicTheme> {
  const ComicTheme({
    required this.colors,
    required this.tokens,
    required this.text,
  });

  final ComicPalette colors;
  final ComicTokens tokens;
  final ComicTypography text;

  @override
  ComicTheme copyWith({
    ComicPalette? colors,
    ComicTokens? tokens,
    ComicTypography? text,
  }) => ComicTheme(
    colors: colors ?? this.colors,
    tokens: tokens ?? this.tokens,
    text: text ?? this.text,
  );

  @override
  ComicTheme lerp(ComicTheme? other, double t) =>
      t < 0.5 ? this : (other ?? this);
}

extension ComicThemeContext on BuildContext {
  ComicTheme get comic => Theme.of(this).extension<ComicTheme>()!;
}

/// O tema do app: segue o modo escuro do sistema (paleta "papel invertido", plano §4.8). Montado
/// dentro do `MaterialApp.builder`, onde já se conhece a escala de fonte do sistema: a tipografia usa
/// ela para o espaçamento entre letras (em `em`) acompanhar o tamanho da letra.
ThemeData buildComicThemeData(
  BuildContext context, {
  Brightness? brightness,
  AccentChoice accent = AccentChoice.green,
}) {
  final media = MediaQuery.of(context);
  final dark = (brightness ?? media.platformBrightness) == Brightness.dark;
  final colors = ComicPalette.forAccent(accent, dark: dark);
  final typography = ComicTypography(media.textScaler);
  final scheme = ColorScheme(
    brightness: colors.brightness,
    primary: colors.primary,
    onPrimary: colors.onPrimary,
    primaryContainer: colors.primary,
    onPrimaryContainer: colors.onPrimary,
    secondary: colors.onSurface,
    onSecondary: colors.surface,
    error: const Color(0xFFB3261E),
    onError: const Color(0xFFFFFFFF),
    surface: colors.surface,
    onSurface: colors.onSurface,
    onSurfaceVariant: colors.onSurfaceVariant,
    outline: colors.outline,
    outlineVariant: colors.outlineVariant,
    inverseSurface: colors.inverseSurface,
    onInverseSurface: colors.inverseOnSurface,
    scrim: colors.scrim,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.background,
    canvasColor: colors.background,
    splashFactory: NoSplash.splashFactory,
    fontFamily: ComicFonts.lexend,
    extensions: [
      ComicTheme(colors: colors, tokens: const ComicTokens(), text: typography),
    ],
  );
}
