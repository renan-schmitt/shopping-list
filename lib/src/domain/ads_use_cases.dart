import 'package:lista_de_compras/src/ads/ads.dart';
import 'package:lista_de_compras/src/core/clock.dart';
import 'package:lista_de_compras/src/domain/observe_products.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';
import 'package:lista_de_compras/src/premium/feature.dart';

/// Anúncios da versão grátis (plano §3.7, #89): intersticiais nos momentos de pausa, nunca durante a
/// compra (com produto riscado), nunca na primeira semana e nunca com a versão completa.
///
/// A primeira semana conta da primeira vez que o app abre. A partir do 7º dia, na primeira vez que a
/// pessoa abre o app sem produto riscado, aparece o aviso "A partir de amanhã…", uma vez só; os
/// anúncios começam no dia seguinte ao aviso, para o "amanhã" ser verdade mesmo se a pessoa ficou dias
/// sem abrir. O limite de 1 a cada 5 minutos e 5 por dia fica no bloco do AdMob, não aqui.
class AdsUseCases {
  const AdsUseCases(
    this._preferences,
    this._features,
    this._list,
    this._ads,
    this._clock,
    this._days,
  );

  /// Dia do aviso do fim da primeira semana, contando a primeira vez que o app abriu como dia 1.
  static const weekNoticeDay = 7;

  final AdPreferences _preferences;
  final ObserveFeaturesUseCase _features;
  final ShoppingListRepository _list;
  final InterstitialAds _ads;
  final Clock _clock;
  final AdDays _days;

  /// O app abriu (ou voltou para a frente): começa a contar a primeira semana e, se já pode haver
  /// anúncio, deixa um pronto. Devolve se o aviso do fim da primeira semana deve aparecer agora; quem
  /// mostra chama [onWeekNoticeShown].
  Future<bool> onAppOpened() async {
    final now = _clock.now();
    final state = await _preferences.update(
      (it) => it.firstUse == null ? it.copyWith(firstUse: now) : it,
    );
    if (_hasNoAds()) return false;
    if (_adsStarted(state, now)) {
      _ads.preload(personalized: state.personalized);
      return false;
    }
    return _weekNoticeDue(state, now) && !await _isShopping();
  }

  /// O aviso do fim da primeira semana apareceu: não aparece de novo, e os anúncios começam amanhã.
  Future<void> onWeekNoticeShown() async {
    final now = _clock.now();
    await _preferences.update(
      (it) => it.weekNoticeShownAt == null
          ? it.copyWith(weekNoticeShownAt: now)
          : it,
    );
  }

  /// Conta o [moment] e devolve se chegou a vez do anúncio (a cada [AdMoment.every]). Na vez, o
  /// contador volta a zero mesmo que o anúncio não possa aparecer: é "a cada 3", ao pé da letra.
  Future<bool> count(AdMoment moment) async {
    if (_hasNoAds()) return false;
    var due = false;
    await _preferences.update((state) {
      final count = (state.counts[moment] ?? 0) + 1;
      due = count >= AdMoment.every;
      return state.copyWith(counts: {...state.counts, moment: due ? 0 : count});
    });
    return due;
  }

  /// Se um anúncio pode aparecer agora: versão grátis, depois da primeira semana e sem produto
  /// riscado. Conferir antes do **Desfazer**: os riscados que ele devolve não são "estar comprando".
  Future<bool> canShow() async {
    if (_hasNoAds()) return false;
    return _adsStarted(await _preferences.state.first, _clock.now()) &&
        !await _isShopping();
  }

  /// Mostra o anúncio pronto, se houver, e já deixa o próximo carregando.
  Future<void> show() async {
    final personalized = (await _preferences.state.first).personalized;
    _ads.show(personalized: personalized);
    _ads.preload(personalized: personalized);
  }

  bool _hasNoAds() => _features.current().isUnlocked(Feature.noAds);

  bool _weekNoticeDue(AdState state, DateTime now) {
    final firstUse = state.firstUse;
    if (firstUse == null) return false;
    return state.weekNoticeShownAt == null &&
        _days.dayOf(now) - _days.dayOf(firstUse) >= weekNoticeDay - 1;
  }

  Future<bool> _isShopping() async {
    final sections = await _list.observeSections().first;
    return sections.any((section) => section.items.any((item) => item.checked));
  }

  bool _adsStarted(AdState state, DateTime now) {
    final shownAt = state.weekNoticeShownAt;
    return shownAt != null && _days.dayOf(now) > _days.dayOf(shownAt);
  }
}

/// Chave "Anúncios do meu interesse" dos Ajustes (plano §3.7); ligada por padrão.
class ObservePersonalizedAdsUseCase {
  const ObservePersonalizedAdsUseCase(this._preferences);

  final AdPreferences _preferences;

  Stream<bool> call() =>
      _preferences.state.map((state) => state.personalized).distinct();
}

/// Liga ou desliga a chave "Anúncios do meu interesse". Desligada, o app pede só anúncios não
/// personalizados; um anúncio que já estava pronto com a outra escolha não aparece.
class SetPersonalizedAdsUseCase {
  const SetPersonalizedAdsUseCase(this._preferences);

  final AdPreferences _preferences;

  Future<void> call({required bool personalized}) async {
    await _preferences.update(
      (state) => state.copyWith(personalized: personalized),
    );
  }
}
