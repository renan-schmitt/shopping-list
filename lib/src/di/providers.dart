import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/src/ads/ads.dart';
import 'package:lista_de_compras/src/appearance/appearance.dart';
import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/catalog/catalog_repository.dart';
import 'package:lista_de_compras/src/core/app_links.dart';
import 'package:lista_de_compras/src/core/clock.dart';
import 'package:lista_de_compras/src/data/database/app_database.dart';
import 'package:lista_de_compras/src/data/drift_learned_repositories.dart';
import 'package:lista_de_compras/src/data/drift_purchase_history_repository.dart';
import 'package:lista_de_compras/src/data/drift_shopping_list_repository.dart';
import 'package:lista_de_compras/src/data/preferences/preferences_stores.dart';
import 'package:lista_de_compras/src/data/preferences_full_version_trial.dart';
import 'package:lista_de_compras/src/data/store_premium_repository.dart';
import 'package:lista_de_compras/src/domain/add_items.dart';
import 'package:lista_de_compras/src/domain/ads_use_cases.dart';
import 'package:lista_de_compras/src/domain/calendar.dart';
import 'package:lista_de_compras/src/domain/find_same_item.dart';
import 'package:lista_de_compras/src/domain/learn_preferred_term.dart';
import 'package:lista_de_compras/src/domain/list_actions.dart';
import 'package:lista_de_compras/src/domain/observe_products.dart';
import 'package:lista_de_compras/src/domain/parse_speech.dart';
import 'package:lista_de_compras/src/domain/remember_section.dart';
import 'package:lista_de_compras/src/domain/rename_item.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';
import 'package:lista_de_compras/src/domain/rating_use_cases.dart';
import 'package:lista_de_compras/src/domain/search_products.dart';
import 'package:lista_de_compras/src/domain/suggestions.dart';
import 'package:lista_de_compras/src/domain/undo.dart';
import 'package:lista_de_compras/src/normalization/item_text_parser.dart';
import 'package:lista_de_compras/src/premium/billing_store.dart';
import 'package:lista_de_compras/src/premium/full_version_trial.dart';
import 'package:lista_de_compras/src/premium/premium_access.dart';
import 'package:lista_de_compras/src/premium/premium_repository.dart';
import 'package:lista_de_compras/src/privacy/privacy_policy.dart';
import 'package:lista_de_compras/src/rating/rating.dart';
import 'package:lista_de_compras/src/voice/voice.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Dependências do app (plano §4.2): repositórios como provedores que vivem o app todo, casos de uso
// montados a cada leitura. As integrações do celular (loja, anúncio, voz) e as preferências são
// trocadas na abertura do app (main.dart) e nos testes.

/// Preferências simples, carregadas antes de o app abrir.
final appPreferencesProvider = Provider<SharedPreferencesWithCache>(
  (ref) => throw UnimplementedError(
    'appPreferencesProvider precisa ser trocado na abertura do app',
  ),
);

/// A loja do celular (Google Play ou App Store).
final billingStoreProvider = Provider<BillingStore>(
  (ref) => throw UnimplementedError(
    'billingStoreProvider precisa ser trocado na abertura do app',
  ),
);

/// O anúncio de tela cheia da plataforma.
final interstitialAdsProvider = Provider<InterstitialAds>(
  (ref) => throw UnimplementedError(
    'interstitialAdsProvider precisa ser trocado na abertura do app',
  ),
);

/// O reconhecedor de voz da plataforma.
final voiceRecognizerProvider = Provider<VoiceRecognizer>(
  (ref) => throw UnimplementedError(
    'voiceRecognizerProvider precisa ser trocado na abertura do app',
  ),
);

/// Abre endereços no navegador do celular.
final externalLinksProvider = Provider<ExternalLinks>(
  (ref) => throw UnimplementedError(
    'externalLinksProvider precisa ser trocado na abertura do app',
  ),
);

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final dayZoneProvider = Provider<DayZone>((ref) => const SystemDayZone());

final adDaysProvider = Provider<AdDays>(
  (ref) => CalendarAdDays(ref.watch(dayZoneProvider)),
);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(),
);

final catalogIndexProvider = Provider<CatalogIndex>(
  (ref) => ref.watch(catalogRepositoryProvider).index(),
);

final shoppingListRepositoryProvider = Provider<ShoppingListRepository>(
  (ref) => DriftShoppingListRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(catalogIndexProvider),
    ref.watch(clockProvider),
  ),
);

final purchaseHistoryRepositoryProvider = Provider<PurchaseHistoryRepository>(
  (ref) => DriftPurchaseHistoryRepository(ref.watch(appDatabaseProvider)),
);

final preferredTermRepositoryProvider = Provider<PreferredTermRepository>(
  (ref) => DriftPreferredTermRepository(ref.watch(appDatabaseProvider)),
);

final sectionChoiceRepositoryProvider = Provider<SectionChoiceRepository>(
  (ref) => DriftSectionChoiceRepository(ref.watch(appDatabaseProvider)),
);

final suggestionDismissalRepositoryProvider =
    Provider<SuggestionDismissalRepository>(
      (ref) =>
          DriftSuggestionDismissalRepository(ref.watch(appDatabaseProvider)),
    );

final undoStackProvider = Provider<UndoStack>((ref) => UndoStack());

final voicePreferencesProvider = Provider<VoicePreferences>(
  (ref) => SharedVoicePreferences(ref.watch(appPreferencesProvider)),
);

final adPreferencesProvider = Provider<AdPreferences>(
  (ref) => SharedAdPreferences(ref.watch(appPreferencesProvider)),
);

final ratingPreferencesProvider = Provider<RatingPreferences>(
  (ref) => SharedRatingPreferences(ref.watch(appPreferencesProvider)),
);

/// Página do app na loja deste celular, para o pedido de avaliação; só no Android por enquanto (o app
/// ainda não está na App Store).
final storeRatingUrlProvider = Provider<String?>(
  (ref) => defaultTargetPlatform == TargetPlatform.android ? appStoreUrl : null,
);

final itemTextParserProvider = Provider<ItemTextParser>(
  (ref) => ItemTextParser(ref.watch(catalogIndexProvider)),
);

final appearancePreferencesProvider = Provider<AppearancePreferences>(
  (ref) => SharedAppearancePreferences(ref.watch(appPreferencesProvider)),
);

/// Tamanho da letra e cor de destaque escolhidos; o app abre já do jeito guardado.
final appearanceProvider = StreamProvider<AppearanceState>(
  (ref) => ref.watch(appearancePreferencesProvider).state,
);

/// Quantos dias dura o teste da versão completa (14; o build pode trocar, ver `main.dart`).
final trialDaysProvider = Provider<int>((ref) => defaultTrialDays);

/// Tamanho de um "dia" do teste: um dia de verdade; no debug, um minuto (ver `main.dart`).
final trialDayLengthProvider = Provider<Duration>(
  (ref) => const Duration(days: 1),
);

/// O teste da versão completa vale enquanto o app estiver aberto, como a compra.
final fullVersionTrialProvider = Provider<FullVersionTrial>((ref) {
  final trial = PreferencesFullVersionTrial(
    ref.watch(appPreferencesProvider),
    ref.watch(clockProvider),
    days: ref.watch(trialDaysProvider),
    dayLength: ref.watch(trialDayLengthProvider),
  );
  ref.onDispose(trial.dispose);
  return trial;
});

/// Escopo próprio do provedor: a versão completa vale enquanto o app estiver aberto.
final premiumRepositoryProvider = Provider<PremiumRepository>(
  (ref) => StorePremiumRepository(
    ref.watch(billingStoreProvider),
    ref.watch(appPreferencesProvider),
  ),
);

/// Compra ou teste: o que as telas e os anúncios consultam.
final premiumAccessProvider = Provider<PremiumAccess>((ref) {
  final access = PremiumAccess(
    ref.watch(premiumRepositoryProvider),
    ref.watch(fullVersionTrialProvider),
  );
  ref.onDispose(access.dispose);
  return access;
});

// Casos de uso

final observeListUseCaseProvider = Provider(
  (ref) => ObserveListUseCase(ref.watch(shoppingListRepositoryProvider)),
);

final observeFeaturesUseCaseProvider = Provider(
  (ref) => ObserveFeaturesUseCase(ref.watch(premiumAccessProvider)),
);

final observePremiumUseCaseProvider = Provider(
  (ref) => ObservePremiumUseCase(ref.watch(premiumAccessProvider)),
);

final observePurchasedUseCaseProvider = Provider(
  (ref) => ObservePurchasedUseCase(ref.watch(premiumAccessProvider)),
);

final observeTrialUseCaseProvider = Provider(
  (ref) => ObserveTrialUseCase(ref.watch(fullVersionTrialProvider)),
);

final startTrialUseCaseProvider = Provider(
  (ref) => StartTrialUseCase(ref.watch(fullVersionTrialProvider)),
);

final observePurchaseHistoryUseCaseProvider = Provider(
  (ref) => ObservePurchaseHistoryUseCase(
    ref.watch(purchaseHistoryRepositoryProvider),
    ref.watch(observeFeaturesUseCaseProvider),
    ref.watch(clockProvider),
    ref.watch(dayZoneProvider),
  ),
);

final observeOverdueProductsUseCaseProvider = Provider(
  (ref) => ObserveOverdueProductsUseCase(
    ref.watch(purchaseHistoryRepositoryProvider),
    ref.watch(shoppingListRepositoryProvider),
    ref.watch(suggestionDismissalRepositoryProvider),
    ref.watch(catalogIndexProvider),
    ref.watch(clockProvider),
    ref.watch(dayZoneProvider),
  ),
);

final observeUsualProductsUseCaseProvider = Provider(
  (ref) => ObserveUsualProductsUseCase(
    ref.watch(purchaseHistoryRepositoryProvider),
    ref.watch(shoppingListRepositoryProvider),
    ref.watch(preferredTermRepositoryProvider),
    ref.watch(catalogIndexProvider),
    ref.watch(clockProvider),
    ref.watch(dayZoneProvider),
  ),
);

final rememberSectionUseCaseProvider = Provider(
  (ref) => RememberSectionUseCase(
    ref.watch(catalogIndexProvider),
    ref.watch(sectionChoiceRepositoryProvider),
  ),
);

final learnPreferredTermUseCaseProvider = Provider(
  (ref) => LearnPreferredTermUseCase(
    ref.watch(catalogIndexProvider),
    ref.watch(preferredTermRepositoryProvider),
  ),
);

final acceptSuggestionUseCaseProvider = Provider(
  (ref) => AcceptSuggestionUseCase(
    ref.watch(shoppingListRepositoryProvider),
    ref.watch(rememberSectionUseCaseProvider),
    ref.watch(catalogIndexProvider),
  ),
);

final addPurchasedItemUseCaseProvider = Provider(
  (ref) => AddPurchasedItemUseCase(
    ref.watch(shoppingListRepositoryProvider),
    ref.watch(observeListUseCaseProvider),
    ref.watch(rememberSectionUseCaseProvider),
    ref.watch(catalogIndexProvider),
  ),
);

final dismissSuggestionUseCaseProvider = Provider(
  (ref) => DismissSuggestionUseCase(
    ref.watch(suggestionDismissalRepositoryProvider),
    ref.watch(clockProvider),
  ),
);

final addItemsUseCaseProvider = Provider(
  (ref) => AddItemsUseCase(
    ref.watch(shoppingListRepositoryProvider),
    ref.watch(learnPreferredTermUseCaseProvider),
    ref.watch(rememberSectionUseCaseProvider),
  ),
);

final findSameItemUseCaseProvider = Provider(
  (ref) => FindSameItemUseCase(ref.watch(shoppingListRepositoryProvider)),
);

final searchProductsUseCaseProvider = Provider(
  (ref) => SearchProductsUseCase(
    ref.watch(catalogIndexProvider),
    ref.watch(itemTextParserProvider),
    ref.watch(preferredTermRepositoryProvider),
  ),
);

final parseSpeechUseCaseProvider = Provider(
  (ref) => ParseSpeechUseCase(ref.watch(itemTextParserProvider)),
);

final parsePastedListUseCaseProvider = Provider(
  (ref) => ParsePastedListUseCase(
    ref.watch(itemTextParserProvider),
    ref.watch(catalogIndexProvider),
  ),
);

final setItemCheckedUseCaseProvider = Provider(
  (ref) => SetItemCheckedUseCase(
    ref.watch(shoppingListRepositoryProvider),
    ref.watch(undoStackProvider),
  ),
);

final editItemUseCaseProvider = Provider(
  (ref) => EditItemUseCase(
    ref.watch(shoppingListRepositoryProvider),
    ref.watch(undoStackProvider),
    ref.watch(learnPreferredTermUseCaseProvider),
    ref.watch(rememberSectionUseCaseProvider),
  ),
);

final renameItemUseCaseProvider = Provider(
  (ref) => RenameItemUseCase(ref.watch(itemTextParserProvider)),
);

final removeItemUseCaseProvider = Provider(
  (ref) => RemoveItemUseCase(
    ref.watch(shoppingListRepositoryProvider),
    ref.watch(undoStackProvider),
  ),
);

final clearListUseCaseProvider = Provider(
  (ref) => ClearListUseCase(
    ref.watch(shoppingListRepositoryProvider),
    ref.watch(undoStackProvider),
  ),
);

final finishShoppingUseCaseProvider = Provider(
  (ref) => FinishShoppingUseCase(
    ref.watch(shoppingListRepositoryProvider),
    ref.watch(undoStackProvider),
  ),
);

final undoLastActionUseCaseProvider = Provider(
  (ref) => UndoLastActionUseCase(
    ref.watch(shoppingListRepositoryProvider),
    ref.watch(undoStackProvider),
  ),
);

final getPremiumPriceUseCaseProvider = Provider(
  (ref) => GetPremiumPriceUseCase(ref.watch(premiumRepositoryProvider)),
);

final buyPremiumUseCaseProvider = Provider(
  (ref) => BuyPremiumUseCase(ref.watch(premiumRepositoryProvider)),
);

final restorePremiumUseCaseProvider = Provider(
  (ref) => RestorePremiumUseCase(ref.watch(premiumRepositoryProvider)),
);

final adsUseCasesProvider = Provider(
  (ref) => AdsUseCases(
    ref.watch(adPreferencesProvider),
    ref.watch(observeFeaturesUseCaseProvider),
    ref.watch(shoppingListRepositoryProvider),
    ref.watch(interstitialAdsProvider),
    ref.watch(clockProvider),
    ref.watch(adDaysProvider),
  ),
);

final ratingUseCasesProvider = Provider(
  (ref) => RatingUseCases(
    ref.watch(ratingPreferencesProvider),
    ref.watch(externalLinksProvider),
    ref.watch(clockProvider),
    ref.watch(adDaysProvider),
    ref.watch(storeRatingUrlProvider),
  ),
);

final observePersonalizedAdsUseCaseProvider = Provider(
  (ref) => ObservePersonalizedAdsUseCase(ref.watch(adPreferencesProvider)),
);

final setPersonalizedAdsUseCaseProvider = Provider(
  (ref) => SetPersonalizedAdsUseCase(ref.watch(adPreferencesProvider)),
);
