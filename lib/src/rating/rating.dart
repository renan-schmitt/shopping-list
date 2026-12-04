import 'package:equatable/equatable.dart';

/// O que o app lembra sobre o pedido de avaliação na loja (plano §3.10) entre uma vez e outra.
class RatingState extends Equatable {
  const RatingState({
    this.firstUse,
    this.finishedSinceAsked = 0,
    this.lastAskedAt,
    this.timesAsked = 0,
    this.rated = false,
  });

  /// Primeira vez que o app abriu depois de existir o pedido de avaliação.
  final DateTime? firstUse;

  /// Compras terminadas (Terminei sem Desfazer) desde o último pedido, ou desde sempre.
  final int finishedSinceAsked;

  /// Quando o pedido apareceu pela última vez.
  final DateTime? lastAskedAt;

  /// Quantas vezes o pedido já apareceu.
  final int timesAsked;

  /// A pessoa tocou em **Avaliar o app**: o pedido não aparece mais.
  final bool rated;

  RatingState copyWith({
    DateTime? firstUse,
    int? finishedSinceAsked,
    DateTime? lastAskedAt,
    int? timesAsked,
    bool? rated,
  }) => RatingState(
    firstUse: firstUse ?? this.firstUse,
    finishedSinceAsked: finishedSinceAsked ?? this.finishedSinceAsked,
    lastAskedAt: lastAskedAt ?? this.lastAskedAt,
    timesAsked: timesAsked ?? this.timesAsked,
    rated: rated ?? this.rated,
  );

  @override
  List<Object?> get props => [
    firstUse,
    finishedSinceAsked,
    lastAskedAt,
    timesAsked,
    rated,
  ];
}

/// Onde o [RatingState] fica guardado.
abstract interface class RatingPreferences {
  /// Muda o estado guardado e devolve como ficou.
  Future<RatingState> update(RatingState Function(RatingState) transform);
}
