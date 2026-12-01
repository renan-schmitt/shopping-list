import 'package:lista_de_compras/src/domain/observe_products.dart';
import 'package:lista_de_compras/src/premium/feature.dart';

/// O que está liberado agora: ponto único para as telas e integrações perguntarem por uma
/// funcionalidade, e não por "é premium?". Quem tem a versão completa ganha tudo de [Feature], de hoje
/// e do futuro (plano §5).
class Features {
  const Features._(this._unlocked);

  /// Versão grátis: nada de [Feature] liberado.
  static const free = Features._({});

  /// Versão completa: tudo de [Feature].
  static final complete = Features._(Feature.values.toSet());

  static Features of(bool isPremium) => isPremium ? complete : free;

  final Set<Feature> _unlocked;

  bool isUnlocked(Feature feature) => _unlocked.contains(feature);

  /// Quantos dias de "O que já comprei" mostrar; `null` é tudo.
  int? get historyDays => isUnlocked(Feature.fullHistory)
      ? null
      : ObservePurchaseHistoryUseCase.freeHistoryDays;

  @override
  bool operator ==(Object other) =>
      other is Features &&
      other._unlocked.length == _unlocked.length &&
      other._unlocked.containsAll(_unlocked);

  @override
  int get hashCode => Object.hashAllUnordered(_unlocked);

  @override
  String toString() => 'Features($_unlocked)';
}
