import 'package:lista_de_compras/src/core/mutex.dart';
import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';
import 'package:rxdart/rxdart.dart';

/// Ação que o "Desfazer" desfaz (guia de linguagem, princípio 6). Guarda o que é preciso para a
/// lista voltar exatamente ao que era antes; a UI usa o tipo e os itens para montar a frase.
sealed class UndoableAction {
  const UndoableAction();

  /// Volta a lista ao que era antes da ação.
  Future<void> undo(ShoppingListRepository repository);
}

/// Riscou ou tirou o risco. [previous] é o item antes da mudança.
class ItemChecked extends UndoableAction {
  const ItemChecked(this.previous);

  final ListItem previous;

  @override
  Future<void> undo(ShoppingListRepository repository) =>
      repository.setChecked(previous.id, checked: previous.checked);
}

/// Editou o item. [previous] é o item antes da edição.
class ItemEdited extends UndoableAction {
  const ItemEdited(this.previous);

  final ListItem previous;

  @override
  Future<void> undo(ShoppingListRepository repository) =>
      repository.update(previous);
}

/// Tirou o item da lista.
class ItemRemoved extends UndoableAction {
  const ItemRemoved(this.removed);

  final RemovedItems removed;

  @override
  Future<void> undo(ShoppingListRepository repository) =>
      repository.restore(removed);
}

/// Jogou a lista fora.
class ListCleared extends UndoableAction {
  const ListCleared(this.removed);

  final RemovedItems removed;

  @override
  Future<void> undo(ShoppingListRepository repository) =>
      repository.restore(removed);
}

/// "Terminei": gravou a compra no histórico e tirou os riscados da lista.
class ShoppingFinished extends UndoableAction {
  const ShoppingFinished(this.finished);

  final FinishedShopping finished;

  @override
  Future<void> undo(ShoppingListRepository repository) =>
      repository.undoFinishShopping(finished);
}

/// Pilha do "Desfazer": as últimas ações, da mais recente para a mais antiga. Fica só na memória
/// (some ao fechar o app) e guarda no máximo [maxSize] ações; a mais antiga sai primeiro.
///
/// Fazer a ação e desfazer passam pelo mesmo cadeado, para a pilha nunca ficar fora de ordem.
class UndoStack {
  UndoStack({this.maxSize = defaultMaxSize}) {
    if (maxSize <= 0) throw ArgumentError('Pilha sem espaço');
  }

  static const defaultMaxSize = 20;

  final int maxSize;
  final Mutex _mutex = Mutex();
  final List<UndoableAction> _actions = [];
  final BehaviorSubject<UndoableAction?> _lastAction = BehaviorSubject.seeded(
    null,
  );

  /// A ação que o "Desfazer" desfaz agora; `null` quando não há o que voltar.
  ValueStream<UndoableAction?> get lastAction => _lastAction.stream;

  /// Faz a ação com [block] e guarda o que ele devolver; `null` (nada mudou) não entra na pilha.
  Future<T?> record<T extends UndoableAction>(Future<T?> Function() block) =>
      _mutex.withLock(() async {
        final action = await block();
        if (action != null) {
          if (_actions.length == maxSize) _actions.removeAt(0);
          _actions.add(action);
          _lastAction.add(action);
        }
        return action;
      });

  /// Desfaz a última ação e a tira da pilha. Se desfazer falhar, a ação continua na pilha. Devolve
  /// a ação desfeita, ou `null` se a pilha está vazia.
  Future<UndoableAction?> undo(ShoppingListRepository repository) =>
      _mutex.withLock(() async {
        if (_actions.isEmpty) return null;
        final action = _actions.last;
        await action.undo(repository);
        _actions.removeLast();
        _lastAction.add(_actions.lastOrNull);
        return action;
      });
}
