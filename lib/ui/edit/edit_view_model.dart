import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/core/mutex.dart';
import 'package:lista_de_compras/src/di/providers.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/domain/remember_section.dart';

/// Estado da tela de edição.
sealed class EditUiState extends Equatable {
  const EditUiState();

  @override
  List<Object?> get props => const [];
}

/// O produto ainda não chegou do banco.
class EditLoading extends EditUiState {
  const EditLoading();
}

/// O rascunho na tela: [name] e [detail] como a pessoa digitou; [quantity] já com o − / +; [icon]
/// acompanha o nome (trocar "leite" por "pão" troca o ícone).
///
/// [section]: onde o produto vai ficar na lista, com o **Mudar de seção** (#56); `null` esconde o
/// bloco (produto da conferência, que ainda não está na lista). Com [choosingSection], a tela
/// mostra a escolha entre as [sections], na ordem do mercado.
class EditEditing extends EditUiState {
  const EditEditing({
    required this.name,
    required this.detail,
    required this.quantity,
    required this.canDecrease,
    required this.icon,
    this.section,
    this.sections = const [],
    this.choosingSection = false,
  });

  final String name;
  final String detail;
  final Quantity? quantity;
  final bool canDecrease;
  final CatalogIcon icon;
  final EditSectionUi? section;
  final List<EditSectionUi> sections;
  final bool choosingSection;

  EditEditing copyWith({bool? choosingSection}) => EditEditing(
    name: name,
    detail: detail,
    quantity: quantity,
    canDecrease: canDecrease,
    icon: icon,
    section: section,
    sections: sections,
    choosingSection: choosingSection ?? this.choosingSection,
  );

  @override
  List<Object?> get props => [
    name,
    detail,
    quantity,
    canDecrease,
    icon,
    section,
    sections,
    choosingSection,
  ];
}

/// A edição acabou sozinha: o produto saiu da lista ([removedName]) ou já não estava nela (`null`).
class EditClosed extends EditUiState {
  const EditClosed(this.removedName);

  final String? removedName;

  @override
  List<Object?> get props => [removedName];
}

/// Seção do catálogo na edição (#56): o nome com o ícone ao lado.
class EditSectionUi extends Equatable {
  const EditSectionUi(this.id, this.name, this.icon);

  final String id;
  final String name;
  final CatalogIcon icon;

  @override
  List<Object?> get props => [id, name, icon];
}

/// Como a pessoa saiu da edição; mudar ou tirar da lista conta para os anúncios (#89).
sealed class EditOutcome {
  const EditOutcome();
}

class EditUnchanged extends EditOutcome {
  const EditUnchanged();
}

class EditChanged extends EditOutcome {
  const EditChanged();
}

/// "Tirar da lista": a lista mostra "Feijão saiu da lista." com o [name].
class EditRemoved extends EditOutcome {
  const EditRemoved(this.name);

  final String name;
}

/// Edição do produto (#55, plano §1.1): nome, quantidade com − / + e detalhe. Não existe "Salvar":
/// o rascunho é gravado ao sair da tela ([onClose]) e quando o app vai para segundo plano ([onSave]),
/// pelo `EditItemUseCase` — cada gravação que muda algo vira uma entrada do "Desfazer". Nome em
/// branco mantém o nome anterior.
///
/// **Mudar de seção** ([onChoosingSectionChange]) abre a escolha das seções; tocar numa ([onSectionSelect])
/// volta para a edição com o produto nela. Ao gravar, a escolha fica lembrada para o produto (#56).
/// Trocar o nome para outro produto leva o item para a seção que a pessoa escolheu antes para esse
/// produto, se houver, a não ser que ela tenha escolhido a seção nesta edição.
///
/// "Tirar da lista" ([onRemove]) tira o produto pelo `RemoveItemUseCase` e fecha a edição; a lista
/// mostra o aviso com o "Desfazer".
///
/// Um só view model para a tela, como o de adicionar: [open] carrega o produto. Gravar e tirar passam
/// por um cadeado, para não se cruzarem.
class EditViewModel extends Notifier<EditUiState> {
  /// Produto aberto e como ele está no banco (atualizado a cada gravação).
  ListItemId? _openId;
  ListItem? _saved;
  int _loadGeneration = 0;
  final Mutex _mutex = Mutex();

  /// Se alguma gravação desta edição mudou o produto (ex.: o app foi para segundo plano no meio).
  bool _edited = false;

  /// Seção escolhida pela pessoa nesta edição; `null` enquanto ela não escolhe.
  String? _chosenSectionId;

  /// Seções escolhidas antes, para quem troca o nome para outro produto.
  late SectionChoices _sectionChoices;

  late final List<EditSectionUi> _sections;

  @override
  EditUiState build() {
    final index = ref.watch(catalogIndexProvider);
    _sectionChoices = SectionChoices.none(index);
    _sections = index.catalog.sections.map(_toUi).toList();
    return const EditLoading();
  }

  /// Abre o produto [id]. Se ele já está aberto (rotação de tela), o rascunho continua.
  Future<void> open(ListItemId id) async {
    if (id == _openId && state is! EditClosed) return;
    _openId = id;
    _saved = null;
    _edited = false;
    _chosenSectionId = null;
    state = const EditLoading();
    final generation = ++_loadGeneration;
    _sectionChoices = await ref.read(rememberSectionUseCaseProvider).choices();
    final sections = await ref.read(observeListUseCaseProvider)().first;
    if (generation != _loadGeneration) return;
    final item = sections
        .expand((section) => section.items)
        .where((item) => item.id == id)
        .firstOrNull;
    _saved = item;
    state = item == null
        ? const EditClosed(null)
        : _editingOf(item, item.name, item.detail ?? '', item.quantity);
  }

  void onNameChange(String name) => _updateDraft(
    (base, editing) => _editingOf(base, name, editing.detail, editing.quantity),
  );

  void onDetailChange(String detail) => _updateDraft(
    (base, editing) => _editingOf(base, editing.name, detail, editing.quantity),
  );

  void onIncrease() => _updateQuantity((item) => item.increaseQuantity());

  void onDecrease() => _updateQuantity((item) => item.decreaseQuantity());

  /// **Mudar de seção** ([choosing] verdadeiro) mostra as seções para escolher; **Voltar para o
  /// produto** (ou o voltar do celular) na escolha volta para a edição sem mudar nada.
  void onChoosingSectionChange({required bool choosing}) {
    final current = state;
    if (current is EditEditing) {
      state = current.copyWith(choosingSection: choosing);
    }
  }

  /// A pessoa tocou numa seção: o produto vai para ela e a edição volta.
  void onSectionSelect(String sectionId) {
    if (ref.read(catalogIndexProvider).section(sectionId) == null) return;
    _chosenSectionId = sectionId;
    _updateDraft(
      (base, editing) => _editingOf(
        base,
        editing.name,
        editing.detail,
        editing.quantity,
      ).copyWith(choosingSection: false),
    );
  }

  /// Grava o rascunho, se ele muda algo.
  Future<void> onSave() async {
    final item = _draft();
    if (item == null) return;
    await _mutex.withLock(() async {
      if (await ref.read(editItemUseCaseProvider)(
        item,
        sectionChosen: _chosenSectionId != null,
      )) {
        _saved = item;
        _edited = true;
      }
    });
  }

  /// Saindo da tela pelo "Voltar" ou pelo voltar do celular: grava e fecha. Diz se a pessoa mudou o
  /// produto nesta edição.
  EditOutcome onClose() {
    final draft = _draft();
    final changed = _edited || (draft != null && draft != _saved);
    unawaited(onSave());
    _close();
    return changed ? const EditChanged() : const EditUnchanged();
  }

  /// "Tirar da lista": o rascunho não é gravado; o aviso usa o nome que está na tela.
  Future<void> onRemove() async {
    final item = _saved;
    if (item == null) return;
    final name = _draft()?.name ?? item.name;
    _close();
    await _mutex.withLock(() async {
      final removed = await ref.read(removeItemUseCaseProvider)(item.id);
      state = EditClosed(removed ? name : null);
    });
  }

  /// A tela já tratou o [EditClosed]. Sem isso, o view model (um só para a tela) continuava fechado e
  /// a edição do próximo produto fechava na hora, repetindo o aviso "Feijão saiu da lista.".
  void onClosedHandled() {
    if (state is EditClosed) state = const EditLoading();
  }

  void _close() {
    _loadGeneration++;
    _openId = null;
    state = const EditLoading();
  }

  /// O produto como ficaria com o rascunho; `null` se nada está aberto.
  ListItem? _draft() {
    final base = _saved;
    final editing = state;
    if (base == null || editing is! EditEditing) return null;
    return _draftOf(base, editing.name, editing.detail, editing.quantity);
  }

  ListItem _draftOf(
    ListItem base,
    String name,
    String detail,
    Quantity? quantity,
  ) {
    final renamed = ref.read(renameItemUseCaseProvider)(base, name);
    final chosen = _chosenSectionId;
    final placed = chosen != null
        ? renamed.copyWith(sectionId: chosen)
        : (_sectionChoices.sameProduct(base, renamed)
              ? renamed
              : _sectionChoices.applyTo(renamed));
    final trimmed = detail.trim();
    return placed.copyWith(
      quantity: () => quantity,
      detail: () => trimmed.isEmpty ? null : trimmed,
    );
  }

  EditEditing _editingOf(
    ListItem base,
    String name,
    String detail,
    Quantity? quantity,
  ) {
    final index = ref.read(catalogIndexProvider);
    final item = _draftOf(base, name, detail, quantity);
    final section =
        index.section(item.sectionId) ?? index.section(CatalogSection.otherId);
    final current = state;
    return EditEditing(
      name: name,
      detail: detail,
      quantity: quantity,
      canDecrease: item.canDecreaseQuantity,
      icon: index.icon(item.productId, item.sectionId),
      section: section == null ? null : _toUi(section),
      sections: _sections,
      choosingSection: current is EditEditing && current.choosingSection,
    );
  }

  void _updateDraft(
    EditEditing Function(ListItem base, EditEditing editing) change,
  ) {
    final base = _saved;
    final current = state;
    if (base == null || current is! EditEditing) return;
    state = change(base, current);
  }

  void _updateQuantity(ListItem Function(ListItem) change) =>
      _updateDraft((base, editing) {
        final changed = change(base.copyWith(quantity: () => editing.quantity));
        return _editingOf(base, editing.name, editing.detail, changed.quantity);
      });

  EditSectionUi _toUi(CatalogSection section) =>
      EditSectionUi(section.id, section.name, section.icon);
}

final editViewModelProvider = NotifierProvider<EditViewModel, EditUiState>(
  EditViewModel.new,
);
