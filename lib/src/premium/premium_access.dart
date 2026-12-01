import 'dart:async';

import 'package:lista_de_compras/src/premium/full_version_trial.dart';
import 'package:lista_de_compras/src/premium/premium_repository.dart';
import 'package:rxdart/rxdart.dart';

/// Se a versão completa está liberada agora: por compra ou pelo teste. É daqui que as telas e as
/// integrações (anúncios, histórico) perguntam; [isPurchased] só olha a compra, para a tela "Versão
/// completa" saber se ainda dá para comprar.
class PremiumAccess {
  PremiumAccess(this._repository, this._trial)
    : _hasFullVersion = BehaviorSubject.seeded(
        _repository.isPremium.value || _trial.status.value.isActive,
      ) {
    _subscription = Rx.combineLatest2<bool, TrialStatus, bool>(
      _repository.isPremium,
      _trial.status,
      (purchased, trial) => purchased || trial.isActive,
    ).distinct().listen(_hasFullVersion.add);
  }

  final PremiumRepository _repository;
  final FullVersionTrial _trial;
  final BehaviorSubject<bool> _hasFullVersion;
  late final StreamSubscription<bool> _subscription;

  /// `true` com a compra ou com o teste em andamento.
  ValueStream<bool> get hasFullVersion => _hasFullVersion.stream;

  /// `true` só com a compra.
  ValueStream<bool> get isPurchased => _repository.isPremium;

  void dispose() {
    unawaited(_subscription.cancel());
    unawaited(_hasFullVersion.close());
  }
}
