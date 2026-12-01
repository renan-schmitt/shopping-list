import 'package:flutter/painting.dart';

/// Famílias de fonte do app (plano §4.8).
abstract final class ComicFonts {
  /// Bangers: só logo, títulos de seção e botões principais.
  static const bangers = 'Bangers';

  /// Lexend Deca negrito: lista e demais textos.
  static const lexend = 'LexendDeca';
}

/// Tamanhos em px lógicos, que o `Text` multiplica pela escala de fonte do sistema (até 200%).
///
/// Uso de cada estilo:
/// - [displayMedium]: logo "Lista de Compras"
/// - [headlineMedium]: texto do botão principal ("Terminei")
/// - [titleLarge]: título de seção
/// - [bodyLarge]: nome do produto (~28sp)
/// - [bodyMedium]: quantidade e textos de apoio maiores
/// - [labelLarge]: botões secundários
/// - [bodySmall]: textos pequenos ("Mente Alerta" acima do logo)
///
/// Caixa alta não fica aqui: é aplicada pelos componentes, mantendo o texto original no código.
class ComicTypography {
  ComicTypography(this.scaler)
    : displayLarge = _bangers(52, scaler),
      displayMedium = _bangers(46, scaler),
      displaySmall = _bangers(42, scaler),
      headlineLarge = _bangers(40, scaler),
      headlineMedium = _bangers(38, scaler),
      headlineSmall = _bangers(34, scaler),
      titleLarge = _bangers(30, scaler),
      titleMedium = _lexend(24, scaler),
      titleSmall = _lexend(22, scaler),
      bodyLarge = _lexend(28, scaler, lineHeightFactor: 1.16),
      bodyMedium = _lexend(24, scaler),
      bodySmall = _lexend(18, scaler),
      labelLarge = _lexend(22, scaler),
      labelMedium = _lexend(20, scaler),
      labelSmall = _lexend(18, scaler);

  /// A escala de fonte do sistema.
  final TextScaler scaler;

  final TextStyle displayLarge;
  final TextStyle displayMedium;
  final TextStyle displaySmall;
  final TextStyle headlineLarge;
  final TextStyle headlineMedium;
  final TextStyle headlineSmall;
  final TextStyle titleLarge;
  final TextStyle titleMedium;
  final TextStyle titleSmall;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;
  final TextStyle labelLarge;
  final TextStyle labelMedium;
  final TextStyle labelSmall;

  static const _lexendLetterSpacing = 0.04;
  static const _bangersLetterSpacing = 0.05;

  static TextStyle _bangers(double size, TextScaler scaler) => TextStyle(
    fontFamily: ComicFonts.bangers,
    fontWeight: FontWeight.w400,
    fontSize: size,
    height: 1.1,
    // Em `em`: acompanha o tamanho já ampliado pela escala do sistema.
    letterSpacing: _bangersLetterSpacing * scaler.scale(size),
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );

  static TextStyle _lexend(
    double size,
    TextScaler scaler, {
    double lineHeightFactor = 1.2,
  }) => TextStyle(
    fontFamily: ComicFonts.lexend,
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: lineHeightFactor,
    letterSpacing: _lexendLetterSpacing * scaler.scale(size),
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );
}
