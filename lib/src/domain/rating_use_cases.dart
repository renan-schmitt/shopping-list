import 'package:lista_de_compras/src/ads/ads.dart';
import 'package:lista_de_compras/src/core/clock.dart';
import 'package:lista_de_compras/src/privacy/privacy_policy.dart';
import 'package:lista_de_compras/src/rating/rating.dart';

/// Pedido de avaliação na loja (plano §3.10, 2026-12-04): um aviso do próprio app, depois do **Certo**
/// no aviso do Terminei, com **Avaliar o app** (abre a página do app na loja) e **Agora não**.
///
/// Só a partir de [minDays] dias de uso e [minFinished] compras terminadas. Depois de **Agora não**,
/// volta só passados [daysBetween] dias e mais [minFinished] compras; no máximo [maxTimes] vezes. Depois
/// de **Avaliar o app**, nunca mais. Vale na versão grátis e na completa. Os dias são os mesmos dos
/// anúncios ([AdDays]): no debug, um minuto vale um dia.
class RatingUseCases {
  const RatingUseCases(
    this._preferences,
    this._links,
    this._clock,
    this._days,
    this._storeUrl,
  );

  static const minDays = 14;
  static const minFinished = 3;
  static const daysBetween = 60;
  static const maxTimes = 3;

  final RatingPreferences _preferences;
  final ExternalLinks _links;
  final Clock _clock;
  final AdDays _days;

  /// Página do app na loja deste celular; `null` onde o app ainda não está numa loja (iPhone).
  final String? _storeUrl;

  /// O app abriu: começa a contar os dias de uso.
  Future<void> onAppOpened() async {
    final now = _clock.now();
    await _preferences.update(
      (it) => it.firstUse == null ? it.copyWith(firstUse: now) : it,
    );
  }

  /// O aviso do Terminei saiu sem **Desfazer**: conta a compra e devolve se o pedido deve aparecer
  /// agora. Quem mostra chama [onAsked].
  Future<bool> onFinished() async {
    final state = await _preferences.update(
      (it) => it.copyWith(finishedSinceAsked: it.finishedSinceAsked + 1),
    );
    return _isDue(state, _days.dayOf(_clock.now()));
  }

  /// O pedido apareceu: a contagem de compras recomeça.
  Future<void> onAsked() async {
    final now = _clock.now();
    await _preferences.update(
      (it) => it.copyWith(
        lastAskedAt: now,
        timesAsked: it.timesAsked + 1,
        finishedSinceAsked: 0,
      ),
    );
  }

  /// **Avaliar o app**: abre a página do app na loja, e o pedido não aparece mais.
  Future<void> rate() async {
    await _preferences.update((it) => it.copyWith(rated: true));
    final url = _storeUrl;
    if (url != null) await _links.open(url);
  }

  bool _isDue(RatingState state, int today) {
    final firstUse = state.firstUse;
    if (_storeUrl == null || firstUse == null) return false;
    if (state.rated || state.timesAsked >= maxTimes) return false;
    if (state.finishedSinceAsked < minFinished) return false;
    if (today - _days.dayOf(firstUse) < minDays) return false;
    final lastAskedAt = state.lastAskedAt;
    return lastAskedAt == null ||
        today - _days.dayOf(lastAskedAt) >= daysBetween;
  }
}
