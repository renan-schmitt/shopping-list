import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/domain/list_section.dart';
import 'package:lista_de_compras/src/domain/purchase.dart';

/// A lista de compras, guardada só no celular. A implementação fica em `data`; quem usa recebe esta
/// interface pelo Riverpod.
abstract interface class ShoppingListRepository {
  /// A lista agrupada por seção, na ordem típica do mercado, sem seções vazias. Dentro da seção, os
  /// itens ficam na ordem em que entraram; riscar ou editar não muda o lugar. Emite de novo a cada
  /// mudança.
  Stream<List<ListSection>> observeSections();

  /// Põe o item na lista, no fim da seção dele.
  Future<void> add(ListItem item);

  /// Grava a edição do item (nome, produto, seção, quantidade, detalhe e risco) sem mudar o lugar
  /// dele. Devolve o item como estava antes, para o "Desfazer", ou `null` se o item não está mais
  /// na lista.
  Future<ListItem?> update(ListItem item);

  /// Risca ou tira o risco do item. Devolve o item como estava antes, para o "Desfazer", ou `null`
  /// se nada mudou: o item não está mais na lista ou já estava assim.
  Future<ListItem?> setChecked(ListItemId id, {required bool checked});

  /// Tira o item da lista. O que volta serve para o "Desfazer" ([restore]).
  Future<RemovedItems> remove(ListItemId id);

  /// Joga a lista fora: tira todos os itens. O que volta serve para o "Desfazer" ([restore]).
  Future<RemovedItems> clear();

  /// Devolve à lista os itens tirados, com o mesmo `id` e no mesmo lugar de antes.
  Future<void> restore(RemovedItems removed);

  /// "Terminei": grava no histórico a compra com os itens riscados e tira esses itens da lista, tudo
  /// de uma vez. Os não riscados ficam para a próxima vez. Devolve `null` se nada estava riscado.
  Future<FinishedShopping?> finishShopping();

  /// "Desfazer" do "Terminei": apaga a compra do histórico e devolve os itens à lista.
  Future<void> undoFinishShopping(FinishedShopping finished);
}

/// O que o "Terminei" fez: a compra gravada, os itens tirados da lista (para o "Desfazer") e quantos
/// ficaram na lista.
class FinishedShopping {
  const FinishedShopping(this.purchase, this.removed, this.remaining);

  final Purchase purchase;
  final RemovedItems removed;
  final int remaining;

  /// Quantos produtos foram comprados.
  int get bought => purchase.items.length;
}

/// Item tirado da lista com o momento em que entrou nela, que dá o lugar dele.
class RemovedEntry {
  const RemovedEntry(this.item, this.addedAt);

  final ListItem item;
  final DateTime addedAt;
}

/// Itens tirados da lista, guardados do jeito que estavam para voltarem ao mesmo lugar. Quem usa só
/// passa adiante para [ShoppingListRepository.restore].
class RemovedItems {
  const RemovedItems(this.entries);

  /// Nada foi tirado (ex.: o item já não estava na lista).
  static const none = RemovedItems([]);

  final List<RemovedEntry> entries;

  /// Os itens tirados, na ordem em que estavam na lista.
  List<ListItem> get items => entries.map((entry) => entry.item).toList();

  bool get isEmpty => entries.isEmpty;
}

/// O histórico de compras ("O que já comprei"), gravado pelo "Terminei" e guardado só no celular.
abstract interface class PurchaseHistoryRepository {
  /// Compras feitas a partir de [since] (`null`: todas), da mais recente para a mais antiga, com os
  /// produtos na ordem em que estavam. Emite de novo a cada mudança.
  Stream<List<Purchase>> observePurchases({DateTime? since});

  /// Se há compra feita antes de [before]. Emite de novo a cada mudança.
  Stream<bool> observeHasPurchasesBefore(DateTime before);
}

/// Termo que a pessoa usa para cada produto do catálogo (plano §1.3), aprendido no celular: quem
/// escreve "cacetinho" passa a ver "cacetinho", e não "Pão francês", nas sugestões.
abstract interface class PreferredTermRepository {
  /// Guarda [term] como o termo da pessoa para o produto [productId], no lugar do anterior.
  Future<void> learn(String productId, String term);

  /// `id` do produto → termo aprendido, só para os produtos de [productIds] que têm termo.
  Future<Map<String, String>> preferredTerms(Iterable<String> productIds);
}

/// Seção que a pessoa escolheu para cada produto (plano §1.4, #56), aprendida no celular: quem põe
/// "sabão de coco" em Limpeza uma vez encontra o produto lá nas próximas. A chave é montada pelo
/// `RememberSectionUseCase`.
abstract interface class SectionChoiceRepository {
  /// Guarda [sectionId] como a seção do produto [key], no lugar da anterior.
  Future<void> learn(String key, String sectionId);

  /// Chave do produto → seção escolhida, de todas as escolhas (são poucas: só as que a pessoa mudou).
  Future<Map<String, String>> choices();
}

/// O "Não" que a pessoa respondeu ao "Está faltando?" (plano §3.4, #64), guardado no celular: o produto
/// só volta a ser sugerido depois de mais um intervalo inteiro. A chave é a do produto (`productKey`).
abstract interface class SuggestionDismissalRepository {
  /// Chave do produto → quando a pessoa disse "Não" pela última vez; emite de novo a cada "Não".
  Stream<Map<String, DateTime>> observeDismissals();

  /// Guarda o "Não" para o produto [key] em [at], no lugar do anterior.
  Future<void> dismiss(String key, DateTime at);
}
