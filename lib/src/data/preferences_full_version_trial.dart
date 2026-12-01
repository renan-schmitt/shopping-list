import 'dart:async';

import 'package:lista_de_compras/src/core/clock.dart';
import 'package:lista_de_compras/src/premium/full_version_trial.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [FullVersionTrial] nas preferências simples do app: guarda só o instante em que o teste começou.
/// [dayLength] é o tamanho de um "dia" do teste: um dia de verdade no app, um minuto no build debug
/// (como nos anúncios), para ver o fim do teste sem esperar duas semanas.
class PreferencesFullVersionTrial implements FullVersionTrial {
  PreferencesFullVersionTrial(
    this._preferences,
    this._clock, {
    this.days = defaultTrialDays,
    this.dayLength = const Duration(days: 1),
  }) : _status = BehaviorSubject.seeded(TrialStatus.available) {
    _status.add(_compute());
    _scheduleEnd();
  }

  static const _startedAt = 'trial_started_at';

  final SharedPreferencesWithCache _preferences;
  final Clock _clock;
  final int days;
  final Duration dayLength;
  final BehaviorSubject<TrialStatus> _status;
  Timer? _timer;

  @override
  ValueStream<TrialStatus> get status => _status.stream;

  @override
  Future<void> start() async {
    if (_preferences.getInt(_startedAt) != null) return;
    await _preferences.setInt(_startedAt, _clock.now().millisecondsSinceEpoch);
    refresh();
  }

  @override
  void refresh() {
    _status.add(_compute());
    _scheduleEnd();
  }

  DateTime? get _end {
    final started = _preferences.getInt(_startedAt);
    if (started == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(
      started,
      isUtc: true,
    ).add(dayLength * days);
  }

  TrialStatus _compute() {
    final end = _end;
    if (end == null) return TrialStatus.available;
    final left = end.difference(_clock.now());
    if (left <= Duration.zero) return TrialStatus.ended;
    final daysLeft = (left.inMicroseconds / dayLength.inMicroseconds).ceil();
    return TrialStatus(TrialPhase.active, daysLeft: daysLeft);
  }

  /// Confere de novo quando o número de dias muda e quando o teste acaba, com o app aberto.
  void _scheduleEnd() {
    _timer?.cancel();
    final end = _end;
    final current = _status.value;
    if (end == null || !current.isActive) return;
    final untilChange =
        end.difference(_clock.now()) - dayLength * (current.daysLeft - 1);
    _timer = Timer(untilChange + const Duration(milliseconds: 1), refresh);
  }

  void dispose() {
    _timer?.cancel();
    unawaited(_status.close());
  }
}
