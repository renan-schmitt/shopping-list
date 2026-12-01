import 'package:equatable/equatable.dart';
import 'package:rxdart/rxdart.dart';

/// Tamanho da letra do app, escolhido nos Ajustes (2026-12-01). Vale **em cima** do tamanho de letra
/// do sistema: [factor] multiplica o que o celular já usa, sem passar de 200% no total.
enum FontSizeChoice {
  small(0.75),
  normal(1),
  large(1.25),
  extraLarge(1.5);

  const FontSizeChoice(this.factor);

  final double factor;
}

/// Cor de destaque do app, escolhida nos Ajustes (protótipo `cores-destaque.html`). Só muda o destaque
/// (topo, botões principais, marca de riscado); o contraste é conferido nas duas paletas, clara e escura.
enum AccentChoice { green, orange, blue }

/// Como o app está ajustado: tamanho da letra e cor de destaque.
class AppearanceState extends Equatable {
  const AppearanceState({
    this.fontSize = FontSizeChoice.normal,
    this.accent = AccentChoice.green,
  });

  final FontSizeChoice fontSize;
  final AccentChoice accent;

  AppearanceState copyWith({FontSizeChoice? fontSize, AccentChoice? accent}) =>
      AppearanceState(
        fontSize: fontSize ?? this.fontSize,
        accent: accent ?? this.accent,
      );

  @override
  List<Object?> get props => [fontSize, accent];
}

/// Onde ficam o tamanho da letra e a cor escolhidos (no celular, plano §4.3).
abstract interface class AppearancePreferences {
  /// Começa com o que ficou guardado, então o app já abre do jeito certo.
  ValueStream<AppearanceState> get state;

  Future<void> update(AppearanceState Function(AppearanceState) transform);
}
