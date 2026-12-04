import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/ads/ads.dart';
import 'package:lista_de_compras/src/core/clock.dart';
import 'package:lista_de_compras/src/domain/rating_use_cases.dart';
import 'package:lista_de_compras/src/privacy/privacy_policy.dart';
import 'package:lista_de_compras/src/rating/rating.dart';

class _FakeClock implements Clock {
  DateTime current = DateTime.utc(2026, 12, 1, 10);

  void advanceDays(int days) => current = current.add(Duration(days: days));

  @override
  DateTime now() => current;
}

class _UtcDays implements AdDays {
  @override
  int dayOf(DateTime instant) =>
      instant.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
}

class _FakePreferences implements RatingPreferences {
  RatingState state = const RatingState();

  @override
  Future<RatingState> update(
    RatingState Function(RatingState) transform,
  ) async => state = transform(state);
}

class _FakeLinks implements ExternalLinks {
  final opened = <String>[];

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return true;
  }
}

/// Pedido de avaliação na loja (plano §3.10): 14 dias e 3 compras; depois de "Agora não", 60 dias e
/// mais 3 compras; no máximo 3 vezes; depois de "Avaliar o app", nunca mais.
void main() {
  const storeUrl = 'https://play.google.com/store/apps/details?id=x';
  late _FakeClock clock;
  late _FakePreferences preferences;
  late _FakeLinks links;
  late RatingUseCases rating;

  RatingUseCases create({String? url = storeUrl}) =>
      RatingUseCases(preferences, links, clock, _UtcDays(), url);

  setUp(() async {
    clock = _FakeClock();
    preferences = _FakePreferences();
    links = _FakeLinks();
    rating = create();
    await rating.onAppOpened();
  });

  /// Termina [times] compras e devolve se a última pediu a avaliação.
  Future<bool> finish(int times) async {
    var due = false;
    for (var i = 0; i < times; i++) {
      due = await rating.onFinished();
    }
    return due;
  }

  test('não pede antes de 14 dias de uso, mesmo com muitas compras', () async {
    clock.advanceDays(13);
    expect(await finish(5), isFalse);
  });

  test('não pede com menos de 3 compras', () async {
    clock.advanceDays(30);
    expect(await finish(2), isFalse);
    expect(await finish(1), isTrue);
  });

  test('abrir de novo não reinicia a contagem de dias', () async {
    clock.advanceDays(10);
    await rating.onAppOpened();
    clock.advanceDays(4);
    expect(await finish(3), isTrue);
  });

  test(
    'depois de "Agora não", volta só com 60 dias e mais 3 compras',
    () async {
      clock.advanceDays(14);
      expect(await finish(3), isTrue);
      await rating.onAsked();

      clock.advanceDays(59);
      expect(await finish(5), isFalse);
      clock.advanceDays(1);
      expect(await rating.onFinished(), isTrue);
      await rating.onAsked();

      clock.advanceDays(60);
      expect(await finish(2), isFalse);
      expect(await rating.onFinished(), isTrue);
    },
  );

  test('pede no máximo 3 vezes', () async {
    for (var i = 0; i < 3; i++) {
      clock.advanceDays(60);
      expect(await finish(3), isTrue);
      await rating.onAsked();
    }
    clock.advanceDays(365);
    expect(await finish(10), isFalse);
  });

  test('"Avaliar o app" abre a loja e o pedido não volta', () async {
    clock.advanceDays(14);
    expect(await finish(3), isTrue);
    await rating.onAsked();
    await rating.rate();
    expect(links.opened, [storeUrl]);

    clock.advanceDays(365);
    expect(await finish(10), isFalse);
  });

  test('sem loja neste celular, nunca pede', () async {
    rating = create(url: null);
    clock.advanceDays(30);
    expect(await finish(5), isFalse);
  });
}
