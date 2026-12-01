import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/learn_preferred_term.dart';
import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/domain/remember_section.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';
import 'package:lista_de_compras/src/domain/undo.dart';

/// Risca ou tira o risco, guardando para o "Desfazer". Devolve `false` se nada mudou.
class SetItemCheckedUseCase {
  const SetItemCheckedUseCase(this._repository, this._undoStack);

  final ShoppingListRepository _repository;
  final UndoStack _undoStack;

  Future<bool> call(ListItemId id, {required bool checked}) async {
    final action = await _undoStack.record<ItemChecked>(() async {
      final previous = await _repository.setChecked(id, checked: checked);
      return previous == null ? null : ItemChecked(previous);
    });
    return action != null;
  }
}

/// Grava a edição do item, guardando para o "Desfazer". Devolve `false` se o item não está mais
/// na lista; edição que não muda nada não entra na pilha. Nome trocado ensina o termo preferido
/// do produto ([LearnPreferredTermUseCase]); seção escolhida pela pessoa ([sectionChosen]) e
/// diferente da que estava fica lembrada para o produto ([RememberSectionUseCase], #56).
class EditItemUseCase {
  const EditItemUseCase(
    this._repository,
    this._undoStack,
    this._learnPreferredTerm,
    this._rememberSection,
  );

  final ShoppingListRepository _repository;
  final UndoStack _undoStack;
  final LearnPreferredTermUseCase _learnPreferredTerm;
  final RememberSectionUseCase _rememberSection;

  Future<bool> call(ListItem item, {bool sectionChosen = false}) async {
    ListItem? previous;
    await _undoStack.record<ItemEdited>(() async {
      final before = await _repository.update(item);
      previous = before;
      return before == null || before == item ? null : ItemEdited(before);
    });
    final before = previous;
    if (before == null) return false;
    if (before.name != item.name) await _learnPreferredTerm(item);
    if (sectionChosen && before.sectionId != item.sectionId) {
      await _rememberSection.learn(item);
    }
    return true;
  }
}

/// Tira o item da lista, guardando para o "Desfazer". Devolve `false` se o item já não estava.
class RemoveItemUseCase {
  const RemoveItemUseCase(this._repository, this._undoStack);

  final ShoppingListRepository _repository;
  final UndoStack _undoStack;

  Future<bool> call(ListItemId id) async {
    final action = await _undoStack.record<ItemRemoved>(() async {
      final removed = await _repository.remove(id);
      return removed.isEmpty ? null : ItemRemoved(removed);
    });
    return action != null;
  }
}

/// Joga a lista fora, guardando para o "Desfazer". Devolve `false` se a lista já estava vazia.
class ClearListUseCase {
  const ClearListUseCase(this._repository, this._undoStack);

  final ShoppingListRepository _repository;
  final UndoStack _undoStack;

  Future<bool> call() async {
    final action = await _undoStack.record<ListCleared>(() async {
      final removed = await _repository.clear();
      return removed.isEmpty ? null : ListCleared(removed);
    });
    return action != null;
  }
}

/// "Terminei": grava a compra no histórico e tira os riscados da lista, guardando para o "Desfazer".
/// Devolve o que foi feito, ou `null` se nada estava riscado.
class FinishShoppingUseCase {
  const FinishShoppingUseCase(this._repository, this._undoStack);

  final ShoppingListRepository _repository;
  final UndoStack _undoStack;

  Future<FinishedShopping?> call() async {
    final action = await _undoStack.record<ShoppingFinished>(() async {
      final finished = await _repository.finishShopping();
      return finished == null ? null : ShoppingFinished(finished);
    });
    return action?.finished;
  }
}

/// "Desfazer": desfaz a última ação. Devolve a ação desfeita, ou `null` se não havia o que voltar.
class UndoLastActionUseCase {
  const UndoLastActionUseCase(this._repository, this._undoStack);

  final ShoppingListRepository _repository;
  final UndoStack _undoStack;

  Future<UndoableAction?> call() => _undoStack.undo(_repository);
}
