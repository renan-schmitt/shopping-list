import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Quem trata o botão "voltar" do celular. Como o `BackHandler` do Compose, vale o último registrado
/// que estiver ativo; sem nenhum, o app fecha. Fica no topo do app ([BackScope]).
class BackRegistry {
  final List<_BackEntry> _entries = [];

  /// Chama o último tratador ativo; `false` se não há nenhum.
  bool dispatch() {
    for (final entry in _entries.reversed) {
      if (entry.enabled) {
        entry.onBack();
        return true;
      }
    }
    return false;
  }
}

class _BackEntry {
  _BackEntry(this.enabled, this.onBack);

  bool enabled;
  VoidCallback onBack;
}

class _BackRegistryScope extends InheritedWidget {
  const _BackRegistryScope({required this.registry, required super.child});

  final BackRegistry registry;

  @override
  bool updateShouldNotify(_BackRegistryScope oldWidget) =>
      registry != oldWidget.registry;
}

/// Raiz do tratamento do "voltar": segura o fechamento do app e repassa ao [BackHandler] ativo.
class BackScope extends StatefulWidget {
  const BackScope({required this.child, super.key});

  final Widget child;

  @override
  State<BackScope> createState() => _BackScopeState();
}

class _BackScopeState extends State<BackScope> {
  final BackRegistry _registry = BackRegistry();

  @override
  Widget build(BuildContext context) => _BackRegistryScope(
    registry: _registry,
    child: PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (!_registry.dispatch()) SystemNavigator.pop();
      },
      child: widget.child,
    ),
  );
}

/// Trata o "voltar" do celular com [onBack] enquanto [enabled] e enquanto estiver na tela.
class BackHandler extends StatefulWidget {
  const BackHandler({
    required this.onBack,
    required this.child,
    this.enabled = true,
    super.key,
  });

  final VoidCallback onBack;
  final bool enabled;
  final Widget child;

  @override
  State<BackHandler> createState() => _BackHandlerState();
}

class _BackHandlerState extends State<BackHandler> {
  late final _BackEntry _entry = _BackEntry(widget.enabled, widget.onBack);
  BackRegistry? _registry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final registry = context
        .dependOnInheritedWidgetOfExactType<_BackRegistryScope>()
        ?.registry;
    if (registry != _registry) {
      _registry?._entries.remove(_entry);
      _registry = registry;
      registry?._entries.add(_entry);
    }
  }

  @override
  void didUpdateWidget(BackHandler oldWidget) {
    super.didUpdateWidget(oldWidget);
    _entry
      ..enabled = widget.enabled
      ..onBack = widget.onBack;
  }

  @override
  void dispose() {
    _registry?._entries.remove(_entry);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
