import 'package:equatable/equatable.dart';
import 'package:lista_de_compras/src/domain/calendar.dart';

/// Momentos de pausa contados (plano §3.7): o anúncio vem a cada [every] vezes, cada momento com o seu
/// contador. Os outros momentos (depois do **Terminei** e do **Jogar a lista fora**) não são contados.
enum AdMoment {
  /// Voltar da tela de adicionar para a lista.
  backFromAdd,

  /// Sair da edição de um produto com algo mudado.
  edit;

  static const every = 3;
}

/// O que o app lembra sobre os anúncios entre uma vez e outra.
class AdState extends Equatable {
  const AdState({
    this.firstUse,
    this.weekNoticeShownAt,
    this.counts = const {},
    this.personalized = true,
  });

  /// Primeira vez que o app abriu: começa a primeira semana, sem anúncios.
  final DateTime? firstUse;

  /// Quando apareceu o aviso do fim da primeira semana; os anúncios começam no dia seguinte.
  final DateTime? weekNoticeShownAt;

  /// Quantas vezes cada [AdMoment] aconteceu desde o último anúncio dele (de 0 a [AdMoment.every] - 1).
  final Map<AdMoment, int> counts;

  /// Chave "Anúncios do meu interesse" dos Ajustes; desligada, só anúncios não personalizados.
  final bool personalized;

  AdState copyWith({
    DateTime? firstUse,
    DateTime? weekNoticeShownAt,
    Map<AdMoment, int>? counts,
    bool? personalized,
  }) => AdState(
    firstUse: firstUse ?? this.firstUse,
    weekNoticeShownAt: weekNoticeShownAt ?? this.weekNoticeShownAt,
    counts: counts ?? this.counts,
    personalized: personalized ?? this.personalized,
  );

  @override
  List<Object?> get props => [
    firstUse,
    weekNoticeShownAt,
    counts,
    personalized,
  ];
}

/// Onde o [AdState] fica guardado.
abstract interface class AdPreferences {
  Stream<AdState> get state;

  /// Muda o estado guardado e devolve como ficou.
  Future<AdState> update(AdState Function(AdState) transform);
}

/// Anúncio de tela cheia (intersticial) da plataforma. Nada da lista vai para o anúncio (plano §4.5):
/// ele só recebe se pode ser personalizado.
abstract interface class InterstitialAds {
  /// Deixa um anúncio pronto para mostrar na hora, sem espera. Na primeira vez, pede o consentimento
  /// onde a lei exige. Sem internet ou sem anúncio, não faz nada.
  void preload({required bool personalized});

  /// Mostra o anúncio pronto; `false` se não havia nenhum. Um anúncio pronto com outra
  /// personalização (a chave dos Ajustes mudou depois) é jogado fora, sem aparecer.
  bool show({required bool personalized});
}

/// Em que dia cai um instante, para contar a primeira semana.
abstract interface class AdDays {
  int dayOf(DateTime instant);
}

/// Dias do calendário, no fuso do celular.
class CalendarAdDays implements AdDays {
  const CalendarAdDays([this._zone = const SystemDayZone()]);

  final DayZone _zone;

  @override
  int dayOf(DateTime instant) => _zone.dateOf(instant).epochDays;
}
