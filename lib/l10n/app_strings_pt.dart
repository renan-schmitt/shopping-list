// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppStringsPt extends AppStrings {
  AppStringsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Lista de Compras';

  @override
  String get backToList => 'Voltar';

  @override
  String get undo => 'Desfazer';

  @override
  String get noticeDismiss => 'Certo';

  @override
  String get listTitle => 'Lista de Compras';

  @override
  String get appFamilyName => 'Mente Alerta';

  @override
  String get listEmpty => 'Toque em <b>Adicionar</b> para começar sua lista.';

  @override
  String get listBoughtSection => 'Já peguei';

  @override
  String get listAdd => 'Adicionar';

  @override
  String get listFinish => 'Terminei';

  @override
  String listRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count',
      one: 'Falta $count',
    );
    return '$_temp0';
  }

  @override
  String get listNothingRemaining => 'Não falta nada';

  @override
  String get listFinishedAll => 'Pronto!';

  @override
  String listFinishedRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ficaram $count na lista',
      one: 'Ficou $count na lista',
    );
    return 'Pronto!\n\n$_temp0\n\npara a próxima vez.';
  }

  @override
  String get listChange => 'Alterar a lista';

  @override
  String get listHistory => 'O que já comprei';

  @override
  String get listFullVersion => 'Versão completa';

  @override
  String get listSettings => 'Ajustes';

  @override
  String get weekNotice =>
      'A partir de amanhã, o app continua de graça, com alguns anúncios. Se preferir sem anúncios, tem a versão completa.';

  @override
  String get weekNoticeFullVersion => 'Conhecer a versão completa';

  @override
  String get rateAppNotice =>
      'Está gostando do app? Sua avaliação na Play Store ajuda outras pessoas a conhecer o app.';

  @override
  String get rateAppNoticeRate => 'Avaliar o app';

  @override
  String get rateAppNoticeLater => 'Agora não';

  @override
  String suggestionQuestion(int days, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faz $days dias que você comprou $name. Está faltando?',
      one: 'Faz $days dia que você comprou $name. Está faltando?',
    );
    return '$_temp0';
  }

  @override
  String get suggestionAccept => 'Sim, pôr na lista';

  @override
  String get suggestionDismiss => 'Não';

  @override
  String get listShare => 'Enviar';

  @override
  String get shareListTitle => '*Lista de compras*';

  @override
  String shareListSection(String name) {
    return '*$name*';
  }

  @override
  String shareListItem(String name) {
    return '- $name';
  }

  @override
  String shareListItemWithQuantity(String name, String quantity) {
    return '- $name ($quantity)';
  }

  @override
  String get shareListApp => 'Mente Alerta - Lista de Compras';

  @override
  String get listChangeHint => 'Toque no produto que quer mudar.';

  @override
  String get listClear => 'Jogar a lista fora';

  @override
  String get listClearQuestion => 'Jogar a lista fora?';

  @override
  String listClearCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Os $count produtos serão tirados.',
      one: 'O produto será tirado.',
    );
    return '$_temp0';
  }

  @override
  String get listClearYes => 'Sim, jogar fora';

  @override
  String get listClearNo => 'Não';

  @override
  String get listCleared => 'A lista foi jogada fora.';

  @override
  String listItemRemoved(String name) {
    return '$name saiu da lista.';
  }

  @override
  String listItemNameWithDetail(String name, String detail) {
    return '$name $detail';
  }

  @override
  String get addSearchLabel => 'Digite o que quer comprar:';

  @override
  String get addFound => 'Adicionar na lista de compras';

  @override
  String get addAddedTitle => 'Adicionados';

  @override
  String get addUsualTitle => 'Você costuma comprar';

  @override
  String get addNothingFound => 'Não achei esse produto. Pode pôr assim mesmo:';

  @override
  String addUnknown(String text) {
    return 'Pôr “$text” na lista';
  }

  @override
  String addAdded(String name) {
    return 'Adicionado: $name.';
  }

  @override
  String addAlreadyThere(String name) {
    return '$name já está na lista. Quer mais um?';
  }

  @override
  String get addMoreOne => 'Sim, mais um';

  @override
  String get addKeepAsIs => 'Não';

  @override
  String addAddedAgain(String name) {
    return 'Adicionado de novo: $name.';
  }

  @override
  String get addSpeak => 'Falar';

  @override
  String get addSpeakHint => 'Segure para falar:';

  @override
  String get addVoiceNotice =>
      'Para você falar os produtos, o app precisa usar o microfone. Para entender o que você fala, o celular pode enviar o som ao Google.';

  @override
  String get addVoiceNoticeYes => 'Usar o microfone';

  @override
  String get addVoiceNoticeNo => 'Escrever';

  @override
  String get addVoiceListening => 'Estou ouvindo. Pode falar.';

  @override
  String get addVoiceDone => 'Terminei';

  @override
  String get addVoiceNotUnderstood => 'Não entendi. Pode falar de novo?';

  @override
  String get addVoiceNoInternet =>
      'Sem internet, não consigo ouvir agora. Você pode escrever.';

  @override
  String get addVoiceNoMicrophone =>
      'Sem o microfone, não consigo ouvir. Você pode escrever.';

  @override
  String get addVoiceHold => 'Segure o botão enquanto fala.';

  @override
  String get addVoiceDownloading =>
      'Estou baixando a voz para ouvir sem internet. Você pode escrever enquanto isso.';

  @override
  String get addVoiceUnavailable =>
      'Não deu certo ouvir agora. Você pode escrever.';

  @override
  String addAlreadyOnList(String name) {
    return '$name já estava na lista.';
  }

  @override
  String addAlreadyOnListMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produtos já estavam na lista.',
      one: '$count produto já estava na lista.',
    );
    return '$_temp0';
  }

  @override
  String addAddedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionados: $count produtos.',
      one: 'Adicionado: $count produto.',
    );
    return '$_temp0';
  }

  @override
  String get addPasteHint => 'Copiou uma lista no WhatsApp?';

  @override
  String get addPaste => 'Colar a lista';

  @override
  String get addPasteNothing => 'Não achei produtos no texto copiado.';

  @override
  String get addSharedNothing => 'Não achei produtos na mensagem.';

  @override
  String get reviewTitle => 'Lista recebida';

  @override
  String get reviewHint => 'Toque na lixeira para tirar.';

  @override
  String reviewAlreadyOnList(String name) {
    return '$name já está na lista.';
  }

  @override
  String reviewAlreadyOnListMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produtos já estão na lista.',
      one: '$count produto já está na lista.',
    );
    return '$_temp0';
  }

  @override
  String reviewConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pôr $count produtos na lista',
      one: 'Pôr $count produto na lista',
    );
    return '$_temp0';
  }

  @override
  String get reviewDismiss => 'Deixa pra lá';

  @override
  String get reviewEditBack => 'Voltar para a lista recebida';

  @override
  String get editNameLabel => 'Nome';

  @override
  String get editQuantityLabel => 'Quantidade';

  @override
  String get editLess => 'Menos';

  @override
  String get editMore => 'Mais';

  @override
  String get editDetailLabel => 'Detalhe';

  @override
  String get editDetailHint => 'Ex.: desnatado, da marca X';

  @override
  String get editRemove => 'Tirar da lista';

  @override
  String get editSectionLabel => 'Seção';

  @override
  String get editSectionChange => 'Mudar de seção';

  @override
  String get editSectionTitle => 'Em qual seção fica?';

  @override
  String get editSectionCurrent => 'Está aqui';

  @override
  String get editSectionBack => 'Voltar para o produto';

  @override
  String get quantityHalf => '½';

  @override
  String quantityUnit(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number',
      one: '$number',
    );
    return '$_temp0';
  }

  @override
  String quantityKilogram(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number kg',
      one: '$number kg',
    );
    return '$_temp0';
  }

  @override
  String quantityGram(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number g',
      one: '$number g',
    );
    return '$_temp0';
  }

  @override
  String quantityLiter(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number litros',
      one: '$number litro',
    );
    return '$_temp0';
  }

  @override
  String quantityDozen(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number dúzias',
      one: '$number dúzia',
    );
    return '$_temp0';
  }

  @override
  String get quantityOneHalfDozen => 'meia dúzia';

  @override
  String quantityHalfDozen(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number meias dúzias',
      one: '$number meia dúzia',
    );
    return '$_temp0';
  }

  @override
  String quantityPackage(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number pacotes',
      one: '$number pacote',
    );
    return '$_temp0';
  }

  @override
  String quantityBox(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number caixas',
      one: '$number caixa',
    );
    return '$_temp0';
  }

  @override
  String quantityCan(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number latas',
      one: '$number lata',
    );
    return '$_temp0';
  }

  @override
  String quantityBottle(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number garrafas',
      one: '$number garrafa',
    );
    return '$_temp0';
  }

  @override
  String quantityBunch(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number maços',
      one: '$number maço',
    );
    return '$_temp0';
  }

  @override
  String quantityTray(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number bandejas',
      one: '$number bandeja',
    );
    return '$_temp0';
  }

  @override
  String quantityJar(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number potes',
      one: '$number pote',
    );
    return '$_temp0';
  }

  @override
  String get historyTitle => 'O que já comprei';

  @override
  String get historyToday => 'Hoje';

  @override
  String get historyYesterday => 'Ontem';

  @override
  String historyDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count dias',
      one: 'Há $count dia',
    );
    return '$_temp0';
  }

  @override
  String historyProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produtos',
      one: '$count produto',
    );
    return '$_temp0';
  }

  @override
  String historyPurchaseTitle(String days, String products) {
    return '$days, $products';
  }

  @override
  String get historyEmpty =>
      'Aqui aparecem as compras de quando você toca em <b>Terminei</b>.';

  @override
  String get historyHint => 'Toque no + para voltar para a lista.';

  @override
  String get historyOlderNote =>
      'As compras de mais de 30 dias continuam guardadas. Com a versão completa, você vê todas.';

  @override
  String get historyFullVersion => 'Conhecer a versão completa';

  @override
  String get fullVersionTitle => 'Versão completa';

  @override
  String get fullVersionIntro => 'Pague uma vez e use para sempre.';

  @override
  String fullVersionPrice(String price) {
    return 'Por $price, uma vez só.';
  }

  @override
  String get fullVersionIncludes => 'O que vem';

  @override
  String get fullVersionFeatureNoAds => 'Sem anúncios';

  @override
  String get fullVersionFeatureFullHistory =>
      'Guardar todas as minhas listas de compras';

  @override
  String get fullVersionFeatureReminders => 'Lembretes fora do app';

  @override
  String get fullVersionFeatureUsualItems => 'Minhas compras de sempre';

  @override
  String get fullVersionFeatureShortcut => 'Atalho na tela do celular';

  @override
  String get fullVersionFeatureSectionOrder =>
      'As seções na ordem do seu mercado';

  @override
  String get fullVersionFeatureThemes => 'Cores e estilos de papel';

  @override
  String get fullVersionFeatureSpending => 'Quanto gastei';

  @override
  String get fullVersionFeatureMore => 'E o que entrar depois';

  @override
  String get fullVersionFreeNote =>
      'Fazer a lista e usar no mercado continua de graça.';

  @override
  String get fullVersionBuy => 'Comprar a versão completa';

  @override
  String get fullVersionRestore => 'Já comprei';

  @override
  String get fullVersionTrialStart => 'Testar a versão completa';

  @override
  String fullVersionTrialIntro(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Teste de graça por $days dias.',
      one: 'Teste de graça por $days dia.',
    );
    return '$_temp0';
  }

  @override
  String fullVersionTrialActive(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Você está testando.\n\nFaltam $days dias.',
      one: 'Você está testando.\n\nFalta $days dia.',
    );
    return '$_temp0';
  }

  @override
  String get fullVersionTrialEnded => 'O teste de graça acabou.';

  @override
  String get fullVersionThanks => 'Você tem a versão completa. Obrigado!';

  @override
  String get fullVersionPending =>
      'Quando o pagamento for confirmado, a versão completa é liberada sozinha.';

  @override
  String get fullVersionUnavailable =>
      'Não consegui falar com a loja. Confira a internet e tente de novo.';

  @override
  String get fullVersionFailed => 'Não deu certo. Tente de novo mais tarde.';

  @override
  String get fullVersionNothingToRestore =>
      'Não achei a compra nesta conta do Google.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsFontSizeTitle => 'Tamanho da letra';

  @override
  String get settingsFontSizeSmall => 'Pequeno';

  @override
  String get settingsFontSizeNormal => 'Normal';

  @override
  String get settingsFontSizeLarge => 'Grande';

  @override
  String get settingsFontSizeExtraLarge => 'Muito grande';

  @override
  String get settingsColorTitle => 'Cor do app';

  @override
  String get settingsColorGreen => 'Verde';

  @override
  String get settingsColorOrange => 'Laranja';

  @override
  String get settingsColorBlue => 'Azul';

  @override
  String get settingsOn => 'Ligado';

  @override
  String get settingsOff => 'Desligado';

  @override
  String get settingsPersonalizedAds => 'Anúncios do meu interesse';

  @override
  String get settingsPersonalizedAdsOn =>
      'Ligado: os anúncios são escolhidos para você.';

  @override
  String get settingsPersonalizedAdsOff =>
      'Desligado: os anúncios continuam, mas não são escolhidos para você.';

  @override
  String get settingsPersonalizedAdsPrivacy =>
      'Sua lista nunca vai para os anúncios.';

  @override
  String get settingsPrivacyPolicy => 'Política de privacidade';
}
