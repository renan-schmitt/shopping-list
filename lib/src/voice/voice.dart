/// O que o reconhecedor de voz informa enquanto a pessoa fala (plano §3.3).
sealed class VoiceEvent {
  const VoiceEvent();
}

/// Texto aparecendo enquanto a pessoa fala, ainda sem a pausa.
class VoicePartial extends VoiceEvent {
  const VoicePartial(this.text);

  final String text;
}

/// Um trecho entendido, entre duas pausas, com até 5 [alternatives] da mais provável para a menos.
/// Cada trecho é separado dos outros por conta própria.
class VoiceHeard extends VoiceEvent {
  const VoiceHeard(this.alternatives);

  final List<String> alternatives;
}

/// O serviço de voz precisou da internet e ela não está lá (erro de rede de verdade).
class VoiceNoInternet extends VoiceEvent {
  const VoiceNoInternet();
}

/// O microfone ou o serviço de voz não funcionaram (ocupado, sem permissão, outro erro).
class VoiceUnavailable extends VoiceEvent {
  const VoiceUnavailable();
}

/// Reconhecimento de voz em pt-BR (plano §3.3). O texto reconhecido nunca vai para logs, crashes ou
/// analytics (plano §4.5).
abstract interface class VoiceRecognizer {
  /// `false` quando o celular não tem serviço de voz: o botão "Falar" nem aparece.
  bool get isAvailable;

  /// Se o app já pode usar o microfone.
  Future<bool> hasMicrophone();

  /// Pede ao sistema a permissão do microfone (e da fala); `true` se a pessoa deixou.
  Future<bool> requestMicrophone();

  /// Prepara o reconhecedor. Chamado quando a tela de adicionar abre, para qualquer pedido do
  /// sistema não aparecer no meio do toque em "Falar".
  Future<void> prepare();

  /// `true` quando a escuta pode enviar o som para fora do celular: só então aparece o aviso antes
  /// do microfone.
  Future<bool> mayUseInternet();

  /// Abre o microfone e escuta, seguindo depois de cada pausa, até [stop]. O fluxo termina quando a
  /// escuta acaba; cancelar a coleta fecha o microfone na hora.
  Stream<VoiceEvent> listen();

  /// Soltar o botão ou "Terminei": fecha o microfone depois de entregar o último trecho.
  void stop();
}

/// O que o app lembra sobre a voz entre uma vez e outra.
abstract interface class VoicePreferences {
  /// Se a explicação do microfone (e do envio do som para fora) já apareceu (plano §3.3).
  Future<bool> wasNoticeShown();

  Future<void> setNoticeShown();
}
