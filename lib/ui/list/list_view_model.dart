import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/src/ads/ads.dart';
import 'package:lista_de_compras/src/di/providers.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/ui/components/undo_notice.dart';
import 'package:lista_de_compras/ui/edit/edit_view_model.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';
import 'package:rxdart/rxdart.dart';

/// O que a lista mostra, atualizado a cada mudança no banco. As seções mostram só o que falta; os
/// riscados descem para "Já peguei", no fim (#121, plano §1.1).
final listUiStateProvider = StreamProvider<ListUiState>((ref) {
  final index = ref.watch(catalogIndexProvider);
  return ref.watch(observeListUseCaseProvider)().map((sections) {
    if (sections.isEmpty) return const ListEmpty();
    final pending = <SectionUi>[];
    for (final section in sections) {
      final rows = section.items
          .where((item) => !item.checked)
          .map((item) => item.toRow(index))
          .toList();
      if (rows.isNotEmpty) {
        pending.add(SectionUi(section.section.id, section.section.name, rows));
      }
    }
    final bought = [
      for (final section in sections)
        for (final item in section.items)
          if (item.checked) item.toRow(index),
    ];
    return ListContentState(
      bought.isEmpty ? pending : [...pending, SectionUi.bought(bought)],
    );
  });
});

/// A lista já respondeu? Enquanto não, a tela fica em branco e a abertura segue na tela.
final listStateProvider = Provider<ListUiState>(
  (ref) => ref
      .watch(listUiStateProvider)
      .maybeWhen(data: (state) => state, orElse: () => const ListLoading()),
);

/// Se há compras para mostrar no histórico (na versão grátis, nos últimos 30 dias; na completa, em
/// qualquer data): só então aparece "O que já comprei".
final hasHistoryProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(observePurchaseHistoryUseCaseProvider)()
      .map((history) => history.purchases.isNotEmpty),
);

/// Só sem a compra aparece o botão "Versão completa" (#88); some na hora em que a compra é liberada.
/// Durante o teste ele continua, para a pessoa poder comprar.
final canBuyFullVersionProvider = StreamProvider<bool>((ref) {
  final purchased = ref.watch(observePurchasedUseCaseProvider)();
  return purchased.map((owned) => !owned).startWith(!purchased.value);
});

/// Produtos já respondidos nesta tela: o cartão some no toque, sem esperar o banco (e sem toque duplo).
class AnsweredSuggestions extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  /// Marca a sugestão como respondida; `false` se já tinha sido (toque duplo).
  bool answer(String key) {
    if (state.contains(key)) return false;
    state = {...state, key};
    return true;
  }
}

final answeredSuggestionsProvider =
    NotifierProvider<AnsweredSuggestions, Set<String>>(AnsweredSuggestions.new);

final _overdueProvider = StreamProvider(
  (ref) => ref.watch(observeOverdueProductsUseCaseProvider)(),
);

/// "Está faltando?" (#64): o produto mais atrasado, um por vez; respondido, vem o próximo. `null`
/// quando nada está faltando.
final suggestionProvider = Provider<SuggestionUi?>((ref) {
  final overdue = ref.watch(_overdueProvider).value ?? const [];
  final answered = ref.watch(answeredSuggestionsProvider);
  final index = ref.watch(catalogIndexProvider);
  for (final product in overdue) {
    if (answered.contains(product.pattern.key)) continue;
    return SuggestionUi(
      product,
      product.pattern.name,
      product.daysSinceLastPurchase,
      iconForProduct(index, product.pattern.productId),
    );
  }
  return null;
});

/// Tela da lista (#50): o aviso a mostrar no meio da tela e as ações da pessoa. Riscar e tirar o
/// risco (#51), o "Terminei" (#57), o "Jogar a lista fora" (#58) e o "Tirar da lista" da edição
/// entram na pilha do "Desfazer"; [onNoticeClosed] desfaz a última ação com **Desfazer**.
///
/// Anúncios da versão grátis (#89, plano §3.7), pelos `AdsUseCases`: ao voltar da tela de adicionar e
/// ao sair da edição com algo mudado, a cada 3 vezes; depois de **Certo** ou **Desfazer** no aviso do
/// "Terminei" e do "Jogar a lista fora" (nunca quando o aviso some sozinho). Ao abrir o app, o aviso do
/// fim da primeira semana, uma vez só.
///
/// Pedido de avaliação na loja (plano §3.10), pelos `RatingUseCases`: o aviso do Terminei que sai sem
/// **Desfazer** conta a compra; no **Certo**, se for a vez, o pedido aparece no lugar do anúncio.
class ListViewModel extends Notifier<ListNotice?> {
  /// Aviso "Feijão saiu da lista." da edição que caiu na vez do anúncio: ele vem depois do aviso.
  ListNotice? _adAfterNotice;

  /// Aviso a mostrar; a tela chama [onNoticeClosed] quando ele sai.
  @override
  ListNotice? build() => null;

  /// Risca o produto que não estava riscado, ou tira o risco de quem estava ([checked] é o estado atual).
  Future<void> onToggleCheck(ListItemId id, {required bool checked}) async {
    await ref.read(setItemCheckedUseCaseProvider)(id, checked: !checked);
  }

  /// "Terminei": grava a compra, tira os riscados e mostra quantos foram comprados e quantos ficaram.
  Future<void> onFinish() async {
    final finished = await ref.read(finishShoppingUseCaseProvider)();
    if (finished != null) {
      state = FinishedNotice(finished.bought, finished.remaining);
    }
  }

  /// "Sim, jogar fora" da confirmação: tira todos os produtos, riscados ou não, e mostra o aviso.
  Future<void> onClearList() async {
    if (await ref.read(clearListUseCaseProvider)()) {
      state = const ClearedNotice();
    }
  }

  /// "Tirar da lista" de um produto: tira o produto e mostra o aviso com [name].
  Future<void> onRemove(ListItemId id, String name) async {
    if (await ref.read(removeItemUseCaseProvider)(id)) {
      state = RemovedNotice(name);
    }
  }

  /// **Sim, pôr na lista**: o produto entra na lista, na seção dele.
  Future<void> onAcceptSuggestion(SuggestionUi suggestion) async {
    if (!ref
        .read(answeredSuggestionsProvider.notifier)
        .answer(suggestion.product.pattern.key)) {
      return;
    }
    await ref.read(acceptSuggestionUseCaseProvider)(suggestion.product.pattern);
  }

  /// **Não**: o produto só volta no próximo ciclo (plano §3.4).
  Future<void> onDismissSuggestion(SuggestionUi suggestion) async {
    if (!ref
        .read(answeredSuggestionsProvider.notifier)
        .answer(suggestion.product.pattern.key)) {
      return;
    }
    await ref.read(dismissSuggestionUseCaseProvider)(suggestion.product);
  }

  /// O app abriu ou voltou para a frente: na vez, mostra o aviso do fim da primeira semana.
  Future<void> onAppOpened() async {
    await ref.read(ratingUseCasesProvider).onAppOpened();
    final ads = ref.read(adsUseCasesProvider);
    if (await ads.onAppOpened()) {
      await ads.onWeekNoticeShown();
      _adAfterNotice = null;
      state = const WeekEndingNotice();
    }
  }

  /// A pessoa voltou da tela de adicionar para a lista.
  Future<void> onBackFromAdd() async {
    final ads = ref.read(adsUseCasesProvider);
    if (await ads.count(AdMoment.backFromAdd) && await ads.canShow()) {
      await ads.show();
    }
  }

  /// A edição fechou. Produto tirado da lista mostra o aviso "Feijão saiu da lista."; se era a vez do
  /// anúncio, ele espera o aviso, como no "Terminei".
  Future<void> onEditClosed(EditOutcome outcome) async {
    if (outcome is EditUnchanged) return;
    final ads = ref.read(adsUseCasesProvider);
    final due = await ads.count(AdMoment.edit);
    if (outcome is EditRemoved) {
      final notice = RemovedNotice(outcome.name);
      _adAfterNotice = due ? notice : null;
      state = notice;
    } else if (due && await ads.canShow()) {
      await ads.show();
    }
  }

  /// O aviso [notice] saiu da tela: **Desfazer** desfaz a última ação. Depois de **Certo** ou
  /// **Desfazer** no aviso do "Terminei" e do "Jogar a lista fora", pode vir um anúncio; quando o aviso
  /// some sozinho, nunca (a pessoa pode já ter guardado o celular). No **Certo** do "Terminei", o
  /// pedido de avaliação, quando é a vez, toma o lugar do anúncio. **Avaliar o app** abre a loja.
  Future<void> onNoticeClosed(ListNotice notice, NoticeResult result) async {
    if (state == notice) state = null;
    final afterAd = identical(notice, _adAfterNotice);
    if (afterAd) _adAfterNotice = null;
    if (notice is RatingNotice) {
      if (result == NoticeResult.action) {
        await ref.read(ratingUseCasesProvider).rate();
      }
      return;
    }
    if (notice is FinishedNotice && result != NoticeResult.action) {
      final rating = ref.read(ratingUseCasesProvider);
      if (await rating.onFinished() && result == NoticeResult.dismissed) {
        await rating.onAsked();
        state = const RatingNotice();
        return;
      }
    }
    final wantsAd =
        result != NoticeResult.closed &&
        (notice is FinishedNotice || notice is ClearedNotice || afterAd);
    final undo = result == NoticeResult.action && notice is! WeekEndingNotice;
    if (!wantsAd && !undo) return;
    final ads = ref.read(adsUseCasesProvider);
    // Antes do "Desfazer": os riscados que ele devolve não são "estar comprando".
    final showAd = wantsAd && await ads.canShow();
    if (undo) await ref.read(undoLastActionUseCaseProvider)();
    if (showAd) await ads.show();
  }
}

final listViewModelProvider = NotifierProvider<ListViewModel, ListNotice?>(
  ListViewModel.new,
);
