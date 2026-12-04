import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/ui/add/add_screen.dart';
import 'package:lista_de_compras/ui/components/back_handler.dart';
import 'package:lista_de_compras/ui/components/undo_notice.dart';
import 'package:lista_de_compras/ui/edit/edit_screen.dart';
import 'package:lista_de_compras/ui/full_version/full_version_screen.dart';
import 'package:lista_de_compras/ui/history/history_screen.dart';
import 'package:lista_de_compras/ui/list/change_list_content.dart';
import 'package:lista_de_compras/ui/list/clear_list_dialog.dart';
import 'package:lista_de_compras/ui/list/list_content.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';
import 'package:lista_de_compras/ui/list/list_view_model.dart';
import 'package:lista_de_compras/ui/list/share_list_text.dart';
import 'package:lista_de_compras/ui/settings/settings_screen.dart';
import 'package:share_plus/share_plus.dart';

/// Telas só de ver que abrem por cima da lista a partir de um botão no fim da folha.
enum ExtraScreen { history, fullVersion, settings }

/// Tela principal: a lista de compras numa folha de papel, agrupada por seção (#50), com os riscados
/// em "Já peguei", no fim (#121). "Adicionar" abre a tela de adicionar (#53); "Alterar a lista" abre o
/// modo de mudar (#121), onde tocar num produto abre a edição (#55) e fica o "Jogar a lista fora".
/// Tudo por cima da lista, sem biblioteca de navegação. Ao sair da edição, a pessoa volta para o modo
/// de mudar.
///
/// Produto tirado da lista na edição mostra o aviso "Feijão saiu da lista." com **Desfazer** e
/// **Certo**; o "Terminei" (#57), "Pronto! 8 produtos comprados. Ficaram 3 na lista para a próxima
/// vez.". "Jogar a lista fora" (#58) pergunta antes, volta para a lista e mostra "A lista foi jogada
/// fora.". Os avisos aparecem no meio da tela (2026-11-23), ficam 15 s (#59) e um novo tira o anterior;
/// abrir outra tela fecha o aviso. Riscar não mostra aviso (guia).
/// "O que já comprei" (#66) fica no fim da folha e na lista vazia, só quando há compras no histórico.
/// "Enviar" (#67) abre a tela de compartilhar do celular com o que falta comprar; ele e o "Ajustes"
/// (#89, só na versão grátis) ficam no topo verde (2026-11-29). "Versão completa" (#88) fica no fim da
/// folha e na lista vazia, só na versão grátis. Ao abrir o app, pode aparecer o aviso do fim da
/// primeira semana, com **Conhecer a versão completa** (#89); os anúncios da versão grátis ficam com o
/// [ListViewModel].
/// Uma lista que chega pelo "Compartilhar" do celular ([receivedText], #135) fecha o que estiver aberto
/// e abre a tela de adicionar na conferência; [onReceivedTextConsume] avisa que ela já foi lida.
class ListScreen extends ConsumerStatefulWidget {
  const ListScreen({this.receivedText, this.onReceivedTextConsume, super.key});

  final String? receivedText;
  final VoidCallback? onReceivedTextConsume;

  @override
  ConsumerState<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends ConsumerState<ListScreen> {
  final NoticeController _notices = NoticeController();
  late final ListViewModel _viewModel = ref.read(
    listViewModelProvider.notifier,
  );
  late final AppLifecycleListener _lifecycle;
  bool _adding = false;
  bool _changing = false;
  ExtraScreen? _viewing;
  String? _editingId;
  bool _askingToClear = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_viewModel.onAppOpened()),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_viewModel.onAppOpened());
      _openReceivedText();
      final notice = ref.read(listViewModelProvider);
      if (notice != null) unawaited(_showNotice(notice));
    });
  }

  @override
  void didUpdateWidget(ListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.receivedText != null &&
        widget.receivedText != oldWidget.receivedText) {
      _openReceivedText();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _notices.dispose();
    super.dispose();
  }

  /// Chegou uma lista pelo "Compartilhar" (#135): o que estiver aberto fecha e a de adicionar abre.
  void _openReceivedText() {
    if (widget.receivedText == null) return;
    _notices.dismissCurrent();
    setState(() {
      _editingId = null;
      _viewing = null;
      _changing = false;
      _askingToClear = false;
      _adding = true;
    });
  }

  /// Abrir outra tela fecha o aviso: ele não volta a aparecer quando a pessoa retorna.
  void _dismissNotice() => _notices.dismissCurrent();

  /// Mostra o [notice] do view model (tirar da lista, "Terminei", jogar a lista fora, fim da primeira
  /// semana, pedido de avaliação) e, quando ele sai da tela, diz como saiu. O do fim da primeira semana
  /// e o pedido de avaliação ficam até a pessoa tocar num botão; **Conhecer a versão completa** abre a
  /// tela da versão completa.
  Future<void> _showNotice(ListNotice notice) async {
    final strings = AppStrings.of(context);
    final result = switch (notice) {
      WeekEndingNotice() => await _notices.show(
        message: strings.weekNotice,
        actionText: strings.weekNoticeFullVersion,
      ),
      RatingNotice() => await _notices.show(
        message: strings.rateAppNotice,
        actionText: strings.rateAppNoticeRate,
        dismissText: strings.rateAppNoticeLater,
      ),
      _ => await _notices.showUndo(_noticeMessage(strings, notice)),
    };
    await _viewModel.onNoticeClosed(notice, result);
    if (notice is WeekEndingNotice &&
        result == NoticeResult.action &&
        mounted) {
      setState(() => _viewing = ExtraScreen.fullVersion);
    }
  }

  /// "Pronto!", "Ficaram 3 na lista" e "para a próxima vez.", em blocos separados (2026-12-01); sem
  /// nada na lista, só "Pronto!". Não diz quantos produtos foram comprados.
  String _noticeMessage(AppStrings strings, ListNotice notice) =>
      switch (notice) {
        ClearedNotice() => strings.listCleared,
        WeekEndingNotice() => strings.weekNotice,
        RatingNotice() => strings.rateAppNotice,
        RemovedNotice(:final name) => strings.listItemRemoved(
          _capitalized(name),
        ),
        FinishedNotice(:final remaining) =>
          remaining == 0
              ? strings.listFinishedAll
              : strings.listFinishedRemaining(remaining),
      };

  void _shareList(ListUiState state) {
    if (state is! ListContentState) return;
    final strings = AppStrings.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    unawaited(
      SharePlus.instance.share(
        ShareParams(text: shareListText(state.sections, strings, locale)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(listStateProvider);
    final hasHistory = ref.watch(hasHistoryProvider).value ?? false;
    final canBuyFullVersion =
        ref.watch(canBuyFullVersionProvider).value ?? true;
    final suggestion = ref.watch(suggestionProvider);
    ref.listen(listViewModelProvider, (previous, next) {
      if (next != null) unawaited(_showNotice(next));
    });
    // Sem produtos, não há o que mudar: volta para a lista vazia.
    if (uiState is ListEmpty && _changing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _changing = false);
      });
    }
    final editing = _editingId;
    final extra = _viewing;

    final Widget screen;
    if (_adding) {
      screen = AddScreen(
        onClose: () {
          setState(() => _adding = false);
          unawaited(_viewModel.onBackFromAdd());
        },
        receivedText: widget.receivedText,
        onReceivedTextConsume: widget.onReceivedTextConsume,
      );
    } else if (extra != null) {
      screen = switch (extra) {
        // "Conhecer a versão completa" no fim do histórico (#90); voltar de lá leva à lista.
        ExtraScreen.history => HistoryScreen(
          onClose: () => setState(() => _viewing = null),
          onFullVersion: () =>
              setState(() => _viewing = ExtraScreen.fullVersion),
        ),
        ExtraScreen.fullVersion => FullVersionScreen(
          onClose: () => setState(() => _viewing = null),
        ),
        ExtraScreen.settings => SettingsScreen(
          onClose: () => setState(() => _viewing = null),
        ),
      };
    } else if (editing != null) {
      screen = EditScreen(
        id: ListItemId(editing),
        onClose: (outcome) {
          setState(() => _editingId = null);
          unawaited(_viewModel.onEditClosed(outcome));
        },
      );
    } else if (_changing) {
      screen = BackHandler(
        onBack: () => setState(() => _changing = false),
        child: ChangeListContent(
          uiState: uiState,
          onEdit: (id) {
            _dismissNotice();
            setState(() => _editingId = id.value);
          },
          onClear: () {
            _dismissNotice();
            setState(() => _askingToClear = true);
          },
          onClose: () => setState(() => _changing = false),
        ),
      );
    } else {
      screen = ListContent(
        uiState: uiState,
        onToggleCheck: (id, {required checked}) =>
            _viewModel.onToggleCheck(id, checked: checked),
        onAdd: () {
          _dismissNotice();
          setState(() => _adding = true);
        },
        onFinish: _viewModel.onFinish,
        onChange: () {
          _dismissNotice();
          setState(() => _changing = true);
        },
        onShare: () {
          _dismissNotice();
          _shareList(uiState);
        },
        hasHistory: hasHistory,
        onHistory: () {
          _dismissNotice();
          setState(() => _viewing = ExtraScreen.history);
        },
        canBuyFullVersion: canBuyFullVersion,
        onFullVersion: () {
          _dismissNotice();
          setState(() => _viewing = ExtraScreen.fullVersion);
        },
        hasSettings: true,
        onSettings: () {
          _dismissNotice();
          setState(() => _viewing = ExtraScreen.settings);
        },
        suggestion: suggestion,
        onAcceptSuggestion: _viewModel.onAcceptSuggestion,
        onDismissSuggestion: _viewModel.onDismissSuggestion,
      );
    }

    // Se a lista esvaziar com a pergunta aberta, ela some sozinha.
    final total = uiState is ListContentState ? uiState.total : 0;
    return Stack(
      fit: StackFit.expand,
      children: [
        screen,
        if (!_adding && _viewing == null && editing == null)
          UndoNoticeHost(controller: _notices),
        if (_askingToClear && total > 0)
          Positioned.fill(
            child: ClearListDialog(
              total: total,
              onConfirm: () {
                setState(() {
                  _askingToClear = false;
                  _changing = false;
                });
                unawaited(_viewModel.onClearList());
              },
              onDismiss: () => setState(() => _askingToClear = false),
            ),
          ),
      ],
    );
  }
}

String _capitalized(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
