import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/domain/observe_products.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/normalization/item_text_parser.dart';
import 'package:lista_de_compras/ui/edit/edit_view_model.dart';

/// De onde veio a lista: copiada e colada (#68) ou recebida pelo "Compartilhar" do celular (#135).
enum PasteSource { copied, shared }

/// Estado da tela de adicionar.
class AddUiState extends Equatable {
  const AddUiState({
    this.query = '',
    this.found = const [],
    this.unknown,
    this.unknownFirst = false,
    this.lastAdded,
    this.repeated,
    this.voice,
    this.review,
    this.pastedNothing,
  });

  /// O que está no campo, como a pessoa digitou.
  final String query;

  /// Produtos do catálogo achados para o [query].
  final List<AddOptionUi> found;

  /// O texto como está, para o produto que o app não conhece (#49).
  final AddOptionUi? unknown;

  /// O [unknown] aparece antes do [found]: só houve batidas aproximadas (2026-11-23).
  final bool unknownFirst;

  /// Último produto que entrou na lista, para o aviso "Adicionado: Leite.".
  final AddedUi? lastAdded;

  /// Produto que já estava na lista, para a pergunta "Leite já está na lista. Quer mais um?" (#54).
  final RepeatedUi? repeated;

  /// Falar os produtos (#60): explicação, escuta ou recado; `null` quando a voz não está em uso.
  final VoiceUi? voice;

  /// Conferência da lista colada (#68), antes de pôr na lista; `null` fora dela.
  final ReviewUi? review;

  /// O texto colado ou recebido não tinha produto: de onde ele veio, para o recado ("Não achei
  /// produtos no texto copiado." ou "Não achei produtos na mensagem."); `null` fora dele.
  final PasteSource? pastedNothing;

  /// As opções da busca estão na tela (#122): há o que mostrar e nenhuma pergunta, explicação ou
  /// escuta na frente. Enquanto isso, "Adicionados" fica escondido.
  bool get showsOptions =>
      (found.isNotEmpty || unknown != null) &&
      repeated == null &&
      review == null &&
      voice is! VoiceNotice &&
      voice is! VoiceListening;

  /// Cópia com campos trocados. Os que aceitam `null` recebem uma função que devolve o novo valor
  /// (`() => null` apaga).
  AddUiState copyWith({
    String? query,
    List<AddOptionUi>? found,
    ValueGetter<AddOptionUi?>? unknown,
    bool? unknownFirst,
    ValueGetter<AddedUi?>? lastAdded,
    ValueGetter<RepeatedUi?>? repeated,
    ValueGetter<VoiceUi?>? voice,
    ValueGetter<ReviewUi?>? review,
    ValueGetter<PasteSource?>? pastedNothing,
  }) => AddUiState(
    query: query ?? this.query,
    found: found ?? this.found,
    unknown: unknown != null ? unknown() : this.unknown,
    unknownFirst: unknownFirst ?? this.unknownFirst,
    lastAdded: lastAdded != null ? lastAdded() : this.lastAdded,
    repeated: repeated != null ? repeated() : this.repeated,
    voice: voice != null ? voice() : this.voice,
    review: review != null ? review() : this.review,
    pastedNothing: pastedNothing != null ? pastedNothing() : this.pastedNothing,
  );

  @override
  List<Object?> get props => [
    query,
    found,
    unknown,
    unknownFirst,
    lastAdded,
    repeated,
    voice,
    review,
    pastedNothing,
  ];
}

/// Conferência (#68): os produtos entendidos na lista colada que ainda não estão na lista ([items]),
/// na ordem do texto, e os nomes dos que já estão nela ([alreadyOnList]), que não entram de novo.
/// Com [editing], um produto está aberto para mudar (#136), na tela de edição.
class ReviewUi extends Equatable {
  const ReviewUi({
    required this.items,
    this.alreadyOnList = const [],
    this.editing,
  });

  final List<AddOptionUi> items;
  final List<String> alreadyOnList;
  final ReviewEditing? editing;

  ReviewUi copyWith({
    List<AddOptionUi>? items,
    ValueGetter<ReviewEditing?>? editing,
  }) => ReviewUi(
    items: items ?? this.items,
    alreadyOnList: alreadyOnList,
    editing: editing != null ? editing() : this.editing,
  );

  @override
  List<Object?> get props => [items, alreadyOnList, editing];
}

/// Produto da conferência aberto para mudar (#136): a posição dele em [ReviewUi.items] e o rascunho
/// na tela, como na edição de um produto da lista.
class ReviewEditing extends Equatable {
  const ReviewEditing(this.index, this.draft);

  final int index;
  final EditEditing draft;

  @override
  List<Object?> get props => [index, draft];
}

/// O que entrou na lista: [again] quando a pessoa respondeu "Sim, mais um". Pela voz podem entrar
/// vários de uma vez: com [count] maior que 1, o aviso diz quantos ("Adicionados: 3 produtos.").
class AddedUi extends Equatable {
  const AddedUi(
    this.name, {
    this.again = false,
    this.count = 1,
    this.alreadyOnList = const [],
  });

  final String name;
  final bool again;
  final int count;

  /// Falados que já estavam na lista e não entraram de novo (#127), com o nome que têm na lista.
  /// Com [count] 0, nada entrou: o aviso só diz o que já estava.
  final List<String> alreadyOnList;

  AddedUi copyWith({List<String>? alreadyOnList}) => AddedUi(
    name,
    again: again,
    count: count,
    alreadyOnList: alreadyOnList ?? this.alreadyOnList,
  );

  @override
  List<Object?> get props => [name, again, count, alreadyOnList];
}

/// Etapas de falar os produtos (#60, plano §3.3).
sealed class VoiceUi extends Equatable {
  const VoiceUi();
}

/// Explicação do microfone e do envio do som para fora, na primeira vez.
class VoiceNotice extends VoiceUi {
  const VoiceNotice();

  @override
  List<Object?> get props => const [];
}

/// Esperando a pessoa responder ao pedido de microfone do sistema.
class VoiceAskingPermission extends VoiceUi {
  const VoiceAskingPermission();

  @override
  List<Object?> get props => const [];
}

/// Ouvindo: os trechos já entendidos ([heard]) e o que está aparecendo agora ([partial]).
class VoiceListening extends VoiceUi {
  const VoiceListening({this.heard = const [], this.partial = ''});

  final List<String> heard;
  final String partial;

  VoiceListening copyWith({List<String>? heard, String? partial}) =>
      VoiceListening(
        heard: heard ?? this.heard,
        partial: partial ?? this.partial,
      );

  @override
  List<Object?> get props => [heard, partial];
}

/// Recados depois da escuta. [holdToSpeak]: o botão foi só tocado, sem segurar.
enum VoiceMessageKind {
  notUnderstood,
  noInternet,
  noMicrophone,
  unavailable,
  holdToSpeak,
}

class VoiceMessage extends VoiceUi {
  const VoiceMessage(this.kind);

  final VoiceMessageKind kind;

  @override
  List<Object?> get props => [kind];
}

/// A pergunta do produto repetido: [name] é o nome do item que já está na lista; [option], a tocada.
class RepeatedUi extends Equatable {
  const RepeatedUi(this.name, this.option);

  final String name;
  final AddOptionUi option;

  @override
  List<Object?> get props => [name, option];
}

/// Produto de "Você costuma comprar" (#65): um toque põe na lista, com o [name] que a pessoa usa.
class UsualUi extends Equatable {
  const UsualUi(this.product, this.name, this.icon);

  final UsualProduct product;
  final String name;
  final CatalogIcon icon;

  @override
  List<Object?> get props => [product, name, icon];
}

/// Opção da busca: um toque põe o [item] na lista.
class AddOptionUi extends Equatable {
  const AddOptionUi({
    required this.item,
    required this.name,
    required this.icon,
    this.detail,
    this.quantity,
  });

  final ParsedItem item;
  final String name;
  final String? detail;
  final Quantity? quantity;
  final CatalogIcon icon;

  @override
  List<Object?> get props => [item, name, detail, quantity, icon];
}
