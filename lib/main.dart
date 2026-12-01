import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/app.dart';
import 'package:lista_de_compras/src/data/preferences/preferences_stores.dart';
import 'package:lista_de_compras/src/di/providers.dart';
import 'package:lista_de_compras/src/platform/admob_interstitial_ads.dart';
import 'package:lista_de_compras/src/platform/debug_billing_store.dart';
import 'package:lista_de_compras/src/platform/in_app_billing_store.dart';
import 'package:lista_de_compras/src/platform/speech_voice_recognizer.dart';
import 'package:lista_de_compras/src/platform/url_external_links.dart';
import 'package:lista_de_compras/src/premium/full_version_trial.dart';
import 'package:lista_de_compras/ui/list/list_view_model.dart';

/// IDs de teste do Google: anúncios de verdade, sem cobrança nem risco para a conta do AdMob.
const _testInterstitialAndroid = 'ca-app-pub-3940256099942544/1033173712';
const _testInterstitialIos = 'ca-app-pub-3940256099942544/4411468910';

/// ID do bloco de anúncios do release, passado no build (`--dart-define=ADMOB_INTERSTITIAL_ID=...`, ver
/// docs/configurar-anuncios.md); sem ele, e sempre no debug, valem os IDs de teste.
const _releaseInterstitialId = String.fromEnvironment('ADMOB_INTERSTITIAL_ID');

/// Teste fechado (`--dart-define=FAKE_BILLING=true`): o build release usa a loja falsa, como o debug,
/// para os testadores "comprarem" a versão completa sem pagar (docs/configurar-compras.md).
const _fakeBilling = bool.fromEnvironment('FAKE_BILLING');

/// Dias do teste da versão completa (`--dart-define=TRIAL_DAYS=...`); sem o número, 14.
const _trialDays = int.fromEnvironment(
  'TRIAL_DAYS',
  defaultValue: defaultTrialDays,
);

String _interstitialId() {
  if (!kReleaseMode || _releaseInterstitialId.isEmpty) {
    return Platform.isIOS ? _testInterstitialIos : _testInterstitialAndroid;
  }
  return _releaseInterstitialId;
}

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // A abertura fica na tela até a lista carregar (#74).
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  final preferences = await createAppPreferences();
  final container = ProviderContainer(
    overrides: [
      appPreferencesProvider.overrideWithValue(preferences),
      // Debug e teste fechado: loja falsa. No debug, cada minuto conta como um dia nos anúncios e no
      // teste da versão completa.
      billingStoreProvider.overrideWith((ref) {
        if (kDebugMode || _fakeBilling) return DebugBillingStore(preferences);
        final store = InAppBillingStore();
        ref.onDispose(store.dispose);
        return store;
      }),
      trialDaysProvider.overrideWithValue(_trialDays),
      if (kDebugMode) ...[
        adDaysProvider.overrideWithValue(const DebugAdDays()),
        trialDayLengthProvider.overrideWithValue(const Duration(minutes: 1)),
      ],
      interstitialAdsProvider.overrideWithValue(
        AdMobInterstitialAds(adUnitId: _interstitialId()),
      ),
      voiceRecognizerProvider.overrideWithValue(SpeechVoiceRecognizer()),
      externalLinksProvider.overrideWithValue(const UrlExternalLinks()),
    ],
  );
  // A abertura fica na tela até a lista carregar, para não aparecer o fundo vazio antes dela (#74).
  // Precisa de um `listen`: com só `read(....future)` e ninguém ouvindo, o Riverpod 3 não entrega o
  // primeiro valor e a espera ia até o timeout (5 s de abertura no tablet).
  final loaded = Completer<void>();
  final subscription = container.listen(listUiStateProvider, (_, next) {
    if (!next.isLoading && !loaded.isCompleted) loaded.complete();
  }, fireImmediately: true);
  await loaded.future.timeout(const Duration(seconds: 5), onTimeout: () {});
  subscription.close();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ListaDeComprasApp(),
    ),
  );
  FlutterNativeSplash.remove();
}
