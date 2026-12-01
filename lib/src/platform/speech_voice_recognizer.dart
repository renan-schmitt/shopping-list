import 'dart:async';

import 'package:lista_de_compras/src/voice/voice.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Idioma da fala (plano §3.3).
const _locale = 'pt_BR';

/// Alternativas de cada trecho; fica a que mais bate com o catálogo.
const _maxAlternatives = 5;

/// [VoiceRecognizer] com o reconhecedor de fala do celular, em pt-BR (plano §3.3, #123).
///
/// O reconhecedor encerra cada escuta numa pausa curta; o microfone segue aberto, escutando de novo
/// depois de cada pausa, até [stop] (a pessoa soltou o botão). "Sem internet" só sai de erro de rede de
/// verdade. Nada do que é ouvido vai para o log.
class SpeechVoiceRecognizer implements VoiceRecognizer {
  SpeechVoiceRecognizer([SpeechToText? speech])
    : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  bool _initialized = false;
  StreamController<VoiceEvent>? _controller;
  bool _stopped = false;
  void Function()? _onSessionEnd;
  void Function(SpeechRecognitionError)? _onSessionError;

  @override
  bool get isAvailable => true;

  @override
  Future<bool> hasMicrophone() => _speech.hasPermission;

  /// Pede ao sistema o microfone (e, no iPhone, o reconhecimento de fala): o plugin faz o pedido ao
  /// iniciar.
  @override
  Future<bool> requestMicrophone() => _ensureInitialized();

  @override
  Future<void> prepare() async {
    if (await hasMicrophone()) await _ensureInitialized();
  }

  /// O reconhecedor do celular pode mandar o som para fora dele (Google, Apple): a explicação do
  /// microfone aparece uma vez antes do pedido de permissão.
  @override
  Future<bool> mayUseInternet() async => true;

  @override
  Stream<VoiceEvent> listen() {
    unawaited(_controller?.close());
    final controller = StreamController<VoiceEvent>();
    _controller = controller;
    _stopped = false;
    unawaited(_run(controller));
    controller.onCancel = () async {
      _stopped = true;
      if (_speech.isListening) await _speech.cancel();
    };
    return controller.stream;
  }

  @override
  void stop() {
    _stopped = true;
    if (_speech.isListening) unawaited(_speech.stop());
  }

  Future<bool> _ensureInitialized() async {
    if (_initialized) return true;
    _initialized = await _speech.initialize(
      onError: (error) => _onSessionError?.call(error),
      onStatus: (status) {
        if (status == SpeechToText.doneStatus ||
            status == SpeechToText.notListeningStatus) {
          _onSessionEnd?.call();
        }
      },
    );
    return _initialized;
  }

  Future<void> _run(StreamController<VoiceEvent> controller) async {
    if (!await _ensureInitialized()) {
      _finish(controller, const VoiceUnavailable());
      return;
    }
    // Cada escuta termina numa pausa; enquanto o botão está apertado, escuta de novo.
    while (!_stopped && !controller.isClosed) {
      final ended = Completer<VoiceEvent?>();
      _onSessionEnd = () {
        if (!ended.isCompleted) ended.complete();
      };
      _onSessionError = (error) {
        if (ended.isCompleted) return;
        final message = error.errorMsg;
        // Pausa sem fala: segue ouvindo enquanto o botão estiver apertado.
        if (message.contains('no_match') ||
            message.contains('speech_timeout') ||
            message.contains('no_speech')) {
          ended.complete();
        } else if (message.contains('network') || message.contains('server')) {
          ended.complete(const VoiceNoInternet());
        } else {
          ended.complete(_stopped ? null : const VoiceUnavailable());
        }
      };
      try {
        await _speech.listen(
          onResult: (result) => _onResult(controller, result),
          listenOptions: SpeechListenOptions(
            localeId: _locale,
            partialResults: true,
            cancelOnError: false,
            listenMode: ListenMode.dictation,
          ),
        );
      } on Object {
        _finish(controller, const VoiceUnavailable());
        return;
      }
      final problem = await ended.future.timeout(
        const Duration(minutes: 2),
        onTimeout: () => null,
      );
      if (problem != null) {
        _finish(controller, problem);
        return;
      }
      if (_stopped) {
        // O último trecho ainda chega depois de soltar o botão.
        await Future<void>.delayed(const Duration(milliseconds: 150));
        break;
      }
    }
    _onSessionEnd = null;
    _onSessionError = null;
    if (!controller.isClosed) await controller.close();
  }

  void _onResult(
    StreamController<VoiceEvent> controller,
    SpeechRecognitionResult result,
  ) {
    if (controller.isClosed) return;
    if (result.finalResult) {
      final alternatives = [
        for (final alternate in result.alternates.take(_maxAlternatives))
          if (alternate.recognizedWords.trim().isNotEmpty)
            alternate.recognizedWords,
      ];
      if (alternatives.isNotEmpty) controller.add(VoiceHeard(alternatives));
    } else if (result.recognizedWords.isNotEmpty) {
      controller.add(VoicePartial(result.recognizedWords));
    }
  }

  void _finish(StreamController<VoiceEvent> controller, VoiceEvent event) {
    if (!controller.isClosed) {
      controller.add(event);
      unawaited(controller.close());
    }
    _onSessionEnd = null;
    _onSessionError = null;
  }
}
