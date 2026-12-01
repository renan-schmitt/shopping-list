import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/core/clock.dart';
import 'package:lista_de_compras/src/data/preferences_full_version_trial.dart';
import 'package:lista_de_compras/src/premium/full_version_trial.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _FakeClock implements Clock {
  _FakeClock(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

/// Teste da versão completa: começa uma vez, dura [defaultTrialDays] dias e volta para a grátis.
void main() {
  final start = DateTime.utc(2026, 12, 1, 10);
  late _FakeClock clock;
  late SharedPreferencesWithCache preferences;

  Future<PreferencesFullVersionTrial> create() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    clock = _FakeClock(start);
    return PreferencesFullVersionTrial(preferences, clock);
  }

  test('começa disponível', () async {
    final trial = await create();
    expect(trial.status.value, TrialStatus.available);
    trial.dispose();
  });

  test('ao começar, conta os 14 dias e vai diminuindo', () async {
    final trial = await create();
    await trial.start();
    expect(
      trial.status.value,
      const TrialStatus(TrialPhase.active, daysLeft: defaultTrialDays),
    );
    clock.current = start.add(const Duration(days: 3, hours: 2));
    trial.refresh();
    expect(trial.status.value.daysLeft, 11);
    clock.current = start.add(const Duration(days: 13, hours: 23));
    trial.refresh();
    expect(trial.status.value.daysLeft, 1);
    trial.dispose();
  });

  test('depois dos 14 dias acaba e não começa de novo', () async {
    final trial = await create();
    await trial.start();
    clock.current = start.add(const Duration(days: 14));
    trial.refresh();
    expect(trial.status.value, TrialStatus.ended);
    await trial.start();
    expect(trial.status.value, TrialStatus.ended);
    trial.dispose();
  });

  test(
    'o início fica guardado: outro objeto vê o teste em andamento',
    () async {
      final trial = await create();
      await trial.start();
      trial.dispose();
      final again = PreferencesFullVersionTrial(preferences, clock);
      expect(again.status.value.isActive, isTrue);
      again.dispose();
    },
  );
}
