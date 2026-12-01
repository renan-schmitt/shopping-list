import 'dart:async';

/// Cadeado para código assíncrono: uma ação por vez, na ordem em que chegam.
class Mutex {
  Future<void> _last = Future.value();

  Future<T> withLock<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    final previous = _last;
    _last = completer.future.then((_) {}, onError: (_) {});
    previous.then((_) async {
      try {
        completer.complete(await action());
      } on Object catch (error, stack) {
        completer.completeError(error, stack);
      }
    });
    return completer.future;
  }
}
