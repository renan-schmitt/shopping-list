import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_strings_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppStrings
/// returned by `AppStrings.of(context)`.
///
/// Applications need to include `AppStrings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppStrings.localizationsDelegates,
///   supportedLocales: AppStrings.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppStrings.supportedLocales
/// property.
abstract class AppStrings {
  AppStrings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings)!;
  }

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('pt')];

  /// No description provided for @appName.
  ///
  /// In pt, this message translates to:
  /// **'Lista de Compras'**
  String get appName;

  /// No description provided for @backToList.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get backToList;

  /// No description provided for @undo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get undo;

  /// No description provided for @noticeDismiss.
  ///
  /// In pt, this message translates to:
  /// **'Certo'**
  String get noticeDismiss;

  /// No description provided for @listTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lista de Compras'**
  String get listTitle;

  /// No description provided for @appFamilyName.
  ///
  /// In pt, this message translates to:
  /// **'Mente Alerta'**
  String get appFamilyName;

  /// No description provided for @listEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Toque em <b>Adicionar</b> para começar sua lista.'**
  String get listEmpty;

  /// No description provided for @listBoughtSection.
  ///
  /// In pt, this message translates to:
  /// **'Já peguei'**
  String get listBoughtSection;

  /// No description provided for @listAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get listAdd;

  /// No description provided for @listFinish.
  ///
  /// In pt, this message translates to:
  /// **'Terminei'**
  String get listFinish;

  /// No description provided for @listRemaining.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{Falta {count}} other{Faltam {count}}}'**
  String listRemaining(int count);

  /// No description provided for @listNothingRemaining.
  ///
  /// In pt, this message translates to:
  /// **'Não falta nada'**
  String get listNothingRemaining;

  /// No description provided for @listFinishedAll.
  ///
  /// In pt, this message translates to:
  /// **'Pronto!'**
  String get listFinishedAll;

  /// No description provided for @listFinishedRemaining.
  ///
  /// In pt, this message translates to:
  /// **'Pronto!\n\n{count, plural, one{Ficou {count} na lista} other{Ficaram {count} na lista}}\n\npara a próxima vez.'**
  String listFinishedRemaining(int count);

  /// No description provided for @listChange.
  ///
  /// In pt, this message translates to:
  /// **'Alterar a lista'**
  String get listChange;

  /// No description provided for @listHistory.
  ///
  /// In pt, this message translates to:
  /// **'O que já comprei'**
  String get listHistory;

  /// No description provided for @listFullVersion.
  ///
  /// In pt, this message translates to:
  /// **'Versão completa'**
  String get listFullVersion;

  /// No description provided for @listSettings.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes'**
  String get listSettings;

  /// No description provided for @weekNotice.
  ///
  /// In pt, this message translates to:
  /// **'A partir de amanhã, o app continua de graça, com alguns anúncios. Se preferir sem anúncios, tem a versão completa.'**
  String get weekNotice;

  /// No description provided for @weekNoticeFullVersion.
  ///
  /// In pt, this message translates to:
  /// **'Conhecer a versão completa'**
  String get weekNoticeFullVersion;

  /// No description provided for @rateAppNotice.
  ///
  /// In pt, this message translates to:
  /// **'Está gostando do app? Sua avaliação na Play Store ajuda outras pessoas a conhecer o app.'**
  String get rateAppNotice;

  /// No description provided for @rateAppNoticeRate.
  ///
  /// In pt, this message translates to:
  /// **'Avaliar o app'**
  String get rateAppNoticeRate;

  /// No description provided for @rateAppNoticeLater.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get rateAppNoticeLater;

  /// No description provided for @suggestionQuestion.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, one{Faz {days} dia que você comprou {name}. Está faltando?} other{Faz {days} dias que você comprou {name}. Está faltando?}}'**
  String suggestionQuestion(int days, String name);

  /// No description provided for @suggestionAccept.
  ///
  /// In pt, this message translates to:
  /// **'Sim, pôr na lista'**
  String get suggestionAccept;

  /// No description provided for @suggestionDismiss.
  ///
  /// In pt, this message translates to:
  /// **'Não'**
  String get suggestionDismiss;

  /// No description provided for @listShare.
  ///
  /// In pt, this message translates to:
  /// **'Enviar'**
  String get listShare;

  /// No description provided for @shareListTitle.
  ///
  /// In pt, this message translates to:
  /// **'*Lista de compras*'**
  String get shareListTitle;

  /// No description provided for @shareListSection.
  ///
  /// In pt, this message translates to:
  /// **'*{name}*'**
  String shareListSection(String name);

  /// No description provided for @shareListItem.
  ///
  /// In pt, this message translates to:
  /// **'- {name}'**
  String shareListItem(String name);

  /// No description provided for @shareListItemWithQuantity.
  ///
  /// In pt, this message translates to:
  /// **'- {name} ({quantity})'**
  String shareListItemWithQuantity(String name, String quantity);

  /// No description provided for @shareListApp.
  ///
  /// In pt, this message translates to:
  /// **'Mente Alerta - Lista de Compras'**
  String get shareListApp;

  /// No description provided for @listChangeHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque no produto que quer mudar.'**
  String get listChangeHint;

  /// No description provided for @listClear.
  ///
  /// In pt, this message translates to:
  /// **'Jogar a lista fora'**
  String get listClear;

  /// No description provided for @listClearQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Jogar a lista fora?'**
  String get listClearQuestion;

  /// No description provided for @listClearCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{O produto será tirado.} other{Os {count} produtos serão tirados.}}'**
  String listClearCount(int count);

  /// No description provided for @listClearYes.
  ///
  /// In pt, this message translates to:
  /// **'Sim, jogar fora'**
  String get listClearYes;

  /// No description provided for @listClearNo.
  ///
  /// In pt, this message translates to:
  /// **'Não'**
  String get listClearNo;

  /// No description provided for @listCleared.
  ///
  /// In pt, this message translates to:
  /// **'A lista foi jogada fora.'**
  String get listCleared;

  /// No description provided for @listItemRemoved.
  ///
  /// In pt, this message translates to:
  /// **'{name} saiu da lista.'**
  String listItemRemoved(String name);

  /// No description provided for @listItemNameWithDetail.
  ///
  /// In pt, this message translates to:
  /// **'{name} {detail}'**
  String listItemNameWithDetail(String name, String detail);

  /// No description provided for @addSearchLabel.
  ///
  /// In pt, this message translates to:
  /// **'Digite o que quer comprar:'**
  String get addSearchLabel;

  /// No description provided for @addFound.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar na lista de compras'**
  String get addFound;

  /// No description provided for @addAddedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Adicionados'**
  String get addAddedTitle;

  /// No description provided for @addUsualTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você costuma comprar'**
  String get addUsualTitle;

  /// No description provided for @addNothingFound.
  ///
  /// In pt, this message translates to:
  /// **'Não achei esse produto. Pode pôr assim mesmo:'**
  String get addNothingFound;

  /// No description provided for @addUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Pôr “{text}” na lista'**
  String addUnknown(String text);

  /// No description provided for @addAdded.
  ///
  /// In pt, this message translates to:
  /// **'Adicionado: {name}.'**
  String addAdded(String name);

  /// No description provided for @addAlreadyThere.
  ///
  /// In pt, this message translates to:
  /// **'{name} já está na lista. Quer mais um?'**
  String addAlreadyThere(String name);

  /// No description provided for @addMoreOne.
  ///
  /// In pt, this message translates to:
  /// **'Sim, mais um'**
  String get addMoreOne;

  /// No description provided for @addKeepAsIs.
  ///
  /// In pt, this message translates to:
  /// **'Não'**
  String get addKeepAsIs;

  /// No description provided for @addAddedAgain.
  ///
  /// In pt, this message translates to:
  /// **'Adicionado de novo: {name}.'**
  String addAddedAgain(String name);

  /// No description provided for @addSpeak.
  ///
  /// In pt, this message translates to:
  /// **'Falar'**
  String get addSpeak;

  /// No description provided for @addSpeakHint.
  ///
  /// In pt, this message translates to:
  /// **'Segure para falar:'**
  String get addSpeakHint;

  /// No description provided for @addVoiceNotice.
  ///
  /// In pt, this message translates to:
  /// **'Para você falar os produtos, o app precisa usar o microfone. Para entender o que você fala, o celular pode enviar o som ao Google.'**
  String get addVoiceNotice;

  /// No description provided for @addVoiceNoticeYes.
  ///
  /// In pt, this message translates to:
  /// **'Usar o microfone'**
  String get addVoiceNoticeYes;

  /// No description provided for @addVoiceNoticeNo.
  ///
  /// In pt, this message translates to:
  /// **'Escrever'**
  String get addVoiceNoticeNo;

  /// No description provided for @addVoiceListening.
  ///
  /// In pt, this message translates to:
  /// **'Estou ouvindo. Pode falar.'**
  String get addVoiceListening;

  /// No description provided for @addVoiceDone.
  ///
  /// In pt, this message translates to:
  /// **'Terminei'**
  String get addVoiceDone;

  /// No description provided for @addVoiceNotUnderstood.
  ///
  /// In pt, this message translates to:
  /// **'Não entendi. Pode falar de novo?'**
  String get addVoiceNotUnderstood;

  /// No description provided for @addVoiceNoInternet.
  ///
  /// In pt, this message translates to:
  /// **'Sem internet, não consigo ouvir agora. Você pode escrever.'**
  String get addVoiceNoInternet;

  /// No description provided for @addVoiceNoMicrophone.
  ///
  /// In pt, this message translates to:
  /// **'Sem o microfone, não consigo ouvir. Você pode escrever.'**
  String get addVoiceNoMicrophone;

  /// No description provided for @addVoiceHold.
  ///
  /// In pt, this message translates to:
  /// **'Segure o botão enquanto fala.'**
  String get addVoiceHold;

  /// No description provided for @addVoiceDownloading.
  ///
  /// In pt, this message translates to:
  /// **'Estou baixando a voz para ouvir sem internet. Você pode escrever enquanto isso.'**
  String get addVoiceDownloading;

  /// No description provided for @addVoiceUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Não deu certo ouvir agora. Você pode escrever.'**
  String get addVoiceUnavailable;

  /// No description provided for @addAlreadyOnList.
  ///
  /// In pt, this message translates to:
  /// **'{name} já estava na lista.'**
  String addAlreadyOnList(String name);

  /// No description provided for @addAlreadyOnListMany.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{count} produto já estava na lista.} other{{count} produtos já estavam na lista.}}'**
  String addAlreadyOnListMany(int count);

  /// No description provided for @addAddedMany.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{Adicionado: {count} produto.} other{Adicionados: {count} produtos.}}'**
  String addAddedMany(int count);

  /// No description provided for @addPasteHint.
  ///
  /// In pt, this message translates to:
  /// **'Copiou uma lista no WhatsApp?'**
  String get addPasteHint;

  /// No description provided for @addPaste.
  ///
  /// In pt, this message translates to:
  /// **'Colar a lista'**
  String get addPaste;

  /// No description provided for @addPasteNothing.
  ///
  /// In pt, this message translates to:
  /// **'Não achei produtos no texto copiado.'**
  String get addPasteNothing;

  /// No description provided for @addSharedNothing.
  ///
  /// In pt, this message translates to:
  /// **'Não achei produtos na mensagem.'**
  String get addSharedNothing;

  /// No description provided for @reviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lista recebida'**
  String get reviewTitle;

  /// No description provided for @reviewHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque na lixeira para tirar.'**
  String get reviewHint;

  /// No description provided for @reviewAlreadyOnList.
  ///
  /// In pt, this message translates to:
  /// **'{name} já está na lista.'**
  String reviewAlreadyOnList(String name);

  /// No description provided for @reviewAlreadyOnListMany.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{count} produto já está na lista.} other{{count} produtos já estão na lista.}}'**
  String reviewAlreadyOnListMany(int count);

  /// No description provided for @reviewConfirm.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{Pôr {count} produto na lista} other{Pôr {count} produtos na lista}}'**
  String reviewConfirm(int count);

  /// No description provided for @reviewDismiss.
  ///
  /// In pt, this message translates to:
  /// **'Deixa pra lá'**
  String get reviewDismiss;

  /// No description provided for @reviewEditBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para a lista recebida'**
  String get reviewEditBack;

  /// No description provided for @editNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get editNameLabel;

  /// No description provided for @editQuantityLabel.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade'**
  String get editQuantityLabel;

  /// No description provided for @editLess.
  ///
  /// In pt, this message translates to:
  /// **'Menos'**
  String get editLess;

  /// No description provided for @editMore.
  ///
  /// In pt, this message translates to:
  /// **'Mais'**
  String get editMore;

  /// No description provided for @editDetailLabel.
  ///
  /// In pt, this message translates to:
  /// **'Detalhe'**
  String get editDetailLabel;

  /// No description provided for @editDetailHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: desnatado, da marca X'**
  String get editDetailHint;

  /// No description provided for @editRemove.
  ///
  /// In pt, this message translates to:
  /// **'Tirar da lista'**
  String get editRemove;

  /// No description provided for @editSectionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Seção'**
  String get editSectionLabel;

  /// No description provided for @editSectionChange.
  ///
  /// In pt, this message translates to:
  /// **'Mudar de seção'**
  String get editSectionChange;

  /// No description provided for @editSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Em qual seção fica?'**
  String get editSectionTitle;

  /// No description provided for @editSectionCurrent.
  ///
  /// In pt, this message translates to:
  /// **'Está aqui'**
  String get editSectionCurrent;

  /// No description provided for @editSectionBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para o produto'**
  String get editSectionBack;

  /// No description provided for @quantityHalf.
  ///
  /// In pt, this message translates to:
  /// **'½'**
  String get quantityHalf;

  /// No description provided for @quantityUnit.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{number}} other{{number}}}'**
  String quantityUnit(int count, String number);

  /// No description provided for @quantityKilogram.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{number} kg} other{{number} kg}}'**
  String quantityKilogram(int count, String number);

  /// No description provided for @quantityGram.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{number} g} other{{number} g}}'**
  String quantityGram(int count, String number);

  /// No description provided for @quantityLiter.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{number} litro} other{{number} litros}}'**
  String quantityLiter(int count, String number);

  /// No description provided for @quantityDozen.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{number} dúzia} other{{number} dúzias}}'**
  String quantityDozen(int count, String number);

  /// No description provided for @quantityOneHalfDozen.
  ///
  /// In pt, this message translates to:
  /// **'meia dúzia'**
  String get quantityOneHalfDozen;

  /// No description provided for @quantityHalfDozen.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{number} meia dúzia} other{{number} meias dúzias}}'**
  String quantityHalfDozen(int count, String number);

  /// No description provided for @quantityPackage.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{number} pacote} other{{number} pacotes}}'**
  String quantityPackage(int count, String number);

  /// No description provided for @quantityBox.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{number} caixa} other{{number} caixas}}'**
  String quantityBox(int count, String number);

  /// No description provided for @quantityCan.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{number} lata} other{{number} latas}}'**
  String quantityCan(int count, String number);

  /// No description provided for @quantityBottle.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{number} garrafa} other{{number} garrafas}}'**
  String quantityBottle(int count, String number);

  /// No description provided for @quantityBunch.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{number} maço} other{{number} maços}}'**
  String quantityBunch(int count, String number);

  /// No description provided for @quantityTray.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{number} bandeja} other{{number} bandejas}}'**
  String quantityTray(int count, String number);

  /// No description provided for @quantityJar.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{number} pote} other{{number} potes}}'**
  String quantityJar(int count, String number);

  /// No description provided for @historyTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que já comprei'**
  String get historyTitle;

  /// No description provided for @historyToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get historyToday;

  /// No description provided for @historyYesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem'**
  String get historyYesterday;

  /// No description provided for @historyDaysAgo.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{Há {count} dia} other{Há {count} dias}}'**
  String historyDaysAgo(int count);

  /// No description provided for @historyProductCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{count} produto} other{{count} produtos}}'**
  String historyProductCount(int count);

  /// No description provided for @historyPurchaseTitle.
  ///
  /// In pt, this message translates to:
  /// **'{days}, {products}'**
  String historyPurchaseTitle(String days, String products);

  /// No description provided for @historyEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Aqui aparecem as compras de quando você toca em <b>Terminei</b>.'**
  String get historyEmpty;

  /// No description provided for @historyHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque no + para voltar para a lista.'**
  String get historyHint;

  /// No description provided for @historyOlderNote.
  ///
  /// In pt, this message translates to:
  /// **'As compras de mais de 30 dias continuam guardadas. Com a versão completa, você vê todas.'**
  String get historyOlderNote;

  /// No description provided for @historyFullVersion.
  ///
  /// In pt, this message translates to:
  /// **'Conhecer a versão completa'**
  String get historyFullVersion;

  /// No description provided for @fullVersionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Versão completa'**
  String get fullVersionTitle;

  /// No description provided for @fullVersionIntro.
  ///
  /// In pt, this message translates to:
  /// **'Pague uma vez e use para sempre.'**
  String get fullVersionIntro;

  /// No description provided for @fullVersionPrice.
  ///
  /// In pt, this message translates to:
  /// **'Por {price}, uma vez só.'**
  String fullVersionPrice(String price);

  /// No description provided for @fullVersionIncludes.
  ///
  /// In pt, this message translates to:
  /// **'O que vem'**
  String get fullVersionIncludes;

  /// No description provided for @fullVersionFeatureNoAds.
  ///
  /// In pt, this message translates to:
  /// **'Sem anúncios'**
  String get fullVersionFeatureNoAds;

  /// No description provided for @fullVersionFeatureFullHistory.
  ///
  /// In pt, this message translates to:
  /// **'Guardar todas as minhas listas de compras'**
  String get fullVersionFeatureFullHistory;

  /// No description provided for @fullVersionFeatureReminders.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes fora do app'**
  String get fullVersionFeatureReminders;

  /// No description provided for @fullVersionFeatureUsualItems.
  ///
  /// In pt, this message translates to:
  /// **'Minhas compras de sempre'**
  String get fullVersionFeatureUsualItems;

  /// No description provided for @fullVersionFeatureShortcut.
  ///
  /// In pt, this message translates to:
  /// **'Atalho na tela do celular'**
  String get fullVersionFeatureShortcut;

  /// No description provided for @fullVersionFeatureSectionOrder.
  ///
  /// In pt, this message translates to:
  /// **'As seções na ordem do seu mercado'**
  String get fullVersionFeatureSectionOrder;

  /// No description provided for @fullVersionFeatureThemes.
  ///
  /// In pt, this message translates to:
  /// **'Cores e estilos de papel'**
  String get fullVersionFeatureThemes;

  /// No description provided for @fullVersionFeatureSpending.
  ///
  /// In pt, this message translates to:
  /// **'Quanto gastei'**
  String get fullVersionFeatureSpending;

  /// No description provided for @fullVersionFeatureMore.
  ///
  /// In pt, this message translates to:
  /// **'E o que entrar depois'**
  String get fullVersionFeatureMore;

  /// No description provided for @fullVersionFreeNote.
  ///
  /// In pt, this message translates to:
  /// **'Fazer a lista e usar no mercado continua de graça.'**
  String get fullVersionFreeNote;

  /// No description provided for @fullVersionBuy.
  ///
  /// In pt, this message translates to:
  /// **'Comprar a versão completa'**
  String get fullVersionBuy;

  /// No description provided for @fullVersionRestore.
  ///
  /// In pt, this message translates to:
  /// **'Já comprei'**
  String get fullVersionRestore;

  /// No description provided for @fullVersionTrialStart.
  ///
  /// In pt, this message translates to:
  /// **'Testar a versão completa'**
  String get fullVersionTrialStart;

  /// No description provided for @fullVersionTrialIntro.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, one{Teste de graça por {days} dia.} other{Teste de graça por {days} dias.}}'**
  String fullVersionTrialIntro(int days);

  /// No description provided for @fullVersionTrialActive.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, one{Você está testando.\n\nFalta {days} dia.} other{Você está testando.\n\nFaltam {days} dias.}}'**
  String fullVersionTrialActive(int days);

  /// No description provided for @fullVersionTrialEnded.
  ///
  /// In pt, this message translates to:
  /// **'O teste de graça acabou.'**
  String get fullVersionTrialEnded;

  /// No description provided for @fullVersionThanks.
  ///
  /// In pt, this message translates to:
  /// **'Você tem a versão completa. Obrigado!'**
  String get fullVersionThanks;

  /// No description provided for @fullVersionPending.
  ///
  /// In pt, this message translates to:
  /// **'Quando o pagamento for confirmado, a versão completa é liberada sozinha.'**
  String get fullVersionPending;

  /// No description provided for @fullVersionUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui falar com a loja. Confira a internet e tente de novo.'**
  String get fullVersionUnavailable;

  /// No description provided for @fullVersionFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu certo. Tente de novo mais tarde.'**
  String get fullVersionFailed;

  /// No description provided for @fullVersionNothingToRestore.
  ///
  /// In pt, this message translates to:
  /// **'Não achei a compra nesta conta do Google.'**
  String get fullVersionNothingToRestore;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @settingsFontSizeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho da letra'**
  String get settingsFontSizeTitle;

  /// No description provided for @settingsFontSizeSmall.
  ///
  /// In pt, this message translates to:
  /// **'Pequeno'**
  String get settingsFontSizeSmall;

  /// No description provided for @settingsFontSizeNormal.
  ///
  /// In pt, this message translates to:
  /// **'Normal'**
  String get settingsFontSizeNormal;

  /// No description provided for @settingsFontSizeLarge.
  ///
  /// In pt, this message translates to:
  /// **'Grande'**
  String get settingsFontSizeLarge;

  /// No description provided for @settingsFontSizeExtraLarge.
  ///
  /// In pt, this message translates to:
  /// **'Muito grande'**
  String get settingsFontSizeExtraLarge;

  /// No description provided for @settingsColorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cor do app'**
  String get settingsColorTitle;

  /// No description provided for @settingsColorGreen.
  ///
  /// In pt, this message translates to:
  /// **'Verde'**
  String get settingsColorGreen;

  /// No description provided for @settingsColorOrange.
  ///
  /// In pt, this message translates to:
  /// **'Laranja'**
  String get settingsColorOrange;

  /// No description provided for @settingsColorBlue.
  ///
  /// In pt, this message translates to:
  /// **'Azul'**
  String get settingsColorBlue;

  /// No description provided for @settingsOn.
  ///
  /// In pt, this message translates to:
  /// **'Ligado'**
  String get settingsOn;

  /// No description provided for @settingsOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligado'**
  String get settingsOff;

  /// No description provided for @settingsPersonalizedAds.
  ///
  /// In pt, this message translates to:
  /// **'Anúncios do meu interesse'**
  String get settingsPersonalizedAds;

  /// No description provided for @settingsPersonalizedAdsOn.
  ///
  /// In pt, this message translates to:
  /// **'Ligado: os anúncios são escolhidos para você.'**
  String get settingsPersonalizedAdsOn;

  /// No description provided for @settingsPersonalizedAdsOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligado: os anúncios continuam, mas não são escolhidos para você.'**
  String get settingsPersonalizedAdsOff;

  /// No description provided for @settingsPersonalizedAdsPrivacy.
  ///
  /// In pt, this message translates to:
  /// **'Sua lista nunca vai para os anúncios.'**
  String get settingsPersonalizedAdsPrivacy;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In pt, this message translates to:
  /// **'Política de privacidade'**
  String get settingsPrivacyPolicy;
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  Future<AppStrings> load(Locale locale) {
    return SynchronousFuture<AppStrings>(lookupAppStrings(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}

AppStrings lookupAppStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppStringsPt();
  }

  throw FlutterError(
    'AppStrings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
