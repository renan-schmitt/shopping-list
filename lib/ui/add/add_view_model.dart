import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/core/mutex.dart';
import 'package:lista_de_compras/src/di/providers.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/add_items.dart';
import 'package:lista_de_compras/src/domain/product_key.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/normalization/item_text_parser.dart';
import 'package:lista_de_compras/src/voice/voice.dart';
import 'package:lista_de_compras/ui/add/add_models.dart';
import 'package:lista_de_compras/ui/edit/edit_view_model.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';
import 'package:rxdart/rxdart.dart';

/// Tela de adicionar digitando (#53): a cada letra, busca no catálogo (`SearchProductsUseCase`) e
/// mostra as opções. Um toque põe o produto na lista, limpa o campo e avisa o que entrou; a tela
/// continua aberta para o próximo produto.
///
/// Se o produto já está na lista (`FindSameItemUseCase`), pergunta antes (#54): "Sim, mais um" soma
/// na quantidade do item que já está, pelo `EditItemUseCase` (o "Desfazer" desfaz); "Não" deixa
/// como está. Voltar a digitar também conta como "Não".
///
/// Falar (#60, #123): segurar o botão abre o microfone e soltar fecha. Na primeira vez vem antes a
/// explicação do microfone (`VoicePreferences`); depois, o pedido de microfone do sistema, se faltar.
/// O `ParseSpeechUseCase` separa os produtos, que entram direto na lista, menos os que já estão nela
/// (#127). (A conferência antes de pôr na lista é a #61.)
///
/// Colar a lista (#68) fica no [paste]. Voltar a digitar ou falar deixa a conferência de lado.
///
/// Com o campo vazio, "Você costuma comprar" ([usualProducts], #65) mostra os produtos de costume que
/// não estão na lista; um toque põe o produto na lista, sem pergunta.
///
/// O que entrou desde que a tela abriu aparece em [added] ("Adicionados", #122), o mais recente no
/// topo, como está na lista agora: com a quantidade nova depois do "Sim, mais um" e sem o que saiu da
/// lista.
///
/// Só a busca da última letra vale. Pôr na lista passa por um cadeado, para dois toques seguidos não
/// criarem duas linhas.
class AddViewModel extends Notifier<AddUiState> {
  /// Ids do que entrou desde que a tela abriu, o mais recente primeiro.
  final BehaviorSubject<List<ListItemId>> _addedIds = BehaviorSubject.seeded(
    const [],
  );
  final Mutex _addMutex = Mutex();
  int _searchGeneration = 0;
  StreamSubscription<VoiceEvent>? _voiceSubscription;
  int _voiceGeneration = 0;

  /// O dedo está no botão "Falar".
  bool _holding = false;

  /// O estado de agora, para os ajudantes da tela ([paste], [removal]).
  AddUiState get current => state;

  /// Troca o estado, para os ajudantes da tela.
  void emit(AddUiState value) => state = value;

  /// As dependências do app, para os ajudantes da tela.
  Ref get dependencies => ref;

  late final PasteReview paste;
  late final UsualSuggestions usual;
  late final AddedRemoval removal;

  @override
  AddUiState build() {
    final index = ref.watch(catalogIndexProvider);
    ref.onDispose(() {
      _addedIds.close();
      _voiceSubscription?.cancel();
    });
    paste = PasteReview(this);
    removal = AddedRemoval(this);
    usual = UsualSuggestions(
      products: ref
          .watch(observeUsualProductsUseCaseProvider)()
          .map(
            (products) => [
              for (final product in products)
                UsualUi(
                  product,
                  product.name,
                  iconForProduct(index, product.pattern.productId),
                ),
            ],
          ),
      put: (usual) => _addMutex.withLock(() async {
        final key = usual.product.pattern.key;
        final sections = await ref.read(observeListUseCaseProvider)().first;
        final onList = sections
            .expand((section) => section.items)
            .any((item) => productKey(item.productId, item.name, index) == key);
        if (!onList) {
          final item = await ref.read(acceptSuggestionUseCaseProvider)(
            usual.product.pattern,
            name: usual.name,
          );
          _remember([item.id]);
          final added = AddedUi(usual.name);
          state = state.query.isEmpty
              ? AddUiState(lastAdded: added)
              : state.copyWith(lastAdded: () => added);
        }
      }),
    );
    return const AddUiState();
  }

  /// "Adicionados" (#122): o que entrou desde que a tela abriu, como está na lista agora.
  Stream<List<ListRowUi>> get added {
    final index = ref.read(catalogIndexProvider);
    return Rx.combineLatest2(
      ref.read(observeListUseCaseProvider)(),
      _addedIds,
      (sections, ids) {
        final items = {
          for (final section in sections)
            for (final item in section.items) item.id.value: item,
        };
        return [
          for (final id in ids)
            if (items[id.value] case final item?) item.toRow(index),
        ];
      },
    );
  }

  /// Sem serviço de voz no celular, o botão "Falar" não aparece.
  bool get canSpeak => ref.read(voiceRecognizerProvider).isAvailable;

  /// O campo mudou: o texto entra na hora (o campo não pode esperar a busca) e a busca vem depois.
  Future<void> onQueryChange(String text) async {
    // Voltar a digitar fecha o aviso do produto tirado.
    removal.dismiss();
    // Escrever tira o recado da voz; a escuta continua.
    final voice = state.voice is VoiceListening ? state.voice : null;
    state = state.copyWith(
      query: text,
      lastAdded: () => null,
      repeated: () => null,
      voice: () => voice,
      review: () => null,
      pastedNothing: () => null,
    );
    final generation = ++_searchGeneration;
    final options = await ref.read(searchProductsUseCaseProvider)(text);
    if (generation != _searchGeneration || state.query != text) return;
    state = state.copyWith(
      found: options.found.map(_toOption).toList(),
      unknown: () =>
          options.unknown == null ? null : _toOption(options.unknown!),
      unknownFirst: options.unknownFirst,
    );
  }

  /// Põe a opção tocada na lista, ou pergunta se o produto já está nela.
  Future<void> onAdd(AddOptionUi option) async {
    _searchGeneration++;
    final query = state.query;
    await _addMutex.withLock(() async {
      final same = await ref.read(findSameItemUseCaseProvider)(option.item);
      if (same == null) {
        final items = await ref.read(addItemsUseCaseProvider)([option.item]);
        _remember(items.map((item) => item.id).toList());
        // Se a pessoa já voltou a digitar, o campo fica como está.
        state = state.query == query
            ? AddUiState(lastAdded: AddedUi(option.name))
            : state.copyWith(lastAdded: () => AddedUi(option.name));
      } else if (state.query == query) {
        state = state.copyWith(repeated: () => RepeatedUi(same.name, option));
      }
    });
  }

  /// "Sim, mais um": soma na quantidade do item que já está na lista.
  Future<void> onAddMore() async {
    final repeated = state.repeated;
    if (repeated == null) return;
    state = AddUiState(lastAdded: AddedUi(repeated.name, again: true));
    final item = repeated.option.item;
    await _addMutex.withLock(() async {
      // Lê de novo: o item pode ter mudado enquanto a pergunta estava na tela.
      final same = await ref.read(findSameItemUseCaseProvider)(item);
      if (same == null) {
        final items = await ref.read(addItemsUseCaseProvider)([item]);
        _remember(items.map((it) => it.id).toList());
      } else {
        await ref.read(editItemUseCaseProvider)(same.addMore(item.quantity));
        _remember([same.id]);
      }
    });
  }

  /// "Não": deixa a lista como está e limpa o campo.
  void onKeepAsIs() {
    if (state.repeated != null) state = const AddUiState();
  }

  /// Tecla "pronto" do teclado: põe na lista a primeira opção, se houver. Com a pergunta do produto
  /// repetido na tela, espera a resposta.
  Future<void> onSubmit() async {
    final current = state;
    if (current.query.trim().isEmpty || current.repeated != null) return;
    final first = current.unknownFirst
        ? current.unknown
        : (current.found.firstOrNull ?? current.unknown);
    if (first != null) await onAdd(first);
  }

  /// Apertou o botão "Falar": abre o microfone, se já pode (ver [_startSpeaking]).
  Future<void> onSpeakPress() async {
    if (state.voice is VoiceListening) return;
    _holding = true;
    await _startSpeaking();
  }

  /// Soltou o botão "Falar" (ou o app saiu da tela): fecha o microfone e o último trecho ainda
  /// entra. Um toque rápido ([short]) não ouve nada: lembra de segurar.
  void onSpeakRelease({bool short = false}) {
    final wasHolding = _holding;
    _holding = false;
    if (state.voice is! VoiceListening) return;
    if (short && wasHolding) {
      _cancelVoice();
      state = state.copyWith(
        voice: () => const VoiceMessage(VoiceMessageKind.holdToSpeak),
      );
    } else {
      ref.read(voiceRecognizerProvider).stop();
    }
  }

  /// A tela abriu: prepara o reconhecedor.
  Future<void> onOpen() async {
    if (canSpeak) await ref.read(voiceRecognizerProvider).prepare();
  }

  /// Resposta à explicação. "Usar o microfone" ([accepted]): ela não aparece mais e a pessoa aperta
  /// "Falar" de novo. "Escrever": na próxima vez ela aparece de novo.
  Future<void> onNoticeAnswer({required bool accepted}) async {
    if (!accepted) {
      state = state.copyWith(voice: () => null);
      return;
    }
    await ref.read(voicePreferencesProvider).setNoticeShown();
    final hasMicrophone = await ref
        .read(voiceRecognizerProvider)
        .hasMicrophone();
    state = state.copyWith(
      voice: () => hasMicrophone ? null : const VoiceAskingPermission(),
    );
  }

  /// Pede ao sistema o microfone, quando o estado é [VoiceAskingPermission]. Com permissão, a pessoa
  /// aperta "Falar" de novo.
  Future<void> onMicrophonePermissionRequest() async {
    final granted = await ref.read(voiceRecognizerProvider).requestMicrophone();
    state = state.copyWith(
      voice: () =>
          granted ? null : const VoiceMessage(VoiceMessageKind.noMicrophone),
    );
  }

  /// Saindo da tela: na próxima vez ela abre com o campo vazio.
  void onClose() {
    removal.dismiss();
    _searchGeneration++;
    _cancelVoice();
    state = const AddUiState();
    _addedIds.add(const []);
  }

  /// Põe os [ids] no topo de "Adicionados"; quem já estava sobe.
  void _remember(List<ListItemId> ids) {
    final current = _addedIds.value;
    _addedIds.add([
      ...ids.reversed,
      ...current.where((id) => !ids.contains(id)),
    ]);
  }

  void _cancelVoice() {
    _voiceGeneration++;
    _voiceSubscription?.cancel();
    _voiceSubscription = null;
  }

  /// Antes de ouvir: a explicação, se a escuta pode sair do celular e ela ainda não apareceu; o pedido
  /// de microfone, se falta. Se a pessoa já soltou o botão nesse meio tempo, lembra de segurar.
  Future<void> _startSpeaking() async {
    final recognizer = ref.read(voiceRecognizerProvider);
    final needsNotice =
        await recognizer.mayUseInternet() &&
        !await ref.read(voicePreferencesProvider).wasNoticeShown();
    final hasMicrophone = await recognizer.hasMicrophone();
    final VoiceUi? voice = needsNotice
        ? const VoiceNotice()
        : !hasMicrophone
        ? const VoiceAskingPermission()
        : !_holding
        ? const VoiceMessage(VoiceMessageKind.holdToSpeak)
        : null;
    if (voice == null) {
      await _listen();
    } else {
      _holding = false;
      state = state.copyWith(
        voice: () => voice,
        lastAdded: () => null,
        repeated: () => null,
        review: () => null,
      );
    }
  }

  Future<void> _listen() async {
    _cancelVoice();
    final generation = _voiceGeneration;
    state = state.copyWith(
      voice: () => const VoiceListening(),
      lastAdded: () => null,
      repeated: () => null,
      review: () => null,
      pastedNothing: () => null,
    );
    final segments = <List<String>>[];
    VoiceMessageKind? problem;
    final done = Completer<void>();
    _voiceSubscription = ref
        .read(voiceRecognizerProvider)
        .listen()
        .listen(
          (event) {
            switch (event) {
              case VoicePartial(:final text):
                _updateListening(
                  (listening) => listening.copyWith(partial: text),
                );
              case VoiceHeard(:final alternatives):
                segments.add(alternatives);
                _updateListening(
                  (listening) => listening.copyWith(
                    heard: [...listening.heard, alternatives.first],
                    partial: '',
                  ),
                );
              case VoiceNoInternet():
                problem = VoiceMessageKind.noInternet;
              case VoiceUnavailable():
                problem = VoiceMessageKind.unavailable;
            }
          },
          onError: (Object _) {
            problem = VoiceMessageKind.unavailable;
            if (!done.isCompleted) done.complete();
          },
          onDone: () {
            if (!done.isCompleted) done.complete();
          },
        );
    await done.future;
    if (generation != _voiceGeneration) return;
    final items = ref.read(parseSpeechUseCaseProvider)(segments);
    if (items.isEmpty) {
      state = state.copyWith(
        voice: () => VoiceMessage(problem ?? VoiceMessageKind.notUnderstood),
      );
    } else {
      final added = await _addMutex.withLock(() => _addOneByOne(items));
      state = state.copyWith(
        voice: () => problem == null ? null : VoiceMessage(problem!),
        lastAdded: () => added,
      );
    }
  }

  /// Põe na lista o que foi falado ou colado, um por vez, menos o que já está nela (#127): o mesmo do
  /// "Não" na pergunta de produto repetido. Um por vez, para o repetido na mesma fala também ficar de fora.
  Future<AddedUi> _addOneByOne(List<ParsedItem> items) async {
    final entered = <ParsedItem>[];
    final alreadyOnList = <String>[];
    for (final item in items) {
      final same = await ref.read(findSameItemUseCaseProvider)(item);
      if (same == null) {
        final added = await ref.read(addItemsUseCaseProvider)([item]);
        _remember(added.map((it) => it.id).toList());
        entered.add(item);
      } else if (!alreadyOnList.contains(same.name)) {
        alreadyOnList.add(same.name);
      }
    }
    return AddedUi(
      entered.firstOrNull?.name ?? '',
      count: entered.length,
      alreadyOnList: alreadyOnList,
    );
  }

  void _updateListening(VoiceListening Function(VoiceListening) change) {
    final voice = state.voice;
    if (voice is VoiceListening) {
      state = state.copyWith(voice: () => change(voice));
    }
  }

  AddOptionUi _toOption(ParsedItem item) {
    final index = ref.read(catalogIndexProvider);
    final product = item.match?.product;
    return AddOptionUi(
      item: item,
      name: item.name,
      detail: item.detail,
      quantity: item.quantity,
      icon: index.icon(
        product?.id,
        product?.sectionId ?? CatalogSection.otherId,
      ),
    );
  }
}

final addViewModelProvider = NotifierProvider<AddViewModel, AddUiState>(
  AddViewModel.new,
);

/// "Adicionados" (#122), para a tela.
final addedProvider = StreamProvider<List<ListRowUi>>((ref) {
  ref.watch(addViewModelProvider);
  return ref.read(addViewModelProvider.notifier).added;
});

/// "Você costuma comprar" (#65), para a tela.
final usualProductsProvider = StreamProvider<List<UsualUi>>(
  (ref) => ref.read(addViewModelProvider.notifier).usual.products,
);

/// O produto que saiu da lista pela lixeira de "Adicionados", para o aviso com **Desfazer** (2026-11-23).
final removedProvider = StreamProvider<String?>(
  (ref) => ref.read(addViewModelProvider.notifier).removal.removed,
);

/// "Você costuma comprar" (#65): os [products] de costume e o toque num deles ([onAdd]), que [put] põe
/// na lista e avisa. O produto tocado some na hora, sem esperar o banco, e um segundo toque não faz
/// nada; ele sai de `pending` quando a lista atualizada já o deixa de fora, para voltar se a pessoa
/// tirar o produto da lista.
class UsualSuggestions {
  UsualSuggestions({
    required Stream<List<UsualUi>> products,
    required this.put,
  }) {
    this.products = Rx.combineLatest2(products, _pending, (
      List<UsualUi> usual,
      Set<String> putting,
    ) {
      final keys = usual.map((it) => it.product.pattern.key).toSet();
      if (putting.any((key) => !keys.contains(key))) {
        scheduleMicrotask(
          () => _pending.add(_pending.value.where(keys.contains).toSet()),
        );
      }
      return usual
          .where((it) => !putting.contains(it.product.pattern.key))
          .toList();
    }).shareValueSeeded(const []);
  }

  final Future<void> Function(UsualUi) put;
  final BehaviorSubject<Set<String>> _pending = BehaviorSubject.seeded(
    const {},
  );

  late final Stream<List<UsualUi>> products;

  /// Tocou num produto: entra na lista com o nome que a pessoa usa.
  Future<void> onAdd(UsualUi usual) async {
    final key = usual.product.pattern.key;
    if (_pending.value.contains(key)) return;
    _pending.add({..._pending.value, key});
    await put(usual);
  }
}

/// Lixeira de "Adicionados" (2026-11-23): [remove] tira o produto da lista e guarda o nome em
/// [removed], para o aviso "Leite saiu da lista." com **Desfazer** e **Certo**. O produto continua
/// lembrado em "Adicionados", para voltar ao mesmo lugar com o **Desfazer**.
class AddedRemoval {
  AddedRemoval(this._model);

  final AddViewModel _model;
  final BehaviorSubject<String?> _removed = BehaviorSubject.seeded(null);

  Stream<String?> get removed => _removed;

  Future<void> remove(ListRowUi row) async {
    if (await _model.dependencies.read(removeItemUseCaseProvider)(row.id)) {
      _removed.add(row.name);
    }
  }

  /// O aviso saiu da tela; com [undo] (**Desfazer**), o produto volta.
  Future<void> onNoticeClosed({required bool undo}) async {
    _removed.add(null);
    if (undo) await _model.dependencies.read(undoLastActionUseCaseProvider)();
  }

  /// Fecha o aviso sem desfazer (a pessoa voltou a digitar ou saiu da tela).
  void dismiss() => _removed.add(null);
}

/// Colar a lista (#68) e receber pelo "Compartilhar" (#135): o texto vira produtos pelo
/// `ParsePastedListUseCase` e aparece para conferir (`AddUiState.review`). A pessoa tira o que não
/// quer e toca em **Pôr na lista**; o que já está na lista não entra de novo, como na voz.
///
/// Tocar num produto abre a edição ([onEdit], #136): nome, quantidade com Menos / Mais e detalhe,
/// como na edição de um produto da lista, sem gravar nada. Ao voltar ([onEditClose]), o produto fica
/// mudado no mesmo lugar da conferência. Nome em branco mantém o nome anterior.
class PasteReview {
  PasteReview(this._model);

  final AddViewModel _model;

  Ref get _ref => _model.dependencies;

  /// Tocou em **Colar a lista**: separa os produtos do [text] copiado e abre a conferência com os
  /// que ainda não estão na lista. Se todos já estão, só avisa; sem produto, "Não achei".
  Future<void> onPaste(String text) => _review(text, PasteSource.copied);

  /// Chegou um texto pelo "Compartilhar" do celular (#135): o mesmo do [onPaste], e uma conferência
  /// aberta dá lugar à nova. O texto nunca vai para log.
  Future<void> onShared(String text) => _review(text, PasteSource.shared);

  Future<void> _review(String text, PasteSource source) async {
    final items = _ref.read(parsePastedListUseCaseProvider)(text);
    final fresh = <ParsedItem>[];
    final alreadyOnList = <String>[];
    for (final item in items) {
      final same = await _ref.read(findSameItemUseCaseProvider)(item);
      if (same == null) {
        fresh.add(item);
      } else if (!alreadyOnList.contains(same.name)) {
        alreadyOnList.add(same.name);
      }
    }
    _model.emit(
      items.isEmpty
          ? AddUiState(pastedNothing: source)
          : fresh.isEmpty
          ? AddUiState(
              lastAdded: AddedUi('', count: 0, alreadyOnList: alreadyOnList),
            )
          : AddUiState(
              review: ReviewUi(
                items: fresh.map(_model._toOption).toList(),
                alreadyOnList: alreadyOnList,
              ),
            ),
    );
  }

  /// Lixeira na conferência: o produto não entra. Sem nenhum, a conferência fecha.
  void onRemove(AddOptionUi option) {
    final review = _model.current.review;
    if (review == null) return;
    final items = review.items.where((it) => it != option).toList();
    _model.emit(
      _model.current.copyWith(
        review: () => items.isEmpty ? null : review.copyWith(items: items),
      ),
    );
  }

  /// **Pôr na lista**: os produtos conferidos entram, um por vez, e o aviso diz quantos.
  Future<void> onConfirm() async {
    final review = _model.current.review;
    if (review == null) return;
    _model.emit(const AddUiState());
    final added = await _model._addMutex.withLock(
      () => _model._addOneByOne(review.items.map((it) => it.item).toList()),
    );
    final alreadyOnList = {
      ...review.alreadyOnList,
      ...added.alreadyOnList,
    }.toList();
    _model.emit(
      _model.current.copyWith(
        lastAdded: () => added.copyWith(alreadyOnList: alreadyOnList),
      ),
    );
  }

  /// **Deixa pra lá** (ou o voltar do celular): nada entra.
  void onDismiss() {
    _model.emit(_model.current.copyWith(review: () => null));
  }

  /// Tocou num produto da conferência: abre a edição dele.
  void onEdit(AddOptionUi option) {
    final review = _model.current.review;
    if (review == null) return;
    final index = review.items.indexOf(option);
    if (index < 0) return;
    final item = option.item;
    final draft = _editingOf(item, item.name, item.detail ?? '', item.quantity);
    _model.emit(
      _model.current.copyWith(
        review: () =>
            review.copyWith(editing: () => ReviewEditing(index, draft)),
      ),
    );
  }

  void onEditName(String name) => _updateDraft(
    (base, draft) => _editingOf(base, name, draft.detail, draft.quantity),
  );

  void onEditDetail(String detail) => _updateDraft(
    (base, draft) => _editingOf(base, draft.name, detail, draft.quantity),
  );

  void onEditIncrease() => _updateDraft((base, draft) {
    final quantity = base
        .copyWith()
        .withQuantityAndDetail(draft.quantity, base.detail)
        .toListItem()
        .increaseQuantity()
        .quantity;
    return _editingOf(base, draft.name, draft.detail, quantity);
  });

  void onEditDecrease() => _updateDraft((base, draft) {
    final quantity = base
        .withQuantityAndDetail(draft.quantity, base.detail)
        .toListItem()
        .decreaseQuantity()
        .quantity;
    return _editingOf(base, draft.name, draft.detail, quantity);
  });

  /// "Voltar para a lista recebida" (ou o voltar do celular): o produto fica como está no rascunho.
  void onEditClose() {
    final review = _model.current.review;
    final editing = review?.editing;
    if (review == null || editing == null) return;
    final base = review.items[editing.index].item;
    final draft = editing.draft;
    final changed = _draftOf(base, draft.name, draft.detail, draft.quantity);
    final items = [...review.items]
      ..[editing.index] = _model._toOption(changed);
    _model.emit(
      _model.current.copyWith(
        review: () => review.copyWith(items: items, editing: () => null),
      ),
    );
  }

  /// O produto como ficaria com o rascunho.
  ParsedItem _draftOf(
    ParsedItem base,
    String name,
    String detail,
    Quantity? quantity,
  ) {
    final trimmed = detail.trim();
    return _ref
        .read(renameItemUseCaseProvider)
        .parsed(base, name)
        .withQuantityAndDetail(quantity, trimmed.isEmpty ? null : trimmed);
  }

  EditEditing _editingOf(
    ParsedItem base,
    String name,
    String detail,
    Quantity? quantity,
  ) {
    final item = _draftOf(base, name, detail, quantity);
    return EditEditing(
      name: name,
      detail: detail,
      quantity: quantity,
      canDecrease: item.toListItem().canDecreaseQuantity,
      icon: _model._toOption(item).icon,
    );
  }

  /// Muda o rascunho do produto aberto; [change] recebe o produto como veio e o rascunho atual.
  void _updateDraft(
    EditEditing Function(ParsedItem base, EditEditing draft) change,
  ) {
    final review = _model.current.review;
    final editing = review?.editing;
    if (review == null || editing == null) return;
    final base = review.items[editing.index].item;
    _model.emit(
      _model.current.copyWith(
        review: () => review.copyWith(
          editing: () =>
              ReviewEditing(editing.index, change(base, editing.draft)),
        ),
      ),
    );
  }
}
