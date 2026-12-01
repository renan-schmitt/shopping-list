import 'package:equatable/equatable.dart';
import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/core/clock.dart';
import 'package:lista_de_compras/src/domain/calendar.dart';
import 'package:lista_de_compras/src/domain/list_section.dart';
import 'package:lista_de_compras/src/domain/product_key.dart';
import 'package:lista_de_compras/src/domain/purchase.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';
import 'package:lista_de_compras/src/premium/features.dart';
import 'package:lista_de_compras/src/premium/full_version_trial.dart';
import 'package:lista_de_compras/src/premium/premium_access.dart';
import 'package:lista_de_compras/src/premium/premium_repository.dart';
import 'package:lista_de_compras/src/prediction/purchase_pattern.dart';
import 'package:rxdart/rxdart.dart';

/// A lista agrupada por seção, na ordem típica do mercado e sem seções vazias; emite de novo a cada
/// mudança ([ShoppingListRepository.observeSections]).
class ObserveListUseCase {
  const ObserveListUseCase(this._repository);

  final ShoppingListRepository _repository;

  Stream<List<ListSection>> call() => _repository.observeSections();
}

/// Produto que está faltando, com [daysSinceLastPurchase] para a frase "Faz 12 dias que você comprou café".
class OverdueProduct extends Equatable {
  const OverdueProduct(this.pattern, this.daysSinceLastPurchase);

  final PurchasePattern pattern;
  final int daysSinceLastPurchase;

  @override
  List<Object?> get props => [pattern, daysSinceLastPurchase];
}

/// Produtos que estão faltando (plano §3.4, #63), do mais atrasado (em relação ao intervalo de cada
/// um) para o menos atrasado: a base de "Está faltando?" (#64). Usa o histórico inteiro, também na
/// versão grátis (plano §5), e deixa de fora o que já está na lista, riscado ou não, e o que a pessoa
/// dispensou com "Não" até o próximo ciclo (`DismissSuggestionUseCase`, #64).
///
/// Emite de novo quando o histórico, a lista ou os "Não" mudam; a virada do dia só conta na próxima
/// emissão.
class ObserveOverdueProductsUseCase {
  const ObserveOverdueProductsUseCase(
    this._history,
    this._list,
    this._dismissals,
    this._index,
    this._clock, [
    this._zone = const SystemDayZone(),
  ]);

  final PurchaseHistoryRepository _history;
  final ShoppingListRepository _list;
  final SuggestionDismissalRepository _dismissals;
  final CatalogIndex _index;
  final Clock _clock;
  final DayZone _zone;

  Stream<List<OverdueProduct>> call() => Rx.combineLatest3(
    _history.observePurchases(),
    _list.observeSections(),
    _dismissals.observeDismissals(),
    (
      List<Purchase> purchases,
      List<ListSection> sections,
      Map<String, DateTime> dismissed,
    ) {
      final today = _zone.dateOf(_clock.now());
      final onList = {
        for (final section in sections)
          for (final item in section.items)
            productKey(item.productId, item.name, _index),
      };
      final patterns =
          purchasePatterns(purchases, _index, _zone).where((pattern) {
            final dismissedAt = dismissed[pattern.key];
            final dismissedOn = dismissedAt == null
                ? null
                : _zone.dateOf(dismissedAt);
            return !onList.contains(pattern.key) &&
                pattern.isOverdue(today, dismissedOn);
          }).toList()..sort((a, b) {
            final byRatio = b
                .overdueRatio(today)
                .compareTo(a.overdueRatio(today));
            return byRatio != 0 ? byRatio : a.name.compareTo(b.name);
          });
      return [
        for (final pattern in patterns)
          OverdueProduct(pattern, pattern.daysSinceLastPurchase(today)),
      ];
    },
  );
}

/// Produto de costume, com o [name] que a pessoa usa para ele: o termo preferido ou o da última compra.
class UsualProduct extends Equatable {
  const UsualProduct(this.pattern, this.name);

  final PurchasePattern pattern;
  final String name;

  @override
  List<Object?> get props => [pattern, name];
}

/// "Você costuma comprar" na tela de adicionar (plano §1.2 e §3.4, #65): os produtos que a pessoa
/// compra com regularidade e ainda não estão na lista, riscados ou não. Vale a mesma regra do "Está
/// faltando?" para confiar no padrão (3 compras, intervalo de 2 dias ou mais) e para parar de sugerir
/// ([PurchasePattern.isActive]), mas o produto não precisa estar faltando: aqui a pessoa está
/// escolhendo. Por isso o "Não" do "Está faltando?" não esconde nada aqui.
///
/// Vem do mais perto de acabar (em relação ao intervalo de cada um) para o menos, no máximo [limit].
/// O nome é o termo preferido da pessoa ([PreferredTermRepository], #44) ou, sem ele, o da última
/// compra.
class ObserveUsualProductsUseCase {
  const ObserveUsualProductsUseCase(
    this._history,
    this._list,
    this._preferredTerms,
    this._index,
    this._clock, [
    this._zone = const SystemDayZone(),
  ]);

  /// Quantos produtos aparecem, para a tela não virar uma lista longa com a fonte grande.
  static const limit = 8;

  final PurchaseHistoryRepository _history;
  final ShoppingListRepository _list;
  final PreferredTermRepository _preferredTerms;
  final CatalogIndex _index;
  final Clock _clock;
  final DayZone _zone;

  Stream<List<UsualProduct>> call() =>
      Rx.combineLatest2(_history.observePurchases(), _list.observeSections(), (
        List<Purchase> purchases,
        List<ListSection> sections,
      ) {
        final today = _zone.dateOf(_clock.now());
        final onList = {
          for (final section in sections)
            for (final item in section.items)
              productKey(item.productId, item.name, _index),
        };
        return (purchasePatterns(purchases, _index, _zone)
                .where(
                  (pattern) =>
                      !onList.contains(pattern.key) && pattern.isActive(today),
                )
                .toList()
              ..sort((a, b) {
                final byRatio = b
                    .overdueRatio(today)
                    .compareTo(a.overdueRatio(today));
                return byRatio != 0 ? byRatio : a.name.compareTo(b.name);
              }))
            .take(limit)
            .toList();
      }).asyncMap((patterns) async {
        final terms = await _preferredTerms.preferredTerms(
          patterns.map((pattern) => pattern.productId).nonNulls,
        );
        return [
          for (final pattern in patterns)
            UsualProduct(
              pattern,
              (pattern.productId == null ? null : terms[pattern.productId]) ??
                  pattern.name,
            ),
        ];
      });
}

/// Compra do histórico com há quantos dias ela foi feita: 0 é hoje, 1 é ontem.
class PastPurchase extends Equatable {
  const PastPurchase(this.purchase, this.daysAgo);

  final Purchase purchase;
  final int daysAgo;

  @override
  List<Object?> get props => [purchase, daysAgo];
}

/// O que "O que já comprei" mostra: as [purchases] da mais recente para a mais antiga e se há compras
/// mais antigas guardadas que a versão grátis não mostra ([hasOlder], #90).
class PurchaseHistory extends Equatable {
  const PurchaseHistory(this.purchases, {required this.hasOlder});

  final List<PastPurchase> purchases;
  final bool hasOlder;

  @override
  List<Object?> get props => [purchases, hasOlder];
}

/// "O que já comprei" (#66, plano §1.5): as compras da mais recente para a mais antiga, cada uma com
/// há quantos dias foi feita, contados em dias do calendário no fuso do celular (a compra de ontem às
/// 23h é "ontem" mesmo hoje à 1h). A tela monta a frase ("ontem", "há 12 dias").
///
/// Grátis, só os últimos [freeHistoryDays] dias (plano §5): de hoje até há 30 dias; as compras mais
/// antigas continuam no banco. A versão completa vê tudo, na hora em que a compra é liberada (#90).
class ObservePurchaseHistoryUseCase {
  const ObservePurchaseHistoryUseCase(
    this._repository,
    this._observeFeatures,
    this._clock, [
    this._zone = const SystemDayZone(),
  ]);

  /// Quantos dias de histórico a versão grátis mostra (plano §5).
  static const freeHistoryDays = 30;

  final PurchaseHistoryRepository _repository;
  final ObserveFeaturesUseCase _observeFeatures;
  final Clock _clock;
  final DayZone _zone;

  Stream<PurchaseHistory> call() => _observeFeatures()
      .map((features) => features.historyDays)
      .switchMap(_observe);

  Stream<PurchaseHistory> _observe(int? historyDays) {
    final today = _zone.dateOf(_clock.now());
    final since = historyDays == null
        ? null
        : _zone.startOfDay(today.minusDays(historyDays));
    final purchases = _repository
        .observePurchases(since: since)
        .map(
          (purchases) => [
            for (final purchase in purchases)
              // Relógio do celular atrasado: a compra "do futuro" fica como de hoje.
              PastPurchase(
                purchase,
                _zone.dateOf(purchase.date).daysUntil(today).clamp(0, 1 << 30),
              ),
          ],
        );
    final hasOlder = since == null
        ? Stream.value(false)
        : _repository.observeHasPurchasesBefore(since);
    return Rx.combineLatest2(purchases, hasOlder, (
      List<PastPurchase> purchases,
      bool hasOlder,
    ) {
      return PurchaseHistory(purchases, hasOlder: hasOlder);
    });
  }
}

/// Se a versão completa está liberada (plano §5), por compra ou pelo teste; muda na hora em que a
/// compra é liberada ou o teste acaba.
class ObservePremiumUseCase {
  const ObservePremiumUseCase(this._access);

  final PremiumAccess _access;

  ValueStream<bool> call() => _access.hasFullVersion;
}

/// Se a pessoa **comprou** a versão completa (o teste não conta): é o que decide se a tela "Versão
/// completa" ainda oferece a compra.
class ObservePurchasedUseCase {
  const ObservePurchasedUseCase(this._access);

  final PremiumAccess _access;

  ValueStream<bool> call() => _access.isPurchased;
}

/// O que está liberado (plano §5); muda na hora em que a compra é liberada ou o teste acaba. As
/// telas perguntam por uma funcionalidade com [Features.isUnlocked], nunca por "é premium?".
class ObserveFeaturesUseCase {
  const ObserveFeaturesUseCase(this._access);

  final PremiumAccess _access;

  Stream<Features> call() => _access.hasFullVersion.map(Features.of).distinct();

  /// O que está liberado neste instante, para conferir na hora (ex.: antes de mostrar um anúncio).
  Features current() => Features.of(_access.hasFullVersion.value);
}

/// Como está o teste da versão completa.
class ObserveTrialUseCase {
  const ObserveTrialUseCase(this._trial);

  final FullVersionTrial _trial;

  ValueStream<TrialStatus> call() => _trial.status;
}

/// "Testar a versão completa": começa o teste de alguns dias, uma vez só.
class StartTrialUseCase {
  const StartTrialUseCase(this._trial);

  final FullVersionTrial _trial;

  Future<void> call() => _trial.start();
}

/// Preço da versão completa formatado pela loja, ou `null` se a loja não respondeu.
class GetPremiumPriceUseCase {
  const GetPremiumPriceUseCase(this._repository);

  final PremiumRepository _repository;

  Future<String?> call() => _repository.price();
}

/// "Comprar a versão completa": abre a janela de pagamento da loja.
class BuyPremiumUseCase {
  const BuyPremiumUseCase(this._repository);

  final PremiumRepository _repository;

  Future<PurchaseResult> call() => _repository.buy();
}

/// "Já comprei": procura a compra na conta da loja (celular novo, app reinstalado).
class RestorePremiumUseCase {
  const RestorePremiumUseCase(this._repository);

  final PremiumRepository _repository;

  Future<RestoreResult> call() => _repository.restore();
}
