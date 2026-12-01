import 'package:equatable/equatable.dart';
import 'package:rxdart/rxdart.dart';

/// Quantos dias dura o teste da versão completa, se o build não disser outro número
/// (`--dart-define=TRIAL_DAYS=...`).
const defaultTrialDays = 14;

/// Em que pé está o teste da versão completa.
enum TrialPhase {
  /// Ainda não começou: a pessoa pode tocar em **Testar a versão completa** (uma vez só).
  available,

  /// Em andamento: tudo da versão completa está liberado.
  active,

  /// Acabou: volta para a versão grátis e o teste não se repete.
  ended,
}

/// O teste da versão completa agora. [daysLeft] só vale com o teste em andamento (conta o dia que
/// está passando: no último dia, 1).
class TrialStatus extends Equatable {
  const TrialStatus(this.phase, {this.daysLeft = 0});

  static const available = TrialStatus(TrialPhase.available);
  static const ended = TrialStatus(TrialPhase.ended);

  final TrialPhase phase;
  final int daysLeft;

  bool get isActive => phase == TrialPhase.active;

  @override
  List<Object?> get props => [phase, daysLeft];
}

/// Teste da versão completa por alguns dias, sem pagar (uma vez por instalação). Sem servidor: a data
/// de início fica no celular, como o resto (plano §4.3).
abstract interface class FullVersionTrial {
  ValueStream<TrialStatus> get status;

  /// Começa o teste, se ainda não começou.
  Future<void> start();

  /// Confere de novo se o teste acabou (o app voltou para a frente depois de um tempo).
  void refresh();
}
