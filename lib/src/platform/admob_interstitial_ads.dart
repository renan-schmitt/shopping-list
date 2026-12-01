import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:lista_de_compras/src/ads/ads.dart';

/// Intersticial do AdMob (plano §3.7, #89). Na primeira vez, pergunta ao UMP se precisa pedir
/// consentimento (só onde a lei exige; no Brasil não aparece) e só então sobe o SDK, com classificação
/// máxima G e o vídeo começando sem som. Deixa um anúncio pronto para mostrar sem espera; se não há
/// anúncio pronto na hora, não mostra nada. O limite de frequência fica no bloco [adUnitId], no AdMob.
class AdMobInterstitialAds implements InterstitialAds {
  AdMobInterstitialAds({required this.adUnitId});

  final String adUnitId;
  _Sdk _sdk = _Sdk.stopped;
  _Ready? _ready;
  bool _loading = false;

  @override
  void preload({required bool personalized}) {
    switch (_sdk) {
      case _Sdk.started:
        _load(personalized: personalized);
      case _Sdk.starting:
        break;
      case _Sdk.stopped:
        _start(personalized: personalized);
    }
  }

  @override
  bool show({required bool personalized}) {
    // A chave dos Ajustes mudou depois de carregar: esse anúncio não aparece.
    final current = _ready?.personalized == personalized ? _ready : null;
    _ready = null;
    if (current == null) return false;
    current.ad.show();
    return true;
  }

  void _start({required bool personalized}) {
    _sdk = _Sdk.starting;
    final consent = ConsentInformation.instance;
    void afterConsent() {
      consent.canRequestAds().then((can) async {
        if (can) {
          await _startSdk();
          _load(personalized: personalized);
        } else {
          // Sem consentimento onde a lei exige: tenta de novo na próxima abertura.
          _sdk = _Sdk.stopped;
        }
      });
    }

    consent.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired(
        (error) => afterConsent(),
      ),
      (error) => afterConsent(),
    );
  }

  Future<void> _startSdk() async {
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(maxAdContentRating: MaxAdContentRating.g),
    );
    await MobileAds.instance.initialize();
    await MobileAds.instance.setAppMuted(true);
    _sdk = _Sdk.started;
  }

  void _load({required bool personalized}) {
    if (_loading || _ready?.personalized == personalized) return;
    _ready = null;
    _loading = true;
    InterstitialAd.load(
      adUnitId: adUnitId,
      request: AdRequest(nonPersonalizedAds: !personalized),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loading = false;
          _ready = _Ready(ad, personalized);
        },
        onAdFailedToLoad: (error) => _loading = false,
      ),
    );
  }
}

class _Ready {
  const _Ready(this.ad, this.personalized);

  final InterstitialAd ad;
  final bool personalized;
}

enum _Sdk { stopped, starting, started }
